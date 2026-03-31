import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/sleep_entry_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';

final todaySleepProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final box = HiveService.instance.getBox<SleepEntryModel>(AppConstants.sleepBox);
  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));
  
  // Find last night's sleep (between yesterday 6pm and today noon)
  final lastNight = box.values
      .where((e) =>
          e.wakeTime.isAfter(DateTime(yesterday.year, yesterday.month, yesterday.day, 18)) &&
          e.wakeTime.isBefore(DateTime(now.year, now.month, now.day, 14)))
      .toList();

  if (lastNight.isEmpty) return {'hours': 0.0, 'quality': 0};
  lastNight.sort((a, b) => b.wakeTime.compareTo(a.wakeTime));
  final latest = lastNight.first;
  return {'hours': latest.durationHours, 'quality': latest.qualityRating};
});

final sleepProvider =
    StateNotifierProvider<SleepNotifier, AsyncValue<List<SleepEntryModel>>>(
  (ref) => SleepNotifier(),
);

class SleepNotifier
    extends StateNotifier<AsyncValue<List<SleepEntryModel>>> {
  SleepNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  final _box = HiveService.instance
      .getBox<SleepEntryModel>(AppConstants.sleepBox);
  final _uuid = const Uuid();

  void _load() {
    try {
      final entries = _box.values.toList()
        ..sort((a, b) => b.wakeTime.compareTo(a.wakeTime));
      state = AsyncValue.data(entries);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addSleepEntry({
    required DateTime sleepStart,
    required DateTime wakeTime,
    required int quality,
    String? notes,
  }) async {
    final entry = SleepEntryModel(
      id: _uuid.v4(),
      sleepStart: sleepStart,
      wakeTime: wakeTime,
      qualityRating: quality,
      notes: notes,
    );
    await _box.put(entry.id, entry);
    _load();
  }

  Future<void> deleteEntry(String id) async {
    final entry = _box.get(id);
    await entry?.delete();
    _load();
  }

  List<SleepEntryModel> getLast7Days() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return _box.values
        .where((e) => e.wakeTime.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.wakeTime.compareTo(b.wakeTime));
  }
}
