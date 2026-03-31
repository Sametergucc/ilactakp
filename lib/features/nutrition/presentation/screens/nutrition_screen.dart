import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../providers/nutrition_providers.dart';
import '../../data/models/meal_model.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  static const List<Map<String, dynamic>> _mealTypes = [
    {'type': 'breakfast', 'label': 'Kahvaltı', 'icon': Icons.free_breakfast},
    {'type': 'lunch', 'label': 'Öğle', 'icon': Icons.lunch_dining},
    {'type': 'dinner', 'label': 'Akşam', 'icon': Icons.dinner_dining},
    {'type': 'snack', 'label': 'Atıştırma', 'icon': Icons.cookie},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nutritionAsync = ref.watch(nutritionProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beslenme'),
        actions: [
          IconButton(
            icon: const Icon(Icons.water_drop_outlined),
            onPressed: () => context.push('/nutrition/water'),
            tooltip: 'Su Takibi',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showOptions(context, ref, nutritionAsync),
          ),
        ],
      ),
      body: nutritionAsync.when(
        data: (data) {
          final calories = data['calories'] as double;
          final protein = data['protein'] as double;
          final carbs = data['carbs'] as double;
          final fat = data['fat'] as double;
          final goal = data['goal'] as double;
          final meals = data['meals'] as List<MealModel>;
          final remaining = (goal - calories).clamp(0.0, goal);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _CalorieRing(
                          calories: calories,
                          goal: goal,
                          remaining: remaining),
                      const SizedBox(height: 16),
                      _MacroCard(
                          protein: protein, carbs: carbs, fat: fat),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Öğünler',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: _mealTypes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final mealType = _mealTypes[index];
                    final typeMeals = meals
                        .where((m) => m.mealType == mealType['type'])
                        .toList();
                    return _MealTypeCard(
                      mealType: mealType['type'] as String,
                      label: mealType['label'] as String,
                      icon: mealType['icon'] as IconData,
                      meals: typeMeals,
                      onAdd: () => context.push(
                          '/nutrition/add-meal?type=${mealType['type']}'),
                      onDelete: (id) =>
                          ref.read(nutritionProvider.notifier).deleteMeal(id),
                    );
                  },
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
      ),
    );
  }

  void _showOptions(BuildContext context, WidgetRef ref,
      AsyncValue<Map<String, dynamic>> nutritionAsync) {
    final goal = nutritionAsync.valueOrNull?['goal'] as double? ?? 2000;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Kalori Hedefini Değiştir'),
              onTap: () {
                Navigator.pop(ctx);
                _showGoalDialog(context, ref, goal);
              },
            ),
            ListTile(
              leading: const Icon(Icons.water_drop),
              title: const Text('Su Takibi'),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/nutrition/water');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bedtime),
              title: const Text('Uyku Takibi'),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/nutrition/sleep');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Sağlık Metrikleri'),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/nutrition/health-metrics');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalDialog(
      BuildContext context, WidgetRef ref, double currentGoal) {
    final controller =
        TextEditingController(text: currentGoal.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Günlük Kalori Hedefi'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Kalori (kcal)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal')),
          FilledButton(
            onPressed: () {
              final goal = double.tryParse(controller.text);
              if (goal != null) {
                ref
                    .read(nutritionProvider.notifier)
                    .setCalorieGoal(goal);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}

class _CalorieRing extends StatelessWidget {
  const _CalorieRing({
    required this.calories,
    required this.goal,
    required this.remaining,
  });

  final double calories;
  final double goal;
  final double remaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction = (calories / goal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 12,
                    backgroundColor:
                        AppTheme.nutritionColor.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.nutritionColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      calories.toInt().toString(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.nutritionColor,
                      ),
                    ),
                    Text(
                      'kcal',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CalorieStat(
                  label: 'Hedef',
                  value: goal.toInt().toString(),
                  color: theme.colorScheme.primary,
                ),
                _CalorieStat(
                  label: 'Tüketilen',
                  value: calories.toInt().toString(),
                  color: AppTheme.nutritionColor,
                ),
                _CalorieStat(
                  label: 'Kalan',
                  value: remaining.toInt().toString(),
                  color: remaining > 0
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalorieStat extends StatelessWidget {
  const _CalorieStat(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label,
              style: Theme.of(context).textTheme.bodySmall),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  const _MacroCard(
      {required this.protein, required this.carbs, required this.fat});
  final double protein;
  final double carbs;
  final double fat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = protein + carbs + fat;
    final proteinPct = total > 0 ? (protein / total * 100).round() : 0;
    final carbsPct = total > 0 ? (carbs / total * 100).round() : 0;
    final fatPct = total > 0 ? (fat / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MacroItem(
            label: 'Protein',
            value: protein,
            pct: proteinPct,
            color: const Color(0xFF4F46E5),
          ),
          _MacroItem(
            label: 'Karbonhidrat',
            value: carbs,
            pct: carbsPct,
            color: const Color(0xFF10B981),
          ),
          _MacroItem(
            label: 'Yağ',
            value: fat,
            pct: fatPct,
            color: const Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  const _MacroItem({
    required this.label,
    required this.value,
    required this.pct,
    required this.color,
  });

  final String label;
  final double value;
  final int pct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '${value.toInt()}g',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          '$pct%',
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _MealTypeCard extends StatelessWidget {
  const _MealTypeCard({
    required this.mealType,
    required this.label,
    required this.icon,
    required this.meals,
    required this.onAdd,
    required this.onDelete,
  });

  final String mealType;
  final String label;
  final IconData icon;
  final List<MealModel> meals;
  final VoidCallback onAdd;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalCalories =
        meals.fold<double>(0, (sum, m) => sum + m.totalCalories);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.nutritionColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.nutritionColor, size: 20),
            ),
            title: Text(
              label,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (totalCalories > 0)
                  Text(
                    '${totalCalories.toInt()} kcal',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.nutritionColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add, size: 20),
                  onPressed: onAdd,
                  color: AppTheme.nutritionColor,
                ),
              ],
            ),
          ),
          if (meals.isNotEmpty) ...[
            const Divider(height: 1),
            ...meals.expand((meal) => meal.foods.map((food) => ListTile(
                  dense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  title: Text(food.name,
                      style: theme.textTheme.bodySmall),
                  trailing: Text(
                    '${food.calories.toInt()} kcal',
                    style: theme.textTheme.bodySmall,
                  ),
                ))),
          ],
        ],
      ),
    );
  }
}
