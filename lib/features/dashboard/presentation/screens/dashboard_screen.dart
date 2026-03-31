import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../medications/presentation/providers/medication_providers.dart';
import '../../../medications/data/models/medication_model.dart';
import '../../../water/presentation/providers/water_providers.dart';
import '../../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../../sleep/presentation/providers/sleep_providers.dart';
import '../../../mood/presentation/providers/mood_providers.dart';
import '../../../ai_assistant/presentation/providers/ai_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _userName = 'Kullanıcı';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'Kullanıcı';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.refresh(todayMedicationLogsProvider);
          ref.refresh(todayWaterProvider);
          ref.refresh(todayNutritionProvider);
          ref.refresh(todaySleepProvider);
          ref.refresh(todayMoodProvider);
          ref.refresh(aiInsightProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              pinned: false,
              snap: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.secondary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getGreeting(),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    _userName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => context.push('/profile/ai-assistant'),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.psychology,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppDateUtils.formatDate(now),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const _AiInsightCard(),
                  const SizedBox(height: 16),
                  const _MedicationSummaryCard(),
                  const SizedBox(height: 16),
                  Row(
                    children: const [
                      Expanded(child: _WaterCard()),
                      SizedBox(width: 12),
                      Expanded(child: _CalorieCard()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: const [
                      Expanded(child: _SleepCard()),
                      SizedBox(width: 12),
                      Expanded(child: _MoodCard()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _QuickActionsCard(),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Günaydın,';
    if (hour < 17) return 'İyi günler,';
    if (hour < 21) return 'İyi akşamlar,';
    return 'İyi geceler,';
  }
}

class _AiInsightCard extends ConsumerWidget {
  const _AiInsightCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightAsync = ref.watch(aiInsightProvider);
    final theme = Theme.of(context);

    return AppCard(
      onTap: () => context.push('/profile/ai-assistant'),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.aiColor, AppTheme.aiColor.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Günlük İpucu',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppTheme.aiColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                insightAsync.when(
                  data: (insight) => Text(
                    insight.isNotEmpty
                        ? insight
                        : 'Verilerinize göre kişisel sağlık önerileri için AI Asistan\'ı açın.',
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  loading: () => const Text('Günlük öneriniz yükleniyor...'),
                  error: (_, __) => const Text(
                      'Sağlıklı bir yaşam için düzenli egzersiz ve beslenmeye dikkat edin.'),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.05, end: 0);
  }
}

class _MedicationSummaryCard extends ConsumerWidget {
  const _MedicationSummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(todayMedicationLogsProvider);
    final repo = ref.watch(medicationRepositoryProvider);
    final theme = Theme.of(context);

    return logsAsync.when(
      data: (logs) {
        final pending = logs
            .where((l) => l.status == MedicationStatus.pending.name)
            .toList();
        final taken = logs
            .where((l) => l.status == MedicationStatus.taken.name)
            .length;

        return AppCard(
          onTap: () => context.go('/medications'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.medicationColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.medication,
                        color: AppTheme.medicationColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'İlaçlar',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '$taken / ${logs.length} alındı',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              if (pending.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Bekleyen İlaçlar',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...pending.take(3).map((log) {
                  final med = repo.getMedicationById(log.medicationId);
                  if (med == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${med.name} • ${AppDateUtils.formatTime(log.scheduledTime)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                            onPressed: () {
                              ref
                                  .read(todayMedicationLogsProvider.notifier)
                                  .markAsTaken(log);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppTheme.medicationColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                            child: const Text('Alındı'),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
      loading: () => const AppCard(child: LinearProgressIndicator()),
      error: (_, __) => const SizedBox.shrink(),
    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.05, end: 0);
  }
}

class _WaterCard extends ConsumerWidget {
  const _WaterCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waterAsync = ref.watch(todayWaterProvider);
    final theme = Theme.of(context);

    return waterAsync.when(
      data: (data) {
        final consumed = data['consumed'] as int? ?? 0;
        final goal = data['goal'] as int? ?? 2500;
        final fraction = (consumed / goal).clamp(0.0, 1.0);

        return AppCard(
          onTap: () => context.push('/nutrition/water'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.waterColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.water_drop,
                        color: AppTheme.waterColor, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Su',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: CircularPercentIndicator(
                  radius: 44,
                  lineWidth: 8,
                  percent: fraction,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(fraction * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.waterColor,
                        ),
                      ),
                    ],
                  ),
                  progressColor: AppTheme.waterColor,
                  backgroundColor:
                      AppTheme.waterColor.withValues(alpha: 0.1),
                  circularStrokeCap: CircularStrokeCap.round,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${(consumed / 1000).toStringAsFixed(1)}L / ${(goal / 1000).toStringAsFixed(1)}L',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const AppCard(
        child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
      ),
      error: (_, __) => const SizedBox.shrink(),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05, end: 0);
  }
}

class _CalorieCard extends ConsumerWidget {
  const _CalorieCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nutritionAsync = ref.watch(todayNutritionProvider);
    final theme = Theme.of(context);

    return nutritionAsync.when(
      data: (data) {
        final consumed = data['calories'] as double? ?? 0.0;
        final goal = data['goal'] as double? ?? 2000.0;
        final fraction = (consumed / goal).clamp(0.0, 1.0);

        return AppCard(
          onTap: () => context.go('/nutrition'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.nutritionColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.restaurant,
                        color: AppTheme.nutritionColor, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Kalori',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: CircularPercentIndicator(
                  radius: 44,
                  lineWidth: 8,
                  percent: fraction,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${consumed.toInt()}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.nutritionColor,
                        ),
                      ),
                    ],
                  ),
                  progressColor: AppTheme.nutritionColor,
                  backgroundColor:
                      AppTheme.nutritionColor.withValues(alpha: 0.1),
                  circularStrokeCap: CircularStrokeCap.round,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${(goal - consumed).clamp(0, goal).toInt()} kcal kaldı',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const AppCard(
        child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
      ),
      error: (_, __) => const SizedBox.shrink(),
    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.05, end: 0);
  }
}

class _SleepCard extends ConsumerWidget {
  const _SleepCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleepAsync = ref.watch(todaySleepProvider);
    final theme = Theme.of(context);

    return sleepAsync.when(
      data: (data) {
        final hours = data['hours'] as double? ?? 0.0;
        final quality = data['quality'] as int? ?? 0;

        return AppCard(
          onTap: () => context.push('/nutrition/sleep'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.sleepColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bedtime,
                        color: AppTheme.sleepColor, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Uyku',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  hours > 0
                      ? AppDateUtils.formatSleepDuration(hours)
                      : '--',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.sleepColor,
                  ),
                ),
              ),
              if (quality > 0)
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                        5,
                        (i) => Icon(
                              i < quality ? Icons.star : Icons.star_border,
                              color: AppTheme.sleepColor,
                              size: 16,
                            )),
                  ),
                )
              else
                Center(
                  child: Text(
                    'Kayıt yok',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
      loading: () => const AppCard(
        child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
      ),
      error: (_, __) => const SizedBox.shrink(),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0);
  }
}

class _MoodCard extends ConsumerWidget {
  const _MoodCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodAsync = ref.watch(todayMoodProvider);
    final theme = Theme.of(context);

    return moodAsync.when(
      data: (data) {
        final rating = data['rating'] as int? ?? 0;
        final emoji = data['emoji'] as String? ?? '😐';

        return AppCard(
          onTap: () => context.push('/nutrition/mood'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.moodColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.emoji_emotions,
                        color: AppTheme.moodColor, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ruh Hali',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  rating > 0 ? emoji : '😐',
                  style: const TextStyle(fontSize: 40),
                ),
              ),
              Center(
                child: Text(
                  rating > 0
                      ? _getMoodLabel(rating)
                      : 'Kayıt yok',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: rating > 0
                        ? AppTheme.moodColor
                        : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const AppCard(
        child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
      ),
      error: (_, __) => const SizedBox.shrink(),
    ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.05, end: 0);
  }

  String _getMoodLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Çok Kötü';
      case 2:
        return 'Kötü';
      case 3:
        return 'Orta';
      case 4:
        return 'İyi';
      case 5:
        return 'Harika';
      default:
        return '';
    }
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hızlı Erişim',
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            _QuickActionItem(
              icon: Icons.fitness_center,
              label: 'Antrenman',
              color: AppTheme.workoutColor,
              onTap: () => context.go('/fitness'),
            ),
            _QuickActionItem(
              icon: Icons.monitor_weight_outlined,
              label: 'Vücut Ölçüm',
              color: AppTheme.bodyMetricColor,
              onTap: () => context.push('/fitness/body-metrics'),
            ),
            _QuickActionItem(
              icon: Icons.favorite,
              label: 'Sağlık',
              color: AppTheme.healthColor,
              onTap: () => context.push('/nutrition/health-metrics'),
            ),
            _QuickActionItem(
              icon: Icons.bedtime,
              label: 'Uyku',
              color: AppTheme.sleepColor,
              onTap: () => context.push('/nutrition/sleep'),
            ),
            _QuickActionItem(
              icon: Icons.emoji_emotions,
              label: 'Ruh Hali',
              color: AppTheme.moodColor,
              onTap: () => context.push('/nutrition/mood'),
            ),
            _QuickActionItem(
              icon: Icons.psychology,
              label: 'AI Asistan',
              color: AppTheme.aiColor,
              onTap: () => context.push('/profile/ai-assistant'),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
