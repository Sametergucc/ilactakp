import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/mood_entry_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/health_utils.dart';

final todayMoodProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final box = HiveService.instance.getBox<MoodEntryModel>(AppConstants.moodBox);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

  final todayEntries = box.values
      .where((e) => e.timestamp.isAfter(start) && e.timestamp.isBefore(end))
      .toList();

  if (todayEntries.isEmpty) return {'rating': 0, 'emoji': '😐'};
  todayEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  final latest = todayEntries.first;
  return {
    'rating': latest.rating,
    'emoji': HealthUtils.getMoodEmoji(latest.rating),
  };
});

final moodProvider =
    StateNotifierProvider<MoodNotifier, AsyncValue<List<MoodEntryModel>>>(
  (ref) => MoodNotifier(),
);

class MoodNotifier extends StateNotifier<AsyncValue<List<MoodEntryModel>>> {
  MoodNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  final _box = HiveService.instance.getBox<MoodEntryModel>(AppConstants.moodBox);
  final _uuid = const Uuid();

  void _load() {
    try {
      final entries = _box.values.toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      state = AsyncValue.data(entries);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addMoodEntry({
    required int rating,
    String? note,
  }) async {
    final entry = MoodEntryModel(
      id: _uuid.v4(),
      rating: rating,
      timestamp: DateTime.now(),
      note: note,
    );
    await _box.put(entry.id, entry);
    _load();
  }

  Future<void> deleteEntry(String id) async {
    final entry = _box.get(id);
    await entry?.delete();
    _load();
  }

  List<MoodEntryModel> getLast30Days() {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return _box.values
        .where((e) => e.timestamp.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }
}
