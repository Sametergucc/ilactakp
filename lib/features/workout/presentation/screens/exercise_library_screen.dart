import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/workout_providers.dart';

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final _searchController = TextEditingController();
  String? _selectedMuscleGroup;

  static const List<String> _muscleGroups = [
    'Tümü', 'Göğüs', 'Sırt', 'Omuz', 'Biceps', 'Triceps', 'Bacak', 'Karın', 'Kardio',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercises = ref.watch(exerciseSearchProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz Kütüphanesi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Egzersiz ara...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) {
                ref.read(exerciseSearchProvider.notifier).search(v);
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _muscleGroups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final group = _muscleGroups[index];
                final isSelected = _selectedMuscleGroup == group ||
                    (_selectedMuscleGroup == null && group == 'Tümü');
                return FilterChip(
                  label: Text(group),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedMuscleGroup = group);
                    ref.read(exerciseSearchProvider.notifier)
                        .filterByMuscleGroup(group);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final ex = exercises[index];
                return ListTile(
                  title: Text(ex.name),
                  subtitle: Text('${ex.muscleGroup} • ${ex.equipment}'),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.fitness_center,
                        color: theme.colorScheme.primary, size: 18),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
