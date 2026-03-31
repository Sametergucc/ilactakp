import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/sleep_providers.dart';

class SleepScreen extends ConsumerStatefulWidget {
  const SleepScreen({super.key});

  @override
  ConsumerState<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends ConsumerState<SleepScreen> {
  DateTime _sleepStart = DateTime.now().subtract(const Duration(hours: 8));
  DateTime _wakeTime = DateTime.now();
  int _quality = 3;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sleepAsync = ref.watch(sleepProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Uyku Takibi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LogCard(
            sleepStart: _sleepStart,
            wakeTime: _wakeTime,
            quality: _quality,
            notesController: _notesController,
            onSleepStartChanged: (dt) => setState(() => _sleepStart = dt),
            onWakeTimeChanged: (dt) => setState(() => _wakeTime = dt),
            onQualityChanged: (q) => setState(() => _quality = q),
            onSave: () {
              ref.read(sleepProvider.notifier).addSleepEntry(
                    sleepStart: _sleepStart,
                    wakeTime: _wakeTime,
                    quality: _quality,
                    notes: _notesController.text.isNotEmpty
                        ? _notesController.text
                        : null,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Uyku kaydedildi'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          sleepAsync.when(
            data: (entries) {
              if (entries.isEmpty) return const SizedBox.shrink();
              final last7 = ref.read(sleepProvider.notifier).getLast7Days();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Son 7 Gün',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  if (last7.length >= 2) _SleepChart(entries: last7),
                  const SizedBox(height: 16),
                  ...entries.take(10).map((e) => _SleepEntry(entry: e,
                      onDelete: () => ref.read(sleepProvider.notifier).deleteEntry(e.id))),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({
    required this.sleepStart,
    required this.wakeTime,
    required this.quality,
    required this.notesController,
    required this.onSleepStartChanged,
    required this.onWakeTimeChanged,
    required this.onQualityChanged,
    required this.onSave,
  });

  final DateTime sleepStart;
  final DateTime wakeTime;
  final int quality;
  final TextEditingController notesController;
  final ValueChanged<DateTime> onSleepStartChanged;
  final ValueChanged<DateTime> onWakeTimeChanged;
  final ValueChanged<int> onQualityChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = wakeTime.difference(sleepStart);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.sleepColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bedtime, color: AppTheme.sleepColor),
              ),
              const SizedBox(width: 12),
              Text(
                'Yeni Kayıt',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${hours}s ${minutes}dk',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.sleepColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _TimeButton(
                  label: 'Uyuma',
                  time: sleepStart,
                  icon: Icons.bedtime_outlined,
                  onTap: () async {
                    final picked = await showDateTimePicker(context, sleepStart);
                    if (picked != null) onSleepStartChanged(picked);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimeButton(
                  label: 'Uyanma',
                  time: wakeTime,
                  icon: Icons.wb_sunny_outlined,
                  onTap: () async {
                    final picked = await showDateTimePicker(context, wakeTime);
                    if (picked != null) onWakeTimeChanged(picked);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Uyku Kalitesi',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final rating = i + 1;
              return GestureDetector(
                onTap: () => onQualityChanged(rating),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Text(
                        ['😴', '😕', '😐', '😊', '😄'][i],
                        style: TextStyle(
                          fontSize: quality == rating ? 32 : 24,
                        ),
                      ),
                      if (quality == rating)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppTheme.sleepColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: onSave,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.sleepColor,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  Future<DateTime?> showDateTimePicker(
      BuildContext context, DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null) return null;
    if (!context.mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.label,
    required this.time,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final DateTime time;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.sleepColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: AppTheme.sleepColor.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.sleepColor, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppTheme.sleepColor),
            ),
            Text(
              AppDateUtils.formatDateTime(time),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.sleepColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepChart extends StatelessWidget {
  const _SleepChart({required this.entries});
  final List<dynamic> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spots = entries.asMap().entries.map((e) {
      final entry = e.value;
      return FlSpot(e.key.toDouble(), entry.durationHours as double);
    }).toList();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 12,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 2,
            getDrawingHorizontalLine: (_) => FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 2,
                getTitlesWidget: (v, _) => Text(
                  '${v.toInt()}s',
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  if (v.toInt() < entries.length) {
                    final entry = entries[v.toInt()];
                    return Text(
                      AppDateUtils.formatShortDate(entry.wakeTime as DateTime),
                      style: theme.textTheme.labelSmall,
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.sleepColor,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.sleepColor.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepEntry extends StatelessWidget {
  const _SleepEntry({required this.entry, required this.onDelete});
  final dynamic entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = entry.durationHours as double;
    final quality = entry.qualityRating as int;

    return Dismissible(
      key: Key(entry.id as String),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: theme.colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.bedtime, color: AppTheme.sleepColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppDateUtils.getRelativeDate(entry.wakeTime as DateTime),
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${AppDateUtils.formatTime(entry.sleepStart as DateTime)} → ${AppDateUtils.formatTime(entry.wakeTime as DateTime)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppDateUtils.formatSleepDuration(hours),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.sleepColor,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                      5,
                      (i) => Icon(
                            i < quality ? Icons.star : Icons.star_border,
                            color: AppTheme.sleepColor,
                            size: 12,
                          )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
