import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/medication_providers.dart';
import '../../data/models/medication_model.dart';

class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicationsAsync = ref.watch(medicationsProvider);
    final todayLogsAsync = ref.watch(todayMedicationLogsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('İlaçlarım'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/medications/history'),
            tooltip: 'Geçmiş',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.refresh(medicationsProvider);
          ref.refresh(todayMedicationLogsProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _TodaySection(todayLogsAsync: todayLogsAsync),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tüm İlaçlar',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    TextButton.icon(
                      onPressed: () => context.push('/medications/add'),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Ekle'),
                    ),
                  ],
                ),
              ),
            ),
            medicationsAsync.when(
              data: (medications) {
                if (medications.isEmpty) {
                  return SliverFillRemaining(
                    child: EmptyStateWidget(
                      icon: Icons.medication_outlined,
                      title: 'Henüz ilaç eklenmedi',
                      subtitle:
                          'İlaçlarınızı ekleyin ve zamanında hatırlatıcı alın.',
                      actionLabel: 'İlaç Ekle',
                      onAction: () => context.push('/medications/add'),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList.separated(
                    itemCount: medications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final med = medications[index];
                      return _MedicationCard(medication: med)
                          .animate()
                          .fadeIn(delay: (index * 50).ms)
                          .slideX(begin: 0.05, end: 0);
                    },
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                child: LoadingWidget(message: 'İlaçlar yükleniyor...'),
              ),
              error: (e, _) => SliverFillRemaining(
                child: ErrorWidget2(message: e.toString()),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/medications/add'),
        icon: const Icon(Icons.add),
        label: const Text('İlaç Ekle'),
        backgroundColor: AppTheme.medicationColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _TodaySection extends ConsumerWidget {
  const _TodaySection({required this.todayLogsAsync});
  final AsyncValue<List<MedicationLogModel>> todayLogsAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bugün',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          todayLogsAsync.when(
            data: (logs) {
              if (logs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                      const SizedBox(width: 12),
                      Text(
                        'Bugün için ilaç hatırlatıcısı yok',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: logs
                    .map((log) => _TodayLogCard(log: log))
                    .toList(),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Hata: $e'),
          ),
        ],
      ),
    );
  }
}

class _TodayLogCard extends ConsumerWidget {
  const _TodayLogCard({required this.log});
  final MedicationLogModel log;

  Color _getStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'taken':
        return const Color(0xFF10B981);
      case 'skipped':
        return const Color(0xFFF59E0B);
      case 'missed':
        return const Color(0xFFEF4444);
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'taken':
        return 'Alındı';
      case 'skipped':
        return 'Atlandı';
      case 'missed':
        return 'Kaçırıldı';
      default:
        return 'Bekliyor';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(medicationRepositoryProvider);
    final medication = repo.getMedicationById(log.medicationId);
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(context, log.status);

    if (medication == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.medicationColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.medication, color: AppTheme.medicationColor),
        ),
        title: Text(
          medication.name,
          style: theme.textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${medication.dose} ${medication.unit} • ${AppDateUtils.formatTime(log.scheduledTime)}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: log.status == MedicationStatus.pending.name
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () {
                      ref
                          .read(todayMedicationLogsProvider.notifier)
                          .markAsTaken(log);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF10B981),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Alındı'),
                  ),
                  TextButton(
                    onPressed: () {
                      ref
                          .read(todayMedicationLogsProvider.notifier)
                          .markAsSkipped(log);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFF59E0B),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Atla'),
                  ),
                ],
              )
            : Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(log.status),
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: statusColor, fontWeight: FontWeight.w600),
                ),
              ),
      ),
    );
  }
}

class _MedicationCard extends ConsumerWidget {
  const _MedicationCard({required this.medication});
  final MedicationModel medication;

  String _getFrequencyText(String frequency, List<int>? weekDays) {
    switch (frequency) {
      case 'daily':
        return 'Her gün';
      case 'weekly':
        return 'Haftalık';
      case 'custom':
        return 'Özel';
      default:
        return frequency;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Dismissible(
      key: Key(medication.id),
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
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('İlacı Sil'),
            content: Text('${medication.name} silinsin mi?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('İptal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: const Text('Sil'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref
            .read(medicationsProvider.notifier)
            .deleteMedication(medication.id);
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onTap: () => context.push('/medications/detail/${medication.id}'),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (medication.isActive
                      ? AppTheme.medicationColor
                      : theme.colorScheme.onSurface.withValues(alpha: 0.3))
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.medication,
              color: medication.isActive
                  ? AppTheme.medicationColor
                  : theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
          ),
          title: Text(
            medication.name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: medication.isActive
                  ? null
                  : theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${medication.dose} ${medication.unit} • ${_getFrequencyText(medication.frequency, medication.weekDays)}',
                style: theme.textTheme.bodySmall,
              ),
              if (medication.times.isNotEmpty)
                Text(
                  medication.times.join(', '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (medication.remainingPills != null)
                _RefillIndicator(medication: medication),
            ],
          ),
          trailing: Switch(
            value: medication.isActive,
            onChanged: (_) {
              ref
                  .read(medicationsProvider.notifier)
                  .toggleActive(medication.id);
            },
            activeColor: AppTheme.medicationColor,
          ),
        ),
      ),
    );
  }
}

class _RefillIndicator extends StatelessWidget {
  const _RefillIndicator({required this.medication});
  final MedicationModel medication;

  @override
  Widget build(BuildContext context) {
    final remaining = medication.remainingPills ?? 0;
    final total = medication.totalPills ?? 30;
    final daysLeft = medication.refillReminderDays ?? 7;
    final isLow = remaining <= daysLeft;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            isLow ? Icons.warning_amber_rounded : Icons.inventory_2_outlined,
            size: 12,
            color: isLow ? const Color(0xFFF59E0B) : null,
          ),
          const SizedBox(width: 4),
          Text(
            '$remaining / $total hap kaldı',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isLow ? const Color(0xFFF59E0B) : null,
                  fontWeight: isLow ? FontWeight.w600 : null,
                ),
          ),
        ],
      ),
    );
  }
}
