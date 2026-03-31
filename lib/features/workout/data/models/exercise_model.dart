import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'exercise_model.g.dart';

@HiveType(typeId: AppConstants.exerciseTypeId)
class ExerciseModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String muscleGroup;

  @HiveField(3)
  late String equipment;

  @HiveField(4)
  late String description;

  @HiveField(5)
  late bool isCustom;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.description,
    this.isCustom = false,
  });
}

@HiveType(typeId: AppConstants.exerciseSetTypeId)
class ExerciseSetModel extends HiveObject {
  @HiveField(0)
  late int setNumber;

  @HiveField(1)
  late double weight;

  @HiveField(2)
  late int reps;

  @HiveField(3)
  bool isCompleted = false;

  @HiveField(4)
  String? notes;

  ExerciseSetModel({
    required this.setNumber,
    required this.weight,
    required this.reps,
    this.isCompleted = false,
    this.notes,
  });
}

@HiveType(typeId: AppConstants.workoutExerciseTypeId)
class WorkoutExerciseModel extends HiveObject {
  @HiveField(0)
  late String exerciseId;

  @HiveField(1)
  late String exerciseName;

  @HiveField(2)
  late List<ExerciseSetModel> sets;

  @HiveField(3)
  int? restTimeSeconds;

  @HiveField(4)
  String? notes;

  WorkoutExerciseModel({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    this.restTimeSeconds,
    this.notes,
  });
}

const List<Map<String, String>> kDefaultExercises = [
  {'name': 'Bench Press', 'muscleGroup': 'Göğüs', 'equipment': 'Barbell'},
  {'name': 'Dumbbell Fly', 'muscleGroup': 'Göğüs', 'equipment': 'Dumbbell'},
  {'name': 'Push-up', 'muscleGroup': 'Göğüs', 'equipment': 'Bodyweight'},
  {'name': 'Incline Bench Press', 'muscleGroup': 'Göğüs', 'equipment': 'Barbell'},
  {'name': 'Cable Crossover', 'muscleGroup': 'Göğüs', 'equipment': 'Machine'},
  {'name': 'Pull-up', 'muscleGroup': 'Sırt', 'equipment': 'Bodyweight'},
  {'name': 'Barbell Row', 'muscleGroup': 'Sırt', 'equipment': 'Barbell'},
  {'name': 'Lat Pulldown', 'muscleGroup': 'Sırt', 'equipment': 'Machine'},
  {'name': 'Seated Cable Row', 'muscleGroup': 'Sırt', 'equipment': 'Machine'},
  {'name': 'Deadlift', 'muscleGroup': 'Sırt', 'equipment': 'Barbell'},
  {'name': 'Overhead Press', 'muscleGroup': 'Omuz', 'equipment': 'Barbell'},
  {'name': 'Lateral Raise', 'muscleGroup': 'Omuz', 'equipment': 'Dumbbell'},
  {'name': 'Front Raise', 'muscleGroup': 'Omuz', 'equipment': 'Dumbbell'},
  {'name': 'Rear Delt Fly', 'muscleGroup': 'Omuz', 'equipment': 'Dumbbell'},
  {'name': 'Shrugs', 'muscleGroup': 'Omuz', 'equipment': 'Barbell'},
  {'name': 'Barbell Curl', 'muscleGroup': 'Biceps', 'equipment': 'Barbell'},
  {'name': 'Dumbbell Curl', 'muscleGroup': 'Biceps', 'equipment': 'Dumbbell'},
  {'name': 'Hammer Curl', 'muscleGroup': 'Biceps', 'equipment': 'Dumbbell'},
  {'name': 'Preacher Curl', 'muscleGroup': 'Biceps', 'equipment': 'Machine'},
  {'name': 'Tricep Pushdown', 'muscleGroup': 'Triceps', 'equipment': 'Machine'},
  {'name': 'Skull Crusher', 'muscleGroup': 'Triceps', 'equipment': 'Barbell'},
  {'name': 'Dips', 'muscleGroup': 'Triceps', 'equipment': 'Bodyweight'},
  {'name': 'Overhead Tricep Extension', 'muscleGroup': 'Triceps', 'equipment': 'Dumbbell'},
  {'name': 'Squat', 'muscleGroup': 'Bacak', 'equipment': 'Barbell'},
  {'name': 'Leg Press', 'muscleGroup': 'Bacak', 'equipment': 'Machine'},
  {'name': 'Lunges', 'muscleGroup': 'Bacak', 'equipment': 'Bodyweight'},
  {'name': 'Leg Extension', 'muscleGroup': 'Bacak', 'equipment': 'Machine'},
  {'name': 'Leg Curl', 'muscleGroup': 'Bacak', 'equipment': 'Machine'},
  {'name': 'Romanian Deadlift', 'muscleGroup': 'Bacak', 'equipment': 'Barbell'},
  {'name': 'Calf Raise', 'muscleGroup': 'Bacak', 'equipment': 'Machine'},
  {'name': 'Hip Thrust', 'muscleGroup': 'Bacak', 'equipment': 'Barbell'},
  {'name': 'Plank', 'muscleGroup': 'Karın', 'equipment': 'Bodyweight'},
  {'name': 'Crunch', 'muscleGroup': 'Karın', 'equipment': 'Bodyweight'},
  {'name': 'Russian Twist', 'muscleGroup': 'Karın', 'equipment': 'Bodyweight'},
  {'name': 'Leg Raise', 'muscleGroup': 'Karın', 'equipment': 'Bodyweight'},
  {'name': 'Mountain Climber', 'muscleGroup': 'Karın', 'equipment': 'Bodyweight'},
  {'name': 'Running', 'muscleGroup': 'Kardio', 'equipment': 'None'},
  {'name': 'Cycling', 'muscleGroup': 'Kardio', 'equipment': 'Machine'},
  {'name': 'Jump Rope', 'muscleGroup': 'Kardio', 'equipment': 'Equipment'},
  {'name': 'Burpee', 'muscleGroup': 'Kardio', 'equipment': 'Bodyweight'},
  {'name': 'Box Jump', 'muscleGroup': 'Kardio', 'equipment': 'Equipment'},
  {'name': 'Battle Rope', 'muscleGroup': 'Kardio', 'equipment': 'Equipment'},
  {'name': 'Face Pull', 'muscleGroup': 'Omuz', 'equipment': 'Machine'},
  {'name': 'Cable Fly', 'muscleGroup': 'Göğüs', 'equipment': 'Machine'},
  {'name': 'T-Bar Row', 'muscleGroup': 'Sırt', 'equipment': 'Barbell'},
  {'name': 'Good Morning', 'muscleGroup': 'Sırt', 'equipment': 'Barbell'},
  {'name': 'Sumo Deadlift', 'muscleGroup': 'Bacak', 'equipment': 'Barbell'},
  {'name': 'Goblet Squat', 'muscleGroup': 'Bacak', 'equipment': 'Dumbbell'},
  {'name': 'Step-Up', 'muscleGroup': 'Bacak', 'equipment': 'Bodyweight'},
  {'name': 'Nordic Curl', 'muscleGroup': 'Bacak', 'equipment': 'Bodyweight'},
  {'name': 'Ab Wheel Rollout', 'muscleGroup': 'Karın', 'equipment': 'Equipment'},
];
