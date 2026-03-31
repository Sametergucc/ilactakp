import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/exercise_model.dart';
import '../providers/workout_providers.dart';

class AddWorkoutScreen extends ConsumerStatefulWidget {
  const AddWorkoutScreen({super.key});

  @override
  ConsumerState<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends ConsumerState<AddWorkoutScreen> {
  final _nameController = TextEditingController();
  final _muscleGroupController = TextEditingController();
  final List<WorkoutExerciseModel> _selectedExercises = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _muscleGroupController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Antrenman adı gerekli')));
      return;
    }
    if (_selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('En az bir egzersiz ekleyin')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(workoutsProvider.notifier).addWorkout(
            name: _nameController.text.trim(),
            muscleGroups: _muscleGroupController.text.trim().isEmpty
                ? 'Karma'
                : _muscleGroupController.text.trim(),
            exercises: _selectedExercises,
          );
      if (mounted) context.pop();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addExercise(ExerciseModel exercise) {
    setState(() {
      _selectedExercises.add(
        WorkoutExerciseModel(
          exerciseId: exercise.id,
          exerciseName: exercise.name,
          sets: [
            ExerciseSetModel(setNumber: 1, weight: 0, reps: 10),
          ],
          restTimeSeconds: 60,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allExercises = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrenman Oluştur'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submit,
            child: const Text('Kaydet'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Antrenman Adı *',
              prefixIcon: Icon(Icons.fitness_center),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _muscleGroupController,
            decoration: const InputDecoration(
              labelText: 'Kas Grubu (Ör: Göğüs, Sırt)',
              prefixIcon: Icon(Icons.category_outlined),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Egzersizler',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              TextButton.icon(
                onPressed: () => _showExercisePicker(allExercises),
                icon: const Icon(Icons.add),
                label: const Text('Ekle'),
              ),
            ],
          ),
          if (_selectedExercises.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                  child: Text('Henüz egzersiz eklenmedi')),
            )
          else
            ..._selectedExercises.asMap().entries.map((entry) {
              final index = entry.key;
              final exercise = entry.value;
              return _ExerciseCard(
                exercise: exercise,
                index: index,
                onRemove: () => setState(() => _selectedExercises.removeAt(index)),
                onSetsChanged: (sets) {
                  setState(() => _selectedExercises[index] = WorkoutExerciseModel(
                        exerciseId: exercise.exerciseId,
                        exerciseName: exercise.exerciseName,
                        sets: sets,
                        restTimeSeconds: exercise.restTimeSeconds,
                      ));
                },
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.workoutColor,
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Antrenmanı Kaydet'),
          ),
        ),
      ),
    );
  }

  void _showExercisePicker(List<ExerciseModel> exercises) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          final searchController = TextEditingController();
          return StatefulBuilder(
            builder: (context, setModalState) {
              final filtered = searchController.text.isEmpty
                  ? exercises
                  : exercises
                      .where((e) =>
                          e.name
                              .toLowerCase()
                              .contains(searchController.text.toLowerCase()) ||
                          e.muscleGroup
                              .toLowerCase()
                              .contains(searchController.text.toLowerCase()))
                      .toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: searchController,
                          decoration: const InputDecoration(
                            hintText: 'Egzersiz ara...',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final ex = filtered[index];
                        return ListTile(
                          title: Text(ex.name),
                          subtitle: Text('${ex.muscleGroup} • ${ex.equipment}'),
                          trailing: const Icon(Icons.add),
                          onTap: () {
                            _addExercise(ex);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.index,
    required this.onRemove,
    required this.onSetsChanged,
  });

  final WorkoutExerciseModel exercise;
  final int index;
  final VoidCallback onRemove;
  final ValueChanged<List<ExerciseSetModel>> onSetsChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${index + 1}. ${exercise.exerciseName}',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: onRemove,
                color: theme.colorScheme.error,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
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
            ],
          ),
          ...exercise.sets.asMap().entries.map((entry) {
            final i = entry.key;
            final set = entry.value;
            return _SetRow(
              set: set,
              setIndex: i,
              onChanged: (newSet) {
                final newSets = List<ExerciseSetModel>.from(exercise.sets);
                newSets[i] = newSet;
                onSetsChanged(newSets);
              },
            );
          }),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              final newSets = List<ExerciseSetModel>.from(exercise.sets)
                ..add(ExerciseSetModel(
                  setNumber: exercise.sets.length + 1,
                  weight: exercise.sets.isNotEmpty
                      ? exercise.sets.last.weight
                      : 0,
                  reps: exercise.sets.isNotEmpty ? exercise.sets.last.reps : 10,
                ));
              onSetsChanged(newSets);
            },
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Set Ekle'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.set,
    required this.setIndex,
    required this.onChanged,
  });

  final ExerciseSetModel set;
  final int setIndex;
  final ValueChanged<ExerciseSetModel> onChanged;

  @override
  Widget build(BuildContext context) {
    final weightController =
        TextEditingController(text: set.weight.toString());
    final repsController = TextEditingController(text: set.reps.toString());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${setIndex + 1}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: TextField(
              controller: weightController,
              textAlign: TextAlign.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onChanged: (v) => onChanged(
                ExerciseSetModel(
                  setNumber: set.setNumber,
                  weight: double.tryParse(v) ?? 0,
                  reps: set.reps,
                ),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: repsController,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onChanged: (v) => onChanged(
                ExerciseSetModel(
                  setNumber: set.setNumber,
                  weight: set.weight,
                  reps: int.tryParse(v) ?? 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
