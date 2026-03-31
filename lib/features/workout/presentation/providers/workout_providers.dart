import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/workout_model.dart';
import '../../data/models/exercise_model.dart';
import '../../data/repositories/workout_repository.dart';
import 'package:uuid/uuid.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final repo = WorkoutRepository();
  repo.initExerciseLibrary();
  return repo;
});

final workoutsProvider =
    StateNotifierProvider<WorkoutsNotifier, AsyncValue<List<WorkoutModel>>>(
  (ref) => WorkoutsNotifier(ref.watch(workoutRepositoryProvider)),
);

final exercisesProvider = Provider<List<ExerciseModel>>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return repo.getAllExercises();
});

final exerciseSearchProvider =
    StateNotifierProvider<ExerciseSearchNotifier, List<ExerciseModel>>((ref) {
  return ExerciseSearchNotifier(ref.watch(workoutRepositoryProvider));
});

final workoutLogsProvider =
    Provider<List<WorkoutLogModel>>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return repo.getAllLogs();
});

final activeWorkoutLogProvider =
    StateNotifierProvider<ActiveWorkoutNotifier, WorkoutLogModel?>((ref) {
  return ActiveWorkoutNotifier(ref.watch(workoutRepositoryProvider));
});

final workoutStreakProvider = Provider<int>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return repo.getWorkoutStreak();
});

class WorkoutsNotifier extends StateNotifier<AsyncValue<List<WorkoutModel>>> {
  WorkoutsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  final WorkoutRepository _repository;
  final _uuid = const Uuid();

  void _load() {
    try {
      state = AsyncValue.data(_repository.getAllWorkouts());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addWorkout({
    required String name,
    required String muscleGroups,
    required List<WorkoutExerciseModel> exercises,
    String? notes,
    bool isTemplate = false,
  }) async {
    final workout = WorkoutModel(
      id: _uuid.v4(),
      name: name,
      muscleGroups: muscleGroups,
      exercises: exercises,
      notes: notes,
      createdAt: DateTime.now(),
      isTemplate: isTemplate,
    );
    await _repository.addWorkout(workout);
    _load();
  }

  Future<void> deleteWorkout(String id) async {
    await _repository.deleteWorkout(id);
    _load();
  }

  void refresh() => _load();
}

class ExerciseSearchNotifier extends StateNotifier<List<ExerciseModel>> {
  ExerciseSearchNotifier(this._repository)
      : super(_repository.getAllExercises());

  final WorkoutRepository _repository;

  void search(String query) {
    if (query.isEmpty) {
      state = _repository.getAllExercises();
    } else {
      state = _repository.searchExercises(query);
    }
  }

  void filterByMuscleGroup(String? group) {
    if (group == null || group == 'Tümü') {
      state = _repository.getAllExercises();
    } else {
      state = _repository.getExercisesByMuscleGroup(group);
    }
  }
}

class ActiveWorkoutNotifier extends StateNotifier<WorkoutLogModel?> {
  ActiveWorkoutNotifier(this._repository) : super(null);

  final WorkoutRepository _repository;

  Future<void> startWorkout(WorkoutModel workout) async {
    final log = await _repository.startWorkoutLog(workout);
    state = log;
  }

  void updateLog(WorkoutLogModel log) {
    state = log;
    _repository.updateWorkoutLog(log);
  }

  Future<void> finishWorkout() async {
    if (state != null) {
      await _repository.finishWorkoutLog(state!.id);
      state = null;
    }
  }

  void cancelWorkout() {
    state = null;
  }
}
