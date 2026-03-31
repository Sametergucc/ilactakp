import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/meal_model.dart';
import '../providers/nutrition_providers.dart';

class AddMealScreen extends ConsumerStatefulWidget {
  const AddMealScreen({super.key, required this.mealType});
  final String mealType;

  @override
  ConsumerState<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends ConsumerState<AddMealScreen> {
  final List<FoodEntryModel> _foods = [];

  String _getMealLabel(String type) {
    switch (type) {
      case 'breakfast': return 'Kahvaltı';
      case 'lunch': return 'Öğle Yemeği';
      case 'dinner': return 'Akşam Yemeği';
      case 'snack': return 'Atıştırma';
      default: return 'Öğün';
    }
  }

  void _addFood() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _AddFoodSheet(
        onAdd: (food) {
          setState(() => _foods.add(food));
        },
      ),
    );
  }

  Future<void> _save() async {
    if (_foods.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('En az bir besin ekleyin')));
      return;
    }
    await ref.read(nutritionProvider.notifier).addMeal(
          mealType: widget.mealType,
          foods: _foods,
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalCalories =
        _foods.fold<double>(0, (sum, f) => sum + f.calories);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getMealLabel(widget.mealType)),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Kaydet'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (totalCalories > 0)
            Container(
              padding: const EdgeInsets.all(16),
              color: AppTheme.nutritionColor.withValues(alpha: 0.08),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Toplam: ${totalCalories.toInt()} kcal',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.nutritionColor,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _foods.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.restaurant_outlined,
                            size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('Besin ekleyin'),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _addFood,
                          icon: const Icon(Icons.add),
                          label: const Text('Besin Ekle'),
                          style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.nutritionColor),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _foods.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final food = _foods[index];
                      return ListTile(
                        title: Text(food.name),
                        subtitle: Text(
                            'P: ${food.protein.toInt()}g  K: ${food.carbs.toInt()}g  Y: ${food.fat.toInt()}g'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${food.calories.toInt()} kcal',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.nutritionColor)),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () =>
                                  setState(() => _foods.removeAt(index)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFood,
        icon: const Icon(Icons.add),
        label: const Text('Besin Ekle'),
        backgroundColor: AppTheme.nutritionColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _AddFoodSheet extends StatefulWidget {
  const _AddFoodSheet({required this.onAdd});
  final ValueChanged<FoodEntryModel> onAdd;

  @override
  State<_AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends State<_AddFoodSheet> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text('Besin Ekle',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Besin Adı *', prefixIcon: Icon(Icons.food_bank_outlined)),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextFormField(
              controller: _caloriesController,
              decoration: const InputDecoration(labelText: 'Kalori *', suffixText: 'kcal'),
              keyboardType: TextInputType.number,
            )),
            const SizedBox(width: 8),
            Expanded(child: TextFormField(
              controller: _proteinController,
              decoration: const InputDecoration(labelText: 'Protein', suffixText: 'g'),
              keyboardType: TextInputType.number,
            )),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextFormField(
              controller: _carbsController,
              decoration: const InputDecoration(labelText: 'Karbonhidrat', suffixText: 'g'),
              keyboardType: TextInputType.number,
            )),
            const SizedBox(width: 8),
            Expanded(child: TextFormField(
              controller: _fatController,
              decoration: const InputDecoration(labelText: 'Yağ', suffixText: 'g'),
              keyboardType: TextInputType.number,
            )),
          ]),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (_nameController.text.isEmpty || _caloriesController.text.isEmpty) {
                return;
              }
              final food = FoodEntryModel(
                name: _nameController.text.trim(),
                calories: double.tryParse(_caloriesController.text) ?? 0,
                protein: double.tryParse(_proteinController.text) ?? 0,
                carbs: double.tryParse(_carbsController.text) ?? 0,
                fat: double.tryParse(_fatController.text) ?? 0,
              );
              widget.onAdd(food);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.nutritionColor,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}
