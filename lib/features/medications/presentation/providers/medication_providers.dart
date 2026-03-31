import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/medication_model.dart';
import '../../data/repositories/medication_repository.dart';
import '../../../../core/services/notification_service.dart';
import 'package:uuid/uuid.dart';

final medicationRepositoryProvider = Provider<MedicationRepository>((ref) {
  return MedicationRepository();
});

final medicationsProvider =
    StateNotifierProvider<MedicationsNotifier, AsyncValue<List<MedicationModel>>>(
  (ref) => MedicationsNotifier(ref.watch(medicationRepositoryProvider)),
);

final activeMedicationsProvider = Provider<List<MedicationModel>>((ref) {
  final state = ref.watch(medicationsProvider);
  return state.when(
    data: (meds) => meds.where((m) => m.isActive).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

final todayMedicationLogsProvider =
    StateNotifierProvider<MedicationLogsNotifier, AsyncValue<List<MedicationLogModel>>>(
  (ref) => MedicationLogsNotifier(ref.watch(medicationRepositoryProvider)),
);

final medicationAdherenceProvider =
    Provider.family<Map<String, int>, String>((ref, medicationId) {
  final repo = ref.watch(medicationRepositoryProvider);
  return repo.getAdherenceStats(medicationId);
});

class MedicationsNotifier
    extends StateNotifier<AsyncValue<List<MedicationModel>>> {
  MedicationsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  final MedicationRepository _repository;
  final _uuid = const Uuid();

  void _load() {
    try {
      final meds = _repository.getAllMedications();
      state = AsyncValue.data(meds);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addMedication({
    required String name,
    required String dose,
    required String unit,
    required String frequency,
    required List<String> times,
    required DateTime startDate,
    DateTime? endDate,
    int? totalPills,
    int? refillReminderDays,
    String? notes,
    List<int>? weekDays,
  }) async {
    final med = MedicationModel(
      id: _uuid.v4(),
      name: name,
      dose: dose,
      unit: unit,
      frequency: frequency,
      times: times,
      startDate: startDate,
      endDate: endDate,
      totalPills: totalPills,
      remainingPills: totalPills,
      refillReminderDays: refillReminderDays,
      notes: notes,
      isActive: true,
      createdAt: DateTime.now(),
      weekDays: weekDays,
    );

    await _repository.addMedication(med);
    await _scheduleNotifications(med);
    _load();
  }

  Future<void> updateMedication(MedicationModel medication) async {
    await _repository.updateMedication(medication);
    await _scheduleNotifications(medication);
    _load();
  }

  Future<void> deleteMedication(String id) async {
    final med = _repository.getMedicationById(id);
    if (med != null) {
      for (int i = 0; i < med.times.length; i++) {
        await NotificationService.instance.cancelMedicationReminder(
          AppConstants.medicationBaseNotificationId + id.hashCode + i,
        );
      }
    }
    await _repository.deleteMedication(id);
    _load();
  }

  Future<void> toggleActive(String id) async {
    await _repository.toggleMedicationActive(id);
    _load();
  }

  Future<void> _scheduleNotifications(MedicationModel med) async {
    for (int i = 0; i < med.times.length; i++) {
      final parts = med.times[i].split(':');
      final hour = int.tryParse(parts[0]) ?? 8;
      final minute = int.tryParse(parts[1]) ?? 0;
      final now = DateTime.now();
      final scheduledTime =
          DateTime(now.year, now.month, now.day, hour, minute);

      await NotificationService.instance.scheduleMedicationReminder(
        notificationId:
            AppConstants.medicationBaseNotificationId + med.id.hashCode + i,
        medicationName: med.name,
        dose: '${med.dose} ${med.unit}',
        scheduledTime: scheduledTime,
      );
    }
  }
}

class MedicationLogsNotifier
    extends StateNotifier<AsyncValue<List<MedicationLogModel>>> {
  MedicationLogsNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    _load();
  }

  final MedicationRepository _repository;

  Future<void> _load() async {
    try {
      await _repository.generateTodayLogs();
      final logs = _repository.getTodayLogs();
      state = AsyncValue.data(logs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsTaken(MedicationLogModel log) async {
    await _repository.createOrUpdateLog(
      medicationId: log.medicationId,
      scheduledTime: log.scheduledTime,
      status: MedicationStatus.taken.name,
      takenTime: DateTime.now(),
    );
    await _repository.updateRemainingPills(log.medicationId, -1);
    await _load();
  }

  Future<void> markAsSkipped(MedicationLogModel log) async {
    await _repository.createOrUpdateLog(
      medicationId: log.medicationId,
      scheduledTime: log.scheduledTime,
      status: MedicationStatus.skipped.name,
    );
    await _load();
  }

  Future<void> markAsMissed(MedicationLogModel log) async {
    await _repository.createOrUpdateLog(
      medicationId: log.medicationId,
      scheduledTime: log.scheduledTime,
      status: MedicationStatus.missed.name,
    );
    await _load();
  }

  Future<void> refresh() => _load();
}

// Needed for notification IDs
class AppConstants {
  static const int medicationBaseNotificationId = 1000;
}
