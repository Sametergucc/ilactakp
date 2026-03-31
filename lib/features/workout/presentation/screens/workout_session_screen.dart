import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/notification_service.dart';
import '../../data/models/exercise_model.dart';
import '../../data/models/workout_model.dart';
import '../providers/workout_providers.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key, required this.workoutId});
  final String workoutId;

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isResting = false;
  int _restSecondsLeft = 0;
  Timer? _restTimer;
  late WorkoutLogModel _activeLog;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final repo = ref.read(workoutRepositoryProvider);
      final workout = repo.getWorkoutById(widget.workoutId);
      if (workout != null) {
        ref.read(activeWorkoutLogProvider.notifier).startWorkout(workout);
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  void _startRestTimer(int seconds) {
    _restTimer?.cancel();
    setState(() {
      _isResting = true;
      _restSecondsLeft = seconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_restSecondsLeft <= 0) {
        t.cancel();
        setState(() => _isResting = false);
        NotificationService.instance.showRestTimerNotification(seconds: 0);
      } else {
        setState(() => _restSecondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }

  String get _elapsedFormatted {
    final h = _elapsedSeconds ~/ 3600;
    final m = (_elapsedSeconds % 3600) ~/ 60;
    final s = _elapsedSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _finishWorkout() async {
    _timer?.cancel();
    _restTimer?.cancel();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Antrenmanı Bitir'),
        content: Text('Toplam süre: $_elapsedFormatted\nAntrenmanı tamamlamak istiyor musun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Devam Et'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bitir'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(activeWorkoutLogProvider.notifier).finishWorkout();
      ref.read(workoutsProvider.notifier).refresh();
      if (mounted) context.go('/fitness');
    } else {
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeLog = ref.watch(activeWorkoutLogProvider);

    if (activeLog == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Antrenman')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(activeLog.workoutName),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Çıkış'),
                content: const Text('Antrenman iptal edilsin mi?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Devam Et'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error),
                    child: const Text('İptal Et'),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              ref.read(activeWorkoutLogProvider.notifier).cancelWorkout();
              if (context.mounted) context.go('/fitness');
            }
          },
        ),
        actions: [
          FilledButton(
            onPressed: _finishWorkout,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('Bitir'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: AppTheme.workoutColor.withValues(alpha: 0.08),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Süre',
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(
                      _elapsedFormatted,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.workoutColor,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                if (_isResting)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer,
                            color: Color(0xFFF59E0B), size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '$_restSecondsLeft sn',
                          style: const TextStyle(
                            color: Color(0xFFF59E0B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activeLog.completedExercises.length,
              itemBuilder: (context, index) {
                final exercise = activeLog.completedExercises[index];
                return _SessionExerciseCard(
                  exercise: exercise,
                  exerciseIndex: index,
                  onSetCompleted: (setIndex, completed) {
                    final updatedLog = _updateSetCompleted(
                        activeLog, index, setIndex, completed);
                    ref
                        .read(activeWorkoutLogProvider.notifier)
                        .updateLog(updatedLog);
                    if (completed && exercise.restTimeSeconds != null) {
                      _startRestTimer(exercise.restTimeSeconds!);
                    }
                  },
                  onRestStart: (seconds) => _startRestTimer(seconds),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  WorkoutLogModel _updateSetCompleted(
      WorkoutLogModel log, int exerciseIndex, int setIndex, bool completed) {
    final exercises =
        List<WorkoutExerciseModel>.from(log.completedExercises);
    final sets = List<ExerciseSetModel>.from(exercises[exerciseIndex].sets);
    sets[setIndex] = ExerciseSetModel(
      setNumber: sets[setIndex].setNumber,
      weight: sets[setIndex].weight,
      reps: sets[setIndex].reps,
      isCompleted: completed,
    );
    exercises[exerciseIndex] = WorkoutExerciseModel(
      exerciseId: exercises[exerciseIndex].exerciseId,
      exerciseName: exercises[exerciseIndex].exerciseName,
      sets: sets,
      restTimeSeconds: exercises[exerciseIndex].restTimeSeconds,
    );
    return WorkoutLogModel(
      id: log.id,
      workoutId: log.workoutId,
      workoutName: log.workoutName,
      startTime: log.startTime,
      endTime: log.endTime,
      completedExercises: exercises,
    );
  }
}

class _SessionExerciseCard extends StatelessWidget {
  const _SessionExerciseCard({
    required this.exercise,
    required this.exerciseIndex,
    required this.onSetCompleted,
    required this.onRestStart,
  });

  final WorkoutExerciseModel exercise;
  final int exerciseIndex;
  final void Function(int setIndex, bool completed) onSetCompleted;
  final ValueChanged<int> onRestStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedSets = exercise.sets.where((s) => s.isCompleted).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.workoutColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.fitness_center,
                      color: AppTheme.workoutColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    exercise.exerciseName,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '$completedSets/${exercise.sets.length} set',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.workoutColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                    child: Text('Set',
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.center)),
                Expanded(
                    child: Text('Kg',
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.center)),
                Expanded(
                    child: Text('Tekrar',
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.center)),
                const SizedBox(width: 40),
              ],
            ),
          ),
          const SizedBox(height: 4),
          ...exercise.sets.asMap().entries.map((entry) {
            final i = entry.key;
            final set = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${i + 1}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: set.isCompleted
                            ? const Color(0xFF10B981)
                            : null,
                        fontWeight: set.isCompleted
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${set.weight}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${set.reps}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Checkbox(
                      value: set.isCompleted,
                      onChanged: (v) => onSetCompleted(i, v ?? false),
                      activeColor: const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                ],
              ),
            );
          }),
          if (exercise.restTimeSeconds != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                onPressed: () => onRestStart(exercise.restTimeSeconds!),
                icon: const Icon(Icons.timer, size: 16),
                label: Text(
                    'Dinlenme: ${exercise.restTimeSeconds}sn'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                ),
              ),
            ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
