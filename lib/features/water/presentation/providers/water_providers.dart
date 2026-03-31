import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/water_entry_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';

final todayWaterProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final box = HiveService.instance.getBox<WaterEntryModel>(AppConstants.waterBox);
  final settingsBox = HiveService.instance.getDynamicBox(AppConstants.settingsBox);
  
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

  final todayEntries = box.values
      .where((e) => e.timestamp.isAfter(start) && e.timestamp.isBefore(end))
      .toList();

  final consumed = todayEntries.fold<int>(0, (sum, e) => sum + e.amountMl);
  final goal = settingsBox.get('water_goal', defaultValue: AppConstants.defaultWaterGoalMl) as int;

  return {'consumed': consumed, 'goal': goal, 'entries': todayEntries};
});

final waterProvider =
    StateNotifierProvider<WaterNotifier, AsyncValue<Map<String, dynamic>>>(
  (ref) => WaterNotifier(),
);

class WaterNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  WaterNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  final Box<WaterEntryModel> _box =
      HiveService.instance.getBox<WaterEntryModel>(AppConstants.waterBox);
  final _settingsBox =
      HiveService.instance.getDynamicBox(AppConstants.settingsBox);
  final _uuid = const Uuid();

  void _load() {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final todayEntries = _box.values
          .where((e) =>
              e.timestamp.isAfter(start) && e.timestamp.isBefore(end))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      final consumed =
          todayEntries.fold<int>(0, (sum, e) => sum + e.amountMl);
      final goal = _settingsBox.get('water_goal',
          defaultValue: AppConstants.defaultWaterGoalMl) as int;

      state = AsyncValue.data({
        'consumed': consumed,
        'goal': goal,
        'entries': todayEntries,
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addWater(int amountMl, {String? label}) async {
    final entry = WaterEntryModel(
      id: _uuid.v4(),
      amountMl: amountMl,
      timestamp: DateTime.now(),
      label: label,
    );
    await _box.put(entry.id, entry);
    _load();
  }

  Future<void> removeEntry(String id) async {
    final entry = _box.get(id);
    await entry?.delete();
    _load();
  }

  Future<void> setGoal(int goalMl) async {
    await _settingsBox.put('water_goal', goalMl);
    _load();
  }
}
