import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/water_providers.dart';

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});

  static const List<Map<String, dynamic>> _quickAmounts = [
    {'label': 'Bardak', 'amount': 200, 'icon': Icons.local_cafe},
    {'label': 'Büyük\nBardak', 'amount': 350, 'icon': Icons.coffee},
    {'label': 'Şişe\n(500ml)', 'amount': 500, 'icon': Icons.water_drop},
    {'label': 'Büyük\nŞişe', 'amount': 750, 'icon': Icons.local_drink},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waterAsync = ref.watch(waterProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Su Takibi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showGoalSettings(context, ref, waterAsync),
          ),
        ],
      ),
      body: waterAsync.when(
        data: (data) {
          final consumed = data['consumed'] as int;
          final goal = data['goal'] as int;
          final entries = data['entries'] as List<WaterEntryModel>;
          final fraction = (consumed / goal).clamp(0.0, 1.0);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircularPercentIndicator(
                        radius: 100,
                        lineWidth: 14,
                        percent: fraction,
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.water_drop,
                                color: AppTheme.waterColor, size: 28),
                            Text(
                              '${(consumed / 1000).toStringAsFixed(1)}L',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.waterColor,
                              ),
                            ),
                            Text(
                              'Hedef: ${(goal / 1000).toStringAsFixed(1)}L',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                        progressColor: AppTheme.waterColor,
                        backgroundColor:
                            AppTheme.waterColor.withValues(alpha: 0.1),
                        circularStrokeCap: CircularStrokeCap.round,
                        animation: true,
                        animationDuration: 800,
                      )
                          .animate()
                          .scale(delay: 200.ms, duration: 400.ms),
                      const SizedBox(height: 8),
                      Text(
                        fraction >= 1.0
                            ? '🎉 Günlük hedefinize ulaştınız!'
                            : '${((1 - fraction) * goal / 1000).toStringAsFixed(1)}L daha iç',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: fraction >= 1.0
                              ? const Color(0xFF10B981)
                              : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hızlı Ekle',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Row(
                        children: _quickAmounts
                            .map((item) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _QuickAddButton(
                                      label: item['label'] as String,
                                      amount: item['amount'] as int,
                                      icon: item['icon'] as IconData,
                                      onTap: () => ref
                                          .read(waterProvider.notifier)
                                          .addWater(item['amount'] as int,
                                              label: item['label'] as String),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _showCustomAmountDialog(context, ref),
                        icon: const Icon(Icons.add),
                        label: const Text('Özel Miktar Ekle'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (entries.isNotEmpty)
                        Text('Bugün',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.waterColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.water_drop,
                            color: AppTheme.waterColor, size: 18),
                      ),
                      title: Text(
                          entry.label ?? '${entry.amountMl} ml'),
                      subtitle:
                          Text(AppDateUtils.formatTime(entry.timestamp)),
                      trailing: Text(
                        '+${entry.amountMl} ml',
                        style: const TextStyle(
                          color: AppTheme.waterColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onLongPress: () {
                        ref
                            .read(waterProvider.notifier)
                            .removeEntry(entry.id);
                      },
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

  Future<void> _showCustomAmountDialog(
      BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Özel Miktar'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Miktar (ml)',
            hintText: '300',
          ),
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final amount = int.tryParse(controller.text);
              if (amount != null && amount > 0) {
                ref
                    .read(waterProvider.notifier)
                    .addWater(amount, label: 'Özel (${amount}ml)');
              }
              Navigator.pop(ctx);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void _showGoalSettings(BuildContext context, WidgetRef ref,
      AsyncValue<Map<String, dynamic>> waterAsync) {
    final goalMl =
        waterAsync.valueOrNull?['goal'] as int? ?? 2500;
    final controller =
        TextEditingController(text: goalMl.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Günlük Su Hedefi'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Hedef (ml)',
            hintText: '2500',
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final goal = int.tryParse(controller.text);
              if (goal != null && goal > 0) {
                ref.read(waterProvider.notifier).setGoal(goal);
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

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({
    required this.label,
    required this.amount,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final int amount;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.waterColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppTheme.waterColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.waterColor, size: 24),
            const SizedBox(height: 4),
            Text(
              '${amount}ml',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.waterColor,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.waterColor.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
