import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 3;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String _selectedGender = 'male';
  String _selectedGoal = 'maintain';
  bool _isLoading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen adınızı girin')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    await prefs.setString('user_name', _nameController.text.trim());
    await prefs.setInt(
        'user_age', int.tryParse(_ageController.text) ?? 25);
    await prefs.setDouble(
        'user_weight', double.tryParse(_weightController.text) ?? 70.0);
    await prefs.setDouble(
        'user_height', double.tryParse(_heightController.text) ?? 170.0);
    await prefs.setString('user_gender', _selectedGender);
    await prefs.setString('user_goal', _selectedGoal);

    setState(() => _isLoading = false);

    if (mounted) {
      context.go('/');
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      ),
                      child: const Text('Geri'),
                    )
                  else
                    const SizedBox(width: 60),
                  Row(
                    children: List.generate(
                      _totalPages,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: _currentPage == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _complete,
                    child: const Text('Atla'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _WelcomePage(size: size),
                  _PersonalInfoPage(
                    nameController: _nameController,
                    ageController: _ageController,
                    selectedGender: _selectedGender,
                    onGenderChanged: (v) =>
                        setState(() => _selectedGender = v ?? 'male'),
                  ),
                  _BodyAndGoalPage(
                    weightController: _weightController,
                    heightController: _heightController,
                    selectedGoal: _selectedGoal,
                    onGoalChanged: (v) =>
                        setState(() => _selectedGoal = v ?? 'maintain'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton(
                onPressed: _isLoading ? null : _nextPage,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: theme.colorScheme.primary,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        _currentPage == _totalPages - 1
                            ? 'Başla!'
                            : 'İleri',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.size});
  final Size size;

  static const List<_FeatureItem> _features = [
    _FeatureItem(icon: Icons.medication, color: AppTheme.medicationColor, label: 'İlaç Takibi'),
    _FeatureItem(icon: Icons.fitness_center, color: AppTheme.workoutColor, label: 'Antrenman'),
    _FeatureItem(icon: Icons.restaurant, color: AppTheme.nutritionColor, label: 'Beslenme'),
    _FeatureItem(icon: Icons.water_drop, color: AppTheme.waterColor, label: 'Su Takibi'),
    _FeatureItem(icon: Icons.bedtime, color: AppTheme.sleepColor, label: 'Uyku'),
    _FeatureItem(icon: Icons.psychology, color: AppTheme.aiColor, label: 'AI Asistan'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.favorite_rounded,
              size: 64,
              color: Colors.white,
            ),
          ).animate().scale(delay: 200.ms).then().shimmer(delay: 400.ms),
          const SizedBox(height: 32),
          Text(
            'Sağlık Takip',
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'Sağlığınızı her yönüyle takip edin.\nAkıllı hatırlatıcılar ve AI desteğiyle.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              height: 1.6,
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 40),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _features
                .asMap()
                .entries
                .map((e) => _FeatureChip(item: e.value, delay: e.key * 80))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem {
  const _FeatureItem(
      {required this.icon, required this.color, required this.label});
  final IconData icon;
  final Color color;
  final String label;
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.item, required this.delay});
  final _FeatureItem item;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: item.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: item.color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(item.icon, size: 16, color: item.color),
          const SizedBox(width: 6),
          Text(
            item.label,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, color: item.color),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: (500 + delay).ms)
        .slideX(begin: 0.1, end: 0);
  }
}

class _PersonalInfoPage extends StatelessWidget {
  const _PersonalInfoPage({
    required this.nameController,
    required this.ageController,
    required this.selectedGender,
    required this.onGenderChanged,
  });

  final TextEditingController nameController;
  final TextEditingController ageController;
  final String selectedGender;
  final ValueChanged<String?> onGenderChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sizi Tanıyalım',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 8),
          Text(
            'Kişiselleştirilmiş deneyim için temel bilgilerinizi girin.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 32),
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Adınız *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.words,
          ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.05, end: 0),
          const SizedBox(height: 16),
          TextFormField(
            controller: ageController,
            decoration: const InputDecoration(
              labelText: 'Yaşınız',
              prefixIcon: Icon(Icons.cake_outlined),
            ),
            keyboardType: TextInputType.number,
          ).animate().fadeIn(delay: 450.ms).slideX(begin: 0.05, end: 0),
          const SizedBox(height: 24),
          Text(
            'Cinsiyet',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'male',
                label: Text('Erkek'),
                icon: Icon(Icons.male),
              ),
              ButtonSegment(
                value: 'female',
                label: Text('Kadın'),
                icon: Icon(Icons.female),
              ),
            ],
            selected: {selectedGender},
            onSelectionChanged: (s) => onGenderChanged(s.first),
          ).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }
}

class _BodyAndGoalPage extends StatelessWidget {
  const _BodyAndGoalPage({
    required this.weightController,
    required this.heightController,
    required this.selectedGoal,
    required this.onGoalChanged,
  });

  final TextEditingController weightController;
  final TextEditingController heightController;
  final String selectedGoal;
  final ValueChanged<String?> onGoalChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vücut & Hedefler',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 8),
          Text(
            'Verileriniz hesaplamalar ve kişiselleştirme için kullanılır.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: weightController,
                  decoration: const InputDecoration(
                    labelText: 'Kilo (kg)',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: heightController,
                  decoration: const InputDecoration(
                    labelText: 'Boy (cm)',
                    prefixIcon: Icon(Icons.height),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.05, end: 0),
          const SizedBox(height: 32),
          Text(
            'Sağlık Hedefiniz',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...([
            ('lose_weight', 'Kilo Vermek', Icons.trending_down, AppTheme.workoutColor),
            ('maintain', 'Kilo Korumak', Icons.balance, const Color(0xFF10B981)),
            ('gain_weight', 'Kilo Almak', Icons.trending_up, AppTheme.nutritionColor),
            ('build_muscle', 'Kas Yapmak', Icons.fitness_center, AppTheme.medicationColor),
            ('improve_health', 'Genel Sağlık', Icons.favorite, const Color(0xFFF43F5E)),
          ].map((item) {
            final isSelected = selectedGoal == item.$1;
            return GestureDetector(
              onTap: () => onGoalChanged(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? item.$4.withValues(alpha: 0.1)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? item.$4
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(item.$3,
                        color: isSelected ? item.$4 : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        size: 20),
                    const SizedBox(width: 12),
                    Text(
                      item.$2,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected ? item.$4 : null,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      Icon(Icons.check_circle, color: item.$4, size: 20),
                  ],
                ),
              ),
            );
          })),
        ],
      ),
    );
  }
}
