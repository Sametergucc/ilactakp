import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../models/medication_model.dart';

class MedicationRepository {
  final Box<MedicationModel> _medicationsBox =
      HiveService.instance.getBox<MedicationModel>(AppConstants.medicationsBox);
  final Box<MedicationLogModel> _logsBox =
      HiveService.instance.getBox<MedicationLogModel>(AppConstants.medicationLogsBox);
  final _uuid = const Uuid();

  List<MedicationModel> getAllMedications() {
    return _medicationsBox.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<MedicationModel> getActiveMedications() {
    return _medicationsBox.values.where((m) => m.isActive).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  MedicationModel? getMedicationById(String id) {
    try {
      return _medicationsBox.values.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addMedication(MedicationModel medication) async {
    await _medicationsBox.put(medication.id, medication);
  }

  Future<void> updateMedication(MedicationModel medication) async {
    await medication.save();
  }

  Future<void> deleteMedication(String id) async {
    final medication = getMedicationById(id);
    if (medication != null) {
      await medication.delete();
      final logs = getLogsForMedication(id);
      for (final log in logs) {
        await log.delete();
      }
    }
  }

  Future<void> toggleMedicationActive(String id) async {
    final medication = getMedicationById(id);
    if (medication != null) {
      medication.isActive = !medication.isActive;
      await medication.save();
    }
  }

  List<MedicationLogModel> getLogsForMedication(String medicationId) {
    return _logsBox.values
        .where((l) => l.medicationId == medicationId)
        .toList()
      ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
  }

  List<MedicationLogModel> getTodayLogs() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _logsBox.values
        .where((l) =>
            l.scheduledTime.isAfter(startOfDay) &&
            l.scheduledTime.isBefore(endOfDay))
        .toList()
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
  }

  List<MedicationLogModel> getLogsForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _logsBox.values
        .where((l) =>
            l.scheduledTime.isAfter(startOfDay) &&
            l.scheduledTime.isBefore(endOfDay))
        .toList()
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
  }

  Future<MedicationLogModel> createOrUpdateLog({
    required String medicationId,
    required DateTime scheduledTime,
    required String status,
    DateTime? takenTime,
    String? note,
  }) async {
    final existingLog = _logsBox.values.where((l) =>
        l.medicationId == medicationId &&
        l.scheduledTime.year == scheduledTime.year &&
        l.scheduledTime.month == scheduledTime.month &&
        l.scheduledTime.day == scheduledTime.day &&
        l.scheduledTime.hour == scheduledTime.hour &&
        l.scheduledTime.minute == scheduledTime.minute).firstOrNull;

    if (existingLog != null) {
      existingLog.status = status;
      existingLog.takenTime = takenTime;
      existingLog.note = note;
      await existingLog.save();
      return existingLog;
    }

    final log = MedicationLogModel(
      id: _uuid.v4(),
      medicationId: medicationId,
      scheduledTime: scheduledTime,
      takenTime: takenTime,
      status: status,
      note: note,
    );
    await _logsBox.put(log.id, log);
    return log;
  }

  Future<void> generateTodayLogs() async {
    final now = DateTime.now();
    final activeMeds = getActiveMedications();

    for (final med in activeMeds) {
      if (med.endDate != null && med.endDate!.isBefore(now)) continue;

      for (final timeStr in med.times) {
        final parts = timeStr.split(':');
        final hour = int.tryParse(parts[0]) ?? 8;
        final minute = int.tryParse(parts[1]) ?? 0;
        final scheduledTime =
            DateTime(now.year, now.month, now.day, hour, minute);

        final exists = _logsBox.values.any((l) =>
            l.medicationId == med.id &&
            l.scheduledTime.year == scheduledTime.year &&
            l.scheduledTime.month == scheduledTime.month &&
            l.scheduledTime.day == scheduledTime.day &&
            l.scheduledTime.hour == scheduledTime.hour &&
            l.scheduledTime.minute == scheduledTime.minute);

        if (!exists) {
          final log = MedicationLogModel(
            id: _uuid.v4(),
            medicationId: med.id,
            scheduledTime: scheduledTime,
            status: MedicationStatus.pending.name,
          );
          await _logsBox.put(log.id, log);
        }
      }
    }
  }

  Future<void> updateRemainingPills(String medicationId, int delta) async {
    final med = getMedicationById(medicationId);
    if (med != null && med.remainingPills != null) {
      med.remainingPills = (med.remainingPills! + delta).clamp(0, 9999);
      await med.save();
    }
  }

  Map<String, int> getAdherenceStats(String medicationId, {int days = 30}) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final logs = _logsBox.values
        .where((l) =>
            l.medicationId == medicationId &&
            l.scheduledTime.isAfter(startDate))
        .toList();

    int taken = 0, skipped = 0, missed = 0;
    for (final log in logs) {
      if (log.status == MedicationStatus.taken.name) {
        taken++;
      } else if (log.status == MedicationStatus.skipped.name) {
        skipped++;
      } else {
        missed++;
      }
    }
    return {'taken': taken, 'skipped': skipped, 'missed': missed};
  }
}
