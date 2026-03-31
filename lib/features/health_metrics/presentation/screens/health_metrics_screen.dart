import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/health_utils.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../../data/models/health_metric_model.dart';

class HealthMetricsScreen extends ConsumerStatefulWidget {
  const HealthMetricsScreen({super.key});

  @override
  ConsumerState<HealthMetricsScreen> createState() =>
      _HealthMetricsScreenState();
}

class _HealthMetricsScreenState extends ConsumerState<HealthMetricsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sağlık Metrikleri'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tansiyon'),
            Tab(text: 'Nabız'),
            Tab(text: 'Kan Şekeri'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BloodPressureTab(uuid: _uuid),
          _HeartRateTab(uuid: _uuid),
          _BloodSugarTab(uuid: _uuid),
        ],
      ),
    );
  }
}

class _BloodPressureTab extends StatefulWidget {
  const _BloodPressureTab({required this.uuid});
  final Uuid uuid;

  @override
  State<_BloodPressureTab> createState() => _BloodPressureTabState();
}

class _BloodPressureTabState extends State<_BloodPressureTab> {
  final _systolicCtrl = TextEditingController();
  final _diastolicCtrl = TextEditingController();

  @override
  void dispose() {
    _systolicCtrl.dispose();
    _diastolicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveService.instance.getBox<BloodPressureModel>(
        '${AppConstants.healthMetricsBox}_bp');
    final entries = box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InputCard(
          title: 'Yeni Ölçüm',
          color: AppTheme.healthColor,
          icon: Icons.favorite,
          children: [
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _systolicCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Sistolik', suffixText: 'mmHg'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _diastolicCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Diyastolik', suffixText: 'mmHg'),
                  keyboardType: TextInputType.number,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final s = int.tryParse(_systolicCtrl.text);
                final d = int.tryParse(_diastolicCtrl.text);
                if (s == null || d == null) return;
                final model = BloodPressureModel(
                  id: widget.uuid.v4(),
                  systolic: s,
                  diastolic: d,
                  timestamp: DateTime.now(),
                );
                await box.put(model.id, model);
                _systolicCtrl.clear();
                _diastolicCtrl.clear();
                setState(() {});
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.healthColor,
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Kaydet'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (entries.isNotEmpty)
          ...entries.take(20).map((e) {
            final status =
                HealthUtils.getBloodPressureStatus(e.systolic, e.diastolic);
            final isNormal = status == 'Normal';
            return Container(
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
                  const Icon(Icons.favorite, color: AppTheme.healthColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${e.systolic}/${e.diastolic} mmHg',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          AppDateUtils.formatDateTime(e.timestamp),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (isNormal
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444))
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: isNormal
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _HeartRateTab extends StatefulWidget {
  const _HeartRateTab({required this.uuid});
  final Uuid uuid;

  @override
  State<_HeartRateTab> createState() => _HeartRateTabState();
}

class _HeartRateTabState extends State<_HeartRateTab> {
  final _bpmCtrl = TextEditingController();

  @override
  void dispose() {
    _bpmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveService.instance
        .getBox<HeartRateModel>('${AppConstants.healthMetricsBox}_hr');
    final entries = box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InputCard(
          title: 'Yeni Ölçüm',
          color: const Color(0xFFEF4444),
          icon: Icons.monitor_heart,
          children: [
            TextFormField(
              controller: _bpmCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nabız', suffixText: 'bpm'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final bpm = int.tryParse(_bpmCtrl.text);
                if (bpm == null) return;
                final model = HeartRateModel(
                  id: widget.uuid.v4(),
                  bpm: bpm,
                  timestamp: DateTime.now(),
                );
                await box.put(model.id, model);
                _bpmCtrl.clear();
                setState(() {});
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Kaydet'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...entries.take(20).map((e) {
          final status = HealthUtils.getHeartRateStatus(e.bpm);
          final statusColor = status == 'Normal'
              ? const Color(0xFF10B981)
              : const Color(0xFFEF4444);
          return Container(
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
                const Icon(Icons.monitor_heart, color: Color(0xFFEF4444)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.bpm} bpm',
                          style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700)),
                      Text(AppDateUtils.formatDateTime(e.timestamp),
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _BloodSugarTab extends StatefulWidget {
  const _BloodSugarTab({required this.uuid});
  final Uuid uuid;

  @override
  State<_BloodSugarTab> createState() => _BloodSugarTabState();
}

class _BloodSugarTabState extends State<_BloodSugarTab> {
  final _valueCtrl = TextEditingController();
  bool _isFasting = true;

  @override
  void dispose() {
    _valueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveService.instance
        .getBox<BloodSugarModel>('${AppConstants.healthMetricsBox}_bs');
    final entries = box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InputCard(
          title: 'Yeni Ölçüm',
          color: const Color(0xFFF59E0B),
          icon: Icons.bloodtype,
          children: [
            TextFormField(
              controller: _valueCtrl,
              decoration: const InputDecoration(
                  labelText: 'Kan Şekeri', suffixText: 'mmol/L'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Aç Karına'),
              value: _isFasting,
              onChanged: (v) => setState(() => _isFasting = v),
              contentPadding: EdgeInsets.zero,
            ),
            FilledButton(
              onPressed: () async {
                final val = double.tryParse(_valueCtrl.text);
                if (val == null) return;
                final model = BloodSugarModel(
                  id: widget.uuid.v4(),
                  value: val,
                  timestamp: DateTime.now(),
                  isFasting: _isFasting,
                );
                await box.put(model.id, model);
                _valueCtrl.clear();
                setState(() {});
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Kaydet'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...entries.take(20).map((e) {
          final status = HealthUtils.getBloodSugarStatus(e.value,
              fasting: e.isFasting);
          final statusColor = status == 'Normal'
              ? const Color(0xFF10B981)
              : const Color(0xFFF59E0B);
          return Container(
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
                const Icon(Icons.bloodtype, color: Color(0xFFF59E0B)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.value} mmol/L • ${e.isFasting ? "Aç" : "Tok"}',
                          style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700)),
                      Text(AppDateUtils.formatDateTime(e.timestamp),
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.title,
    required this.color,
    required this.icon,
    required this.children,
  });

  final String title;
  final Color color;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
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
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
