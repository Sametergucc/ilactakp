import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/health_utils.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../../data/models/body_metric_model.dart';

class BodyMetricsScreen extends StatefulWidget {
  const BodyMetricsScreen({super.key});

  @override
  State<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends State<BodyMetricsScreen> {
  final _uuid = const Uuid();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _bodyFatCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _chestCtrl = TextEditingController();
  final _armCtrl = TextEditingController();

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _bodyFatCtrl.dispose();
    _waistCtrl.dispose();
    _chestCtrl.dispose();
    _armCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveService.instance
        .getBox<BodyMetricModel>(AppConstants.bodyMetricsBox);
    final entries = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final latest = entries.isNotEmpty ? entries.first : null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Vücut Ölçümleri')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (latest != null) ...[
            _CurrentMetricsCard(metric: latest),
            const SizedBox(height: 16),
            if (entries.length >= 2)
              _WeightChart(entries: entries.reversed.take(30).toList()),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(16),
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
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.bodyMetricColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add_chart,
                          color: AppTheme.bodyMetricColor),
                    ),
                    const SizedBox(width: 12),
                    Text('Yeni Kayıt',
                        style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: TextFormField(
                    controller: _weightCtrl,
                    decoration: const InputDecoration(labelText: 'Kilo', suffixText: 'kg'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(
                    controller: _heightCtrl,
                    decoration: const InputDecoration(labelText: 'Boy', suffixText: 'cm'),
                    keyboardType: TextInputType.number,
                  )),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextFormField(
                    controller: _bodyFatCtrl,
                    decoration: const InputDecoration(labelText: 'Vücut Yağı', suffixText: '%'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(
                    controller: _waistCtrl,
                    decoration: const InputDecoration(labelText: 'Bel', suffixText: 'cm'),
                    keyboardType: TextInputType.number,
                  )),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextFormField(
                    controller: _chestCtrl,
                    decoration: const InputDecoration(labelText: 'Göğüs', suffixText: 'cm'),
                    keyboardType: TextInputType.number,
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(
                    controller: _armCtrl,
                    decoration: const InputDecoration(labelText: 'Kol', suffixText: 'cm'),
                    keyboardType: TextInputType.number,
                  )),
                ]),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final metric = BodyMetricModel(
                      id: _uuid.v4(),
                      date: DateTime.now(),
                      weight: double.tryParse(_weightCtrl.text),
                      height: double.tryParse(_heightCtrl.text),
                      bodyFat: double.tryParse(_bodyFatCtrl.text),
                      waist: double.tryParse(_waistCtrl.text),
                      chest: double.tryParse(_chestCtrl.text),
                      arm: double.tryParse(_armCtrl.text),
                    );
                    await box.put(metric.id, metric);
                    _weightCtrl.clear();
                    _heightCtrl.clear();
                    _bodyFatCtrl.clear();
                    _waistCtrl.clear();
                    _chestCtrl.clear();
                    _armCtrl.clear();
                    setState(() {});
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kayıt eklendi'), backgroundColor: Color(0xFF10B981)),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.bodyMetricColor,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Kaydet'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (entries.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Geçmiş Kayıtlar',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                ...entries.take(10).map((e) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppDateUtils.formatDate(e.date),
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                              if (e.weight != null)
                                Text('${e.weight}kg${e.bmi != null ? " • BMI: ${e.bmi!.toStringAsFixed(1)}" : ""}',
                                    style: theme.textTheme.bodySmall),
                            ],
                          )),
                          if (e.bodyFat != null)
                            Text('${e.bodyFat}% yağ',
                                style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.bodyMetricColor)),
                        ],
                      ),
                    )),
              ],
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _CurrentMetricsCard extends StatelessWidget {
  const _CurrentMetricsCard({required this.metric});
  final BodyMetricModel metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bmi = metric.bmi;
    final bmiCategory = bmi != null ? HealthUtils.getBMICategory(bmi) : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.bodyMetricColor, AppTheme.bodyMetricColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Güncel Ölçümler',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (metric.weight != null)
                _MetricChip(label: '${metric.weight}kg', icon: Icons.monitor_weight_outlined),
              if (metric.height != null)
                _MetricChip(label: '${metric.height}cm', icon: Icons.height),
              if (bmi != null)
                _MetricChip(label: 'BMI ${bmi.toStringAsFixed(1)}', icon: Icons.calculate),
            ],
          ),
          if (bmiCategory != null) ...[
            const SizedBox(height: 8),
            Text(bmiCategory, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.entries});
  final List<BodyMetricModel> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spots = entries
        .asMap()
        .entries
        .where((e) => e.value.weight != null)
        .map((e) => FlSpot(e.key.toDouble(), e.value.weight!))
        .toList();

    if (spots.length < 2) return const SizedBox.shrink();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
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
                reservedSize: 40,
                getTitlesWidget: (v, _) =>
                    Text('${v.toInt()}kg', style: theme.textTheme.labelSmall),
              ),
            ),
            bottomTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.bodyMetricColor,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.bodyMetricColor.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
