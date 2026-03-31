import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/health_utils.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _name = '';
  int _age = 0;
  double _weight = 0;
  double _height = 0;
  String _gender = 'male';
  String _goal = 'maintain';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('user_name') ?? '';
      _age = prefs.getInt('user_age') ?? 0;
      _weight = prefs.getDouble('user_weight') ?? 0;
      _height = prefs.getDouble('user_height') ?? 0;
      _gender = prefs.getString('user_gender') ?? 'male';
      _goal = prefs.getString('user_goal') ?? 'maintain';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final bmi = _weight > 0 && _height > 0
        ? HealthUtils.calculateBMI(_weight, _height)
        : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _name.isNotEmpty ? _name : 'Kullanıcı',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (_age > 0)
                  Text(
                    '$_age yaş • ${_gender == 'male' ? 'Erkek' : 'Kadın'}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (_weight > 0)
                      _ProfileStat(
                          value: '${_weight}kg', label: 'Kilo'),
                    if (_height > 0)
                      _ProfileStat(
                          value: '${_height}cm', label: 'Boy'),
                    if (bmi > 0)
                      _ProfileStat(
                          value: bmi.toStringAsFixed(1), label: 'BMI'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // AI Assistant
          _MenuCard(
            title: 'AI Sağlık Asistanı',
            subtitle: 'Claude ile kişisel sağlık önerileri',
            icon: Icons.psychology,
            color: AppTheme.aiColor,
            onTap: () => context.push('/profile/ai-assistant'),
          ),
          const SizedBox(height: 8),
          // Quick Stats
          _SectionTitle('Özellikler'),
          _MenuCard(
            title: 'İlaç Geçmişi',
            subtitle: 'Tüm ilaç kayıtlarınızı görün',
            icon: Icons.history,
            color: AppTheme.medicationColor,
            onTap: () => context.push('/medications/history'),
          ),
          const SizedBox(height: 8),
          _MenuCard(
            title: 'Antrenman Geçmişi',
            subtitle: 'Tüm antrenman kayıtlarınız',
            icon: Icons.fitness_center,
            color: AppTheme.workoutColor,
            onTap: () => context.push('/fitness/history'),
          ),
          const SizedBox(height: 8),
          _MenuCard(
            title: 'Egzersiz Kütüphanesi',
            subtitle: '50+ egzersiz',
            icon: Icons.library_books,
            color: const Color(0xFF8B5CF6),
            onTap: () => context.push('/fitness/exercises'),
          ),
          const SizedBox(height: 16),
          _SectionTitle('Ayarlar'),
          _MenuCard(
            title: 'Tema',
            subtitle: themeMode == ThemeMode.dark
                ? 'Karanlık Mod'
                : themeMode == ThemeMode.light
                    ? 'Aydınlık Mod'
                    : 'Sistem Teması',
            icon: Icons.palette_outlined,
            color: const Color(0xFF6366F1),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(
                    value: ThemeMode.system, child: Text('Sistem')),
                DropdownMenuItem(
                    value: ThemeMode.light, child: Text('Aydınlık')),
                DropdownMenuItem(
                    value: ThemeMode.dark, child: Text('Karanlık')),
              ],
              onChanged: (mode) {
                if (mode != null) {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(mode);
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          _MenuCard(
            title: 'Profili Düzenle',
            subtitle: 'Ad, yaş, kilo, boy güncelle',
            icon: Icons.edit_outlined,
            color: const Color(0xFF10B981),
            onTap: () => _showEditProfileDialog(context),
          ),
          const SizedBox(height: 8),
          _MenuCard(
            title: 'Bildirimleri Yönet',
            subtitle: 'Hatırlatıcı ayarları',
            icon: Icons.notifications_outlined,
            color: const Color(0xFFF59E0B),
            onTap: () => _showNotificationSettings(context),
          ),
          const SizedBox(height: 16),
          _SectionTitle('Hakkında'),
          Container(
            padding: const EdgeInsets.all(16),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.favorite,
                          color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sağlık Takip',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Versiyon 1.0.0',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final nameCtrl = TextEditingController(text: _name);
    final ageCtrl = TextEditingController(text: _age > 0 ? _age.toString() : '');
    final weightCtrl = TextEditingController(text: _weight > 0 ? _weight.toString() : '');
    final heightCtrl = TextEditingController(text: _height > 0 ? _height.toString() : '');

    if (!context.mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profili Düzenle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Ad')),
              const SizedBox(height: 8),
              TextField(controller: ageCtrl,
                  decoration: const InputDecoration(labelText: 'Yaş'),
                  keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: weightCtrl,
                    decoration: const InputDecoration(labelText: 'Kilo (kg)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: heightCtrl,
                    decoration: const InputDecoration(labelText: 'Boy (cm)'),
                    keyboardType: TextInputType.number)),
              ]),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            onPressed: () async {
              await prefs.setString('user_name', nameCtrl.text.trim());
              await prefs.setInt('user_age', int.tryParse(ageCtrl.text) ?? _age);
              await prefs.setDouble('user_weight', double.tryParse(weightCtrl.text) ?? _weight);
              await prefs.setDouble('user_height', double.tryParse(heightCtrl.text) ?? _height);
              await _loadProfile();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bildirim Ayarları',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.medication, color: AppTheme.medicationColor),
              title: const Text('İlaç Hatırlatıcıları'),
              subtitle: const Text('İlaç eklendiğinde otomatik ayarlanır'),
              trailing: const Icon(Icons.check_circle, color: Color(0xFF10B981)),
            ),
            ListTile(
              leading: const Icon(Icons.water_drop, color: AppTheme.waterColor),
              title: const Text('Su İçme Hatırlatıcısı'),
              subtitle: const Text('Her 2 saatte bir'),
              trailing: Switch(value: true, onChanged: (_) {}),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 8),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
