import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../models/workout_model.dart';
import '../models/exercise_model.dart';

class WorkoutRepository {
  final Box<WorkoutModel> _workoutsBox =
      HiveService.instance.getBox<WorkoutModel>(AppConstants.workoutsBox);
  final Box<WorkoutLogModel> _logsBox =
      HiveService.instance.getBox<WorkoutLogModel>(AppConstants.workoutLogsBox);
  final Box<ExerciseModel> _exercisesBox =
      HiveService.instance.getBox<ExerciseModel>(AppConstants.exerciseLibraryBox);
  final _uuid = const Uuid();

  Future<void> initExerciseLibrary() async {
    if (_exercisesBox.isEmpty) {
      for (final ex in kDefaultExercises) {
        final exercise = ExerciseModel(
          id: _uuid.v4(),
          name: ex['name']!,
          muscleGroup: ex['muscleGroup']!,
          equipment: ex['equipment']!,
          description: '',
          isCustom: false,
        );
        await _exercisesBox.put(exercise.id, exercise);
      }
    }
  }

  List<ExerciseModel> getAllExercises() {
    return _exercisesBox.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<ExerciseModel> searchExercises(String query) {
    return _exercisesBox.values
        .where((e) =>
            e.name.toLowerCase().contains(query.toLowerCase()) ||
            e.muscleGroup.toLowerCase().contains(query.toLowerCase()))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<ExerciseModel> getExercisesByMuscleGroup(String group) {
    return _exercisesBox.values
        .where((e) => e.muscleGroup == group)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<WorkoutModel> getAllWorkouts() {
    return _workoutsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  WorkoutModel? getWorkoutById(String id) {
    try {
      return _workoutsBox.values.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addWorkout(WorkoutModel workout) async {
    await _workoutsBox.put(workout.id, workout);
  }

  Future<void> updateWorkout(WorkoutModel workout) async {
    await workout.save();
  }

  Future<void> deleteWorkout(String id) async {
    final workout = getWorkoutById(id);
    await workout?.delete();
  }

  List<WorkoutLogModel> getAllLogs() {
    return _logsBox.values.toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  List<WorkoutLogModel> getRecentLogs({int limit = 10}) {
    return getAllLogs().take(limit).toList();
  }

  WorkoutLogModel? getLastLog() {
    final logs = getAllLogs();
    return logs.isNotEmpty ? logs.first : null;
  }

  Future<WorkoutLogModel> startWorkoutLog(WorkoutModel workout) async {
    final log = WorkoutLogModel(
      id: _uuid.v4(),
      workoutId: workout.id,
      workoutName: workout.name,
      startTime: DateTime.now(),
      completedExercises: workout.exercises
          .map((e) => WorkoutExerciseModel(
                exerciseId: e.exerciseId,
                exerciseName: e.exerciseName,
                sets: e.sets
                    .map((s) => ExerciseSetModel(
                          setNumber: s.setNumber,
                          weight: s.weight,
                          reps: s.reps,
                          isCompleted: false,
                        ))
                    .toList(),
                restTimeSeconds: e.restTimeSeconds,
              ))
          .toList(),
    );
    await _logsBox.put(log.id, log);
    return log;
  }

  Future<void> finishWorkoutLog(String logId) async {
    final log = _logsBox.get(logId);
    if (log != null) {
      log.endTime = DateTime.now();
      await log.save();
    }
  }

  Future<void> updateWorkoutLog(WorkoutLogModel log) async {
    await log.save();
  }

  List<Map<String, dynamic>> getExerciseProgress(String exerciseName,
      {int days = 90}) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final result = <Map<String, dynamic>>[];

    for (final log in _logsBox.values) {
      if (log.startTime.isBefore(startDate)) continue;
      for (final exercise in log.completedExercises) {
        if (exercise.exerciseName != exerciseName) continue;
        final completedSets =
            exercise.sets.where((s) => s.isCompleted).toList();
        if (completedSets.isEmpty) continue;
        final maxWeight = completedSets
            .map((s) => s.weight)
            .reduce((a, b) => a > b ? a : b);
        result.add({
          'date': log.startTime,
          'maxWeight': maxWeight,
          'totalVolume': completedSets
              .fold<double>(0, (sum, s) => sum + s.weight * s.reps),
        });
      }
    }

    result.sort((a, b) =>
        (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    return result;
  }

  int getWorkoutStreak() {
    final logs = getAllLogs();
    if (logs.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final dayLogs = logs.where((l) =>
          l.startTime.year == checkDate.year &&
          l.startTime.month == checkDate.month &&
          l.startTime.day == checkDate.day);

      if (dayLogs.isNotEmpty) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (i == 0) {
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }
}
