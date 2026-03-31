import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'meal_model.g.dart';

@HiveType(typeId: AppConstants.mealTypeId)
class MealModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String mealType;

  @HiveField(2)
  late DateTime date;

  @HiveField(3)
  late List<FoodEntryModel> foods;

  MealModel({
    required this.id,
    required this.mealType,
    required this.date,
    required this.foods,
  });

  double get totalCalories =>
      foods.fold(0, (sum, f) => sum + f.calories);
  double get totalProtein =>
      foods.fold(0, (sum, f) => sum + f.protein);
  double get totalCarbs =>
      foods.fold(0, (sum, f) => sum + f.carbs);
  double get totalFat =>
      foods.fold(0, (sum, f) => sum + f.fat);
}

@HiveType(typeId: AppConstants.foodEntryTypeId)
class FoodEntryModel extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  late double calories;

  @HiveField(2)
  late double protein;

  @HiveField(3)
  late double carbs;

  @HiveField(4)
  late double fat;

  @HiveField(5)
  double? servingSize;

  @HiveField(6)
  String? servingUnit;

  FoodEntryModel({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.servingSize,
    this.servingUnit,
  });
}
