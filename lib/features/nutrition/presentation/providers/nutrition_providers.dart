import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/meal_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';

final todayNutritionProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final box = HiveService.instance.getBox<MealModel>(AppConstants.nutritionBox);
  final settingsBox = HiveService.instance.getDynamicBox(AppConstants.settingsBox);
  
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

  final todayMeals = box.values
      .where((m) => m.date.isAfter(start) && m.date.isBefore(end))
      .toList();

  double totalCalories = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;

  for (final meal in todayMeals) {
    totalCalories += meal.totalCalories;
    totalProtein += meal.totalProtein;
    totalCarbs += meal.totalCarbs;
    totalFat += meal.totalFat;
  }

  final calorieGoal = settingsBox.get('calorie_goal',
      defaultValue: AppConstants.defaultCalorieGoal) as double;

  return {
    'calories': totalCalories,
    'protein': totalProtein,
    'carbs': totalCarbs,
    'fat': totalFat,
    'goal': calorieGoal,
    'meals': todayMeals,
  };
});

final nutritionProvider =
    StateNotifierProvider<NutritionNotifier, AsyncValue<Map<String, dynamic>>>(
  (ref) => NutritionNotifier(),
);

class NutritionNotifier
    extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  NutritionNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  final _box =
      HiveService.instance.getBox<MealModel>(AppConstants.nutritionBox);
  final _settingsBox =
      HiveService.instance.getDynamicBox(AppConstants.settingsBox);
  final _uuid = const Uuid();

  void _load() {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final todayMeals = _box.values
          .where((m) => m.date.isAfter(start) && m.date.isBefore(end))
          .toList();

      double calories = 0, protein = 0, carbs = 0, fat = 0;
      for (final meal in todayMeals) {
        calories += meal.totalCalories;
        protein += meal.totalProtein;
        carbs += meal.totalCarbs;
        fat += meal.totalFat;
      }

      final goal = _settingsBox.get('calorie_goal',
          defaultValue: AppConstants.defaultCalorieGoal) as double;

      state = AsyncValue.data({
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'goal': goal,
        'meals': todayMeals,
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addMeal({
    required String mealType,
    required List<FoodEntryModel> foods,
  }) async {
    final meal = MealModel(
      id: _uuid.v4(),
      mealType: mealType,
      date: DateTime.now(),
      foods: foods,
    );
    await _box.put(meal.id, meal);
    _load();
  }

  Future<void> deleteMeal(String id) async {
    final meal = _box.get(id);
    await meal?.delete();
    _load();
  }

  Future<void> setCalorieGoal(double goal) async {
    await _settingsBox.put('calorie_goal', goal);
    _load();
  }
}
