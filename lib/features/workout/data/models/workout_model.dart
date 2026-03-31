import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import 'exercise_model.dart';

part 'workout_model.g.dart';

@HiveType(typeId: AppConstants.workoutTypeId)
class WorkoutModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String muscleGroups;

  @HiveField(3)
  late List<WorkoutExerciseModel> exercises;

  @HiveField(4)
  String? notes;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  late bool isTemplate;

  WorkoutModel({
    required this.id,
    required this.name,
    required this.muscleGroups,
    required this.exercises,
    this.notes,
    required this.createdAt,
    this.isTemplate = false,
  });
}

@HiveType(typeId: AppConstants.workoutLogTypeId)
class WorkoutLogModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String workoutId;

  @HiveField(2)
  late String workoutName;

  @HiveField(3)
  late DateTime startTime;

  @HiveField(4)
  DateTime? endTime;

  @HiveField(5)
  late List<WorkoutExerciseModel> completedExercises;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  int? caloriesBurned;

  WorkoutLogModel({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.startTime,
    this.endTime,
    required this.completedExercises,
    this.notes,
    this.caloriesBurned,
  });

  Duration get duration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime);
  }
}
