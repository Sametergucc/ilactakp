import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/medications/data/models/medication_model.dart';
import '../../features/medications/data/models/medication_log_model.dart';
import '../../features/workout/data/models/workout_model.dart';
import '../../features/workout/data/models/workout_log_model.dart';
import '../../features/workout/data/models/exercise_model.dart';
import '../../features/body_metrics/data/models/body_metric_model.dart';
import '../../features/nutrition/data/models/meal_model.dart';
import '../../features/nutrition/data/models/food_entry_model.dart';
import '../../features/water/data/models/water_entry_model.dart';
import '../../features/sleep/data/models/sleep_entry_model.dart';
import '../../features/health_metrics/data/models/health_metric_model.dart';
import '../../features/mood/data/models/mood_entry_model.dart';
import '../../features/ai_assistant/data/models/ai_message_model.dart';
import '../constants/app_constants.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  Future<void> initialize() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(appDocDir.path);

    _registerAdapters();
    await _openBoxes();
  }

  void _registerAdapters() {
    Hive.registerAdapter(MedicationModelAdapter());
    Hive.registerAdapter(MedicationLogModelAdapter());
    Hive.registerAdapter(WorkoutModelAdapter());
    Hive.registerAdapter(WorkoutLogModelAdapter());
    Hive.registerAdapter(ExerciseModelAdapter());
    Hive.registerAdapter(WorkoutExerciseModelAdapter());
    Hive.registerAdapter(ExerciseSetModelAdapter());
    Hive.registerAdapter(BodyMetricModelAdapter());
    Hive.registerAdapter(MealModelAdapter());
    Hive.registerAdapter(FoodEntryModelAdapter());
    Hive.registerAdapter(WaterEntryModelAdapter());
    Hive.registerAdapter(SleepEntryModelAdapter());
    Hive.registerAdapter(BloodPressureModelAdapter());
    Hive.registerAdapter(HeartRateModelAdapter());
    Hive.registerAdapter(BloodSugarModelAdapter());
    Hive.registerAdapter(MoodEntryModelAdapter());
    Hive.registerAdapter(AiMessageModelAdapter());
  }

  Future<void> _openBoxes() async {
    await Hive.openBox<MedicationModel>(AppConstants.medicationsBox);
    await Hive.openBox<MedicationLogModel>(AppConstants.medicationLogsBox);
    await Hive.openBox<WorkoutModel>(AppConstants.workoutsBox);
    await Hive.openBox<WorkoutLogModel>(AppConstants.workoutLogsBox);
    await Hive.openBox<ExerciseModel>(AppConstants.exerciseLibraryBox);
    await Hive.openBox<BodyMetricModel>(AppConstants.bodyMetricsBox);
    await Hive.openBox<MealModel>(AppConstants.nutritionBox);
    await Hive.openBox<WaterEntryModel>(AppConstants.waterBox);
    await Hive.openBox<SleepEntryModel>(AppConstants.sleepBox);
    await Hive.openBox<AiMessageModel>(AppConstants.aiChatBox);
    await Hive.openBox(AppConstants.settingsBox);
    await Hive.openBox(AppConstants.userBox);
    await _openHealthMetricsBoxes();
    await _openMoodBox();
  }

  Future<void> _openHealthMetricsBoxes() async {
    await Hive.openBox<BloodPressureModel>(
        '${AppConstants.healthMetricsBox}_bp');
    await Hive.openBox<HeartRateModel>('${AppConstants.healthMetricsBox}_hr');
    await Hive.openBox<BloodSugarModel>('${AppConstants.healthMetricsBox}_bs');
  }

  Future<void> _openMoodBox() async {
    await Hive.openBox<MoodEntryModel>(AppConstants.moodBox);
  }

  Box<T> getBox<T>(String name) => Hive.box<T>(name);
  Box getDynamicBox(String name) => Hive.box(name);

  Future<void> clearAll() async {
    await Hive.deleteFromDisk();
  }
}
