import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/medication_providers.dart';

class AddMedicationScreen extends ConsumerStatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  ConsumerState<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState extends ConsumerState<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();
  final _totalPillsController = TextEditingController();
  final _refillDaysController = TextEditingController(text: '7');

  String _selectedUnit = 'mg';
  String _selectedFrequency = 'daily';
  List<TimeOfDay> _selectedTimes = [const TimeOfDay(hour: 8, minute: 0)];
  List<bool> _selectedWeekDays = List.filled(7, true);
  bool _isLoading = false;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  static const List<String> _units = ['mg', 'ml', 'tablet', 'kapsül', 'damla', 'ünite', 'mcg', 'g'];
  static const List<String> _frequencies = ['daily', 'weekly', 'custom'];
  static const List<String> _weekDayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    _totalPillsController.dispose();
    _refillDaysController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir saat ekleyin')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final now = DateTime.now();
      final times = _selectedTimes
          .map((t) =>
              '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
          .toList();

      List<int>? weekDays;
      if (_selectedFrequency == 'weekly' || _selectedFrequency == 'custom') {
        weekDays = [];
        for (int i = 0; i < 7; i++) {
          if (_selectedWeekDays[i]) weekDays.add(i + 1);
        }
      }

      await ref.read(medicationsProvider.notifier).addMedication(
            name: _nameController.text.trim(),
            dose: _doseController.text.trim(),
            unit: _selectedUnit,
            frequency: _selectedFrequency,
            times: times,
            startDate: _startDate,
            endDate: _endDate,
            totalPills: _totalPillsController.text.isNotEmpty
                ? int.tryParse(_totalPillsController.text)
                : null,
            refillReminderDays:
                int.tryParse(_refillDaysController.text) ?? 7,
            notes: _notesController.text.isNotEmpty
                ? _notesController.text.trim()
                : null,
            weekDays: weekDays,
          );

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('İlaç başarıyla eklendi'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTimes.add(picked));
    }
  }

  void _removeTime(int index) {
    if (_selectedTimes.length > 1) {
      setState(() => _selectedTimes.removeAt(index));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('İlaç Ekle'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _submit,
              child: const Text('Kaydet'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionCard(
              title: 'İlaç Bilgileri',
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'İlaç Adı *',
                    prefixIcon: Icon(Icons.medication),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'İlaç adı gerekli' : null,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _doseController,
                        decoration: const InputDecoration(
                          labelText: 'Doz *',
                          prefixIcon: Icon(Icons.scale),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Doz gerekli' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 120,
                      child: DropdownButtonFormField<String>(
                        value: _selectedUnit,
                        decoration: const InputDecoration(labelText: 'Birim'),
                        items: _units
                            .map((u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(u),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedUnit = v ?? 'mg'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Sıklık',
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'daily', label: Text('Her Gün')),
                    ButtonSegment(value: 'weekly', label: Text('Haftalık')),
                    ButtonSegment(value: 'custom', label: Text('Özel')),
                  ],
                  selected: {_selectedFrequency},
                  onSelectionChanged: (s) =>
                      setState(() => _selectedFrequency = s.first),
                ),
                if (_selectedFrequency != 'daily') ...[
                  const SizedBox(height: 12),
                  const Text('Günler:'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      7,
                      (i) => GestureDetector(
                        onTap: () => setState(
                            () => _selectedWeekDays[i] = !_selectedWeekDays[i]),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _selectedWeekDays[i]
                                ? AppTheme.medicationColor
                                : theme.colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _weekDayNames[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _selectedWeekDays[i]
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Hatırlatma Saatleri',
              trailing: IconButton(
                icon: const Icon(Icons.add),
                onPressed: _addTime,
                tooltip: 'Saat Ekle',
              ),
              children: [
                ..._selectedTimes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final time = entry.value;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.medicationColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.schedule,
                          color: AppTheme.medicationColor, size: 20),
                    ),
                    title: Text(
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                      style: theme.textTheme.titleSmall,
                    ),
                    trailing: _selectedTimes.length > 1
                        ? IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            color: theme.colorScheme.error,
                            onPressed: () => _removeTime(index),
                          )
                        : null,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: time,
                      );
                      if (picked != null) {
                        setState(() => _selectedTimes[index] = picked);
                      }
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Hap Takibi (Opsiyonel)',
              children: [
                TextFormField(
                  controller: _totalPillsController,
                  decoration: const InputDecoration(
                    labelText: 'Toplam Hap Sayısı',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                    hintText: 'Örn: 30',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _refillDaysController,
                  decoration: const InputDecoration(
                    labelText: 'Kaç Gün Kala Hatırlat',
                    prefixIcon: Icon(Icons.notifications_outlined),
                    hintText: '7',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Tarih Aralığı',
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Başlangıç Tarihi'),
                  trailing: Text(
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _startDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => _startDate = picked);
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: const Text('Bitiş Tarihi (Opsiyonel)'),
                  trailing: _endDate != null
                      ? Text(
                          '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        )
                      : const Text('Süresiz'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _endDate ?? DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    setState(() => _endDate = picked);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Notlar',
              children: [
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Not (opsiyonel)',
                    prefixIcon: Icon(Icons.notes),
                    hintText: 'Yemekle mi alınmalı? Yan etkiler?',
                  ),
                  maxLines: 3,
                  maxLength: 500,
                ),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.medicationColor,
              minimumSize: const Size.fromHeight(52),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('İlaç Ekle'),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
