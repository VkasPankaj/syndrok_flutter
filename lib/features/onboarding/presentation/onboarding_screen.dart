import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/onboarding/presentation/onboarding_controller.dart';
import 'package:syndrok/features/onboarding/presentation/onboarding_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSteps = 6; // 🔧 FIXED: Changed from 5 to 6
  static const Duration _animDuration = Duration(milliseconds: 520);

  int _currentStep = 0;

  // Form data
  int _age = 24;
  String _gender = 'male';
  double _heightCm = 175;
  double _weightKg = 65;
  String _primaryGoal = '';
  bool _isAgreed = false; // For terms acceptance

  // Toggles
  bool _isCm = true;
  bool _isKg = true;

  // Animation direction
  bool _isForwardAnimation = true;

  // Prevent tapping during animation
  bool _isAnimating = false;

  void _lockAnimation() {
    setState(() => _isAnimating = true);

    Future.delayed(_animDuration, () {
      if (!mounted) return;
      setState(() => _isAnimating = false);
    });
  }
void _nextStep() {
  if (_isAnimating) return;

  // ✅ Validation for Goal step (step index 4)
  if (_currentStep == 4 && _primaryGoal.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please select one goal"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  if (_currentStep == 5 && !_isAgreed) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please accept terms to continue"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  if (_currentStep < _totalSteps - 1) {
    setState(() {
      _isForwardAnimation = true;
      _currentStep++;
    });
    _lockAnimation();
  } else {
    _completeOnboarding();
  }
}

  void _previousStep() {
    if (_isAnimating) return;

    if (_currentStep > 0) {
      setState(() {
        _isForwardAnimation = false;
        _currentStep--;
      });
      _lockAnimation();
    }
  }

  Future<void> _completeOnboarding() async {
    // 🔧 FIXED: Added terms check
    if (!_isAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the terms to continue'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_primaryGoal.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select one goal")));
      return;
    }

    try {
      await ref
          .read(onboardingControllerProvider.notifier)
          .submit(
            age: _age,
            gender: _gender,
            heightCm: _heightCm.toInt(),
            weightKg: _weightKg.toInt(),
            primaryGoal: _primaryGoal,
          );
      await ref.read(needsOnboardingProvider.future);

      if (mounted) context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  String _formatHeight() {
    if (_isCm) {
      return "${_heightCm.toInt()}";
    }

    final totalInches = _heightCm / 2.54;
    final feet = totalInches ~/ 12;
    final inches = (totalInches % 12).round();

    return "$feet'$inches";
  }

  String _formatWeight() {
    if (_isKg) {
      return "${_weightKg.toInt()}";
    }

    final lbs = _weightKg * 2.20462;
    return lbs.toStringAsFixed(0);
  }

  String _heightUnitLabel() => _isCm ? "CENTIMETERS" : "FEET";
  String _weightUnitLabel() => _isKg ? "KG" : "LBS";

  @override
  Widget build(BuildContext context) {
    final t = context.theme;
    final isSubmitting = ref.watch(onboardingControllerProvider).isLoading;

    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentStep > 0) _previousStep();
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            color: t.bgPrimary,
            gradient: t.primaryGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Progress indicators
                Padding(
  padding: const EdgeInsets.all(24.0),
  child: LayoutBuilder(
    builder: (context, constraints) {
      final spacing = 8.0;
      final totalSpacing = spacing * (_totalSteps - 1);
      final availableWidth = constraints.maxWidth - totalSpacing;
      final barWidth = availableWidth / _totalSteps;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_totalSteps, (index) {
          final isActive = index <= _currentStep;

          return Container(
            margin: EdgeInsets.only(right: index == _totalSteps - 1 ? 0 : spacing),
            height: 4,
            width: barWidth,
            decoration: BoxDecoration(
              color: isActive
                  ? t.textDark
                  : t.textDark.withOpacity(0.25),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      );
    },
  ),
),


                Expanded(
                  child: IgnorePointer(
                    ignoring: isSubmitting,
                    child: _buildCurrentStep(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildAgeStep();
      case 1:
        return _buildGenderStep();
      case 2:
        return _buildHeightStep();
      case 3:
        return _buildWeightStep();
      case 4:
        return _buildGoalStep();
      case 5:
        return _buildTermsStep();
      default:
        return const SizedBox();
    }
  }

  // ============================================================
  // Step Container (Card fixed, only content animates)
  // ============================================================

  Widget _buildStepContainer({
    required String title,
    required String subtitle,
    required Widget content,
    required VoidCallback onNext,
    String? stepIndicator,
  }) {
    final t = context.theme;
    final isSubmitting = ref.watch(onboardingControllerProvider).isLoading;

    return Column(
      children: [
        const SizedBox(height: 20),

        // Title section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.text.display.copyWith(color: t.textDark)),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: t.text.body.copyWith(
                  color: t.textDark.withOpacity(0.95),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        // Content card
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(t.radiusLg),
              boxShadow: [t.shadowMedium],
              border: Border.all(color: t.divider.withOpacity(0.7)),
            ),
            child: Column(
              children: [
                Expanded(
                  child: IgnorePointer(
                    ignoring: _isAnimating || isSubmitting,
                    child: AnimatedSwitcher(
                      duration: _animDuration,
                      reverseDuration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutQuart,
                      switchOutCurve: Curves.easeInQuart,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: _isForwardAnimation
                              ? const Offset(0.20, 0)
                              : const Offset(-0.20, 0),
                          end: Offset.zero,
                        ).animate(animation);

                        final fade = Tween<double>(
                          begin: 0.0,
                          end: 1.0,
                        ).animate(animation);

                        return SlideTransition(
                          position: slide,
                          child: FadeTransition(opacity: fade, child: child),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(_currentStep),
                        child: content,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: (_isAnimating || isSubmitting) ? null : onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: t.primary.withOpacity(0.55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(t.radiusMd),
                      ),
                      elevation: 0,
                    ),
                    child: isSubmitting && _currentStep == _totalSteps - 1
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentStep == _totalSteps - 1
                                    ? 'Accept & Complete' // 🔧 FIXED: Changed button text
                                    : 'Next',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _currentStep == _totalSteps - 1
                                    ? Icons.check_circle // 🔧 FIXED: Changed icon
                                    : Icons.arrow_forward,
                              ),
                            ],
                          ),
                  ),
                ),

                if (stepIndicator != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    stepIndicator,
                    style: t.text.caption.copyWith(color: t.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STEP 1: AGE
  // ============================================================

  Widget _buildAgeStep() {
    final t = context.theme;

    return _buildStepContainer(
      title: "Let's get to know you",
      subtitle: 'Help us personalize your journey to wellness.',
      stepIndicator: 'STEP 1 OF 6', // 🔧 FIXED: Changed to 6
      onNext: _nextStep,
      content: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              'HOW OLD ARE YOU?',
              style: t.text.captionStrong.copyWith(
                color: t.textPrimary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              '$_age',
              style: TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'years',
              style: t.text.titleLarge.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: 300,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 12,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 24,
                  ),
                  activeTrackColor: t.primary,
                  inactiveTrackColor: t.divider,
                  thumbColor: t.primary,
                ),
                child: Slider(
                  value: _age.toDouble(),
                  min: 18,
                  max: 100,
                  divisions: 82,
                  onChanged: (value) {
                    setState(() {
                      _age = value.toInt();
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Scroll to select your age. Your age helps us tailor your support sessions to your life stage.',
              textAlign: TextAlign.center,
              style: t.text.bodySmall.copyWith(
                height: 1.4,
                color: t.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STEP 2: GENDER
  // ============================================================

  Widget _buildGenderStep() {
    final t = context.theme;

    return _buildStepContainer(
      title: "Let's get to know you",
      subtitle:
          'Select the gender that best describes you so we can personalize your experience.',
      stepIndicator: 'STEP 2 OF 6', // 🔧 FIXED: Changed to 6
      onNext: _nextStep,
      content: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gender',
              style: t.text.titleMedium.copyWith(color: t.textPrimary),
            ),
            const SizedBox(height: 24),
            _buildGenderOption('male', Icons.male, 'Male'),
            const SizedBox(height: 16),
            _buildGenderOption('female', Icons.female, 'Female'),
            const SizedBox(height: 16),
            _buildGenderOption('non-binary', Icons.transgender, 'Non-binary'),
            const SizedBox(height: 16),
            _buildGenderOption('other', Icons.person, 'Other'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(String value, IconData icon, String label) {
    final t = context.theme;
    final isSelected = _gender == value;

    return InkWell(
      borderRadius: BorderRadius.circular(t.radiusMd),
      onTap: () {
        setState(() {
          _gender = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? t.primary.withOpacity(0.12)
              : t.surface.withOpacity(0.7),
          border: Border.all(
            color: isSelected ? t.primary : t.divider,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(t.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? t.primary.withOpacity(0.18)
                    : t.disabledBg.withOpacity(0.7),
                borderRadius: BorderRadius.circular(t.radiusSm),
              ),
              child: Icon(
                icon,
                color: isSelected ? t.primary : t.textMuted,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: t.text.bodyLarge.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? t.primary : t.textSecondary,
              ),
            ),
            const Spacer(),
            if (isSelected) Icon(Icons.check_circle, color: t.primary),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STEP 3: HEIGHT
  // ============================================================

  Widget _buildHeightStep() {
    final t = context.theme;

    return _buildStepContainer(
      title: "Let's get to know you",
      subtitle: 'Used for BMI & wellness metrics.',
      stepIndicator: 'STEP 3 OF 6', // 🔧 FIXED: Changed to 6
      onNext: _nextStep,
      content: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Height',
                  style: t.text.titleMedium.copyWith(color: t.textPrimary),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _isCm = true),
                      child: Text(
                        'cm',
                        style: t.text.bodySmall.copyWith(
                          fontWeight: _isCm
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _isCm ? t.primary : t.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _isCm = false),
                      child: Text(
                        'ft',
                        style: t.text.bodySmall.copyWith(
                          fontWeight: !_isCm
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: !_isCm ? t.primary : t.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              _formatHeight(),
              style: t.text.headline.copyWith(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _heightUnitLabel(),
              style: t.text.captionStrong.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: 300,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 12,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 24,
                  ),
                  activeTrackColor: t.primary,
                  inactiveTrackColor: t.divider,
                  thumbColor: t.primary,
                ),
                child: Slider(
                  value: _heightCm,
                  min: 140,
                  max: 220,
                  divisions: 80,
                  onChanged: (value) {
                    setState(() {
                      _heightCm = value;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STEP 4: WEIGHT
  // ============================================================

  Widget _buildWeightStep() {
    final t = context.theme;

    return _buildStepContainer(
      title: "Let's get to know you",
      subtitle: 'Every detail helps us tailor your support.',
      stepIndicator: 'STEP 4 OF 6', // 🔧 FIXED: Changed to 6
      onNext: _nextStep,
      content: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weight',
                  style: t.text.titleMedium.copyWith(color: t.textPrimary),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _isKg = true),
                      child: Text(
                        'KG',
                        style: t.text.bodySmall.copyWith(
                          fontWeight: _isKg
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _isKg ? t.primary : t.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _isKg = false),
                      child: Text(
                        'LBS',
                        style: t.text.bodySmall.copyWith(
                          fontWeight: !_isKg
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: !_isKg ? t.primary : t.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              _formatWeight(),
              style: t.text.headline.copyWith(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _weightUnitLabel(),
              style: t.text.captionStrong.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 300,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 12,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 24,
                  ),
                  activeTrackColor: t.primary,
                  inactiveTrackColor: t.divider,
                  thumbColor: t.primary,
                ),
                child: Slider(
                  value: _weightKg,
                  min: 40,
                  max: 150,
                  divisions: 110,
                  onChanged: (value) {
                    setState(() {
                      _weightKg = value;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STEP 5: GOALS
  // ============================================================

  Widget _buildGoalStep() {
    final t = context.theme;

    final goals = [
      {
        'id': 'reduce_anxiety',
        'icon': Icons.wb_sunny_outlined,
        'color': const Color(0xFFFFB74D),
        'title': 'Reduce Anxiety',
        'subtitle': 'Find calm in stressful moments',
      },
      {
        'id': 'improve_sleep',
        'icon': Icons.nightlight_outlined,
        'color': const Color(0xFF9575CD),
        'title': 'Improve Sleep',
        'subtitle': 'Fall asleep faster and deeper',
      },
      {
        'id': 'manage_stress',
        'icon': Icons.spa_outlined,
        'color': const Color(0xFF64B5F6),
        'title': 'Manage Stress',
        'subtitle': 'Balance your daily pressure',
      },
      {
        'id': 'feel_positive',
        'icon': Icons.favorite_outline,
        'color': const Color(0xFFE91E63),
        'title': 'Feel More Positive',
        'subtitle': 'Build a better mindset',
      },
      {
        'id': 'overcome_loneliness',
        'icon': Icons.people_outline,
        'color': const Color(0xFFFFD54F),
        'title': 'Overcome Loneliness',
        'subtitle': 'Connect and feel supported',
      },
    ];

    return _buildStepContainer(
      title: 'What brings you here?',
      subtitle: 'Choose your primary goal to help us tailor your experience.',
      stepIndicator: 'STEP 5 OF 6', // 🔧 FIXED: Changed to 6
      onNext: _nextStep, // 🔧 FIXED: Just go to next step, not complete
      content: ListView.builder(
        physics: const BouncingScrollPhysics(),
        itemCount: goals.length,
        itemBuilder: (context, index) {
          final goal = goals[index];
          final isSelected = _primaryGoal == goal['id'];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(t.radiusMd),
              onTap: () {
                setState(() {
                  _primaryGoal = goal['id'] as String;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? t.primary.withOpacity(0.12)
                      : t.surface.withOpacity(0.7),
                  border: Border.all(
                    color: isSelected ? t.primary : t.divider,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(t.radiusMd),
                  boxShadow: [t.shadowLow],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (goal['color'] as Color).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(t.radiusSm),
                      ),
                      child: Icon(
                        goal['icon'] as IconData,
                        color: goal['color'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal['title'] as String,
                            style: t.text.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? t.primary : t.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            goal['subtitle'] as String,
                            style: t.text.bodySmall.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle, color: t.primary)
                    else
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: t.textMuted,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // STEP 6: TERMS & PRIVACY
  // ============================================================

  Widget _buildTermsStep() {
    final t = context.theme;

    return _buildStepContainer(
      title: 'Terms & Privacy',
      subtitle: 'Our commitment to your emotional safety and data privacy.',
      stepIndicator: null,
      onNext: _completeOnboarding, // 🔧 FIXED: This is the final step
      content: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTermsSection(
              number: '1',
              title: 'PRIVACY COMMITMENT',
              content:
                  'Your emotional well-being is our priority. We handle your personal thoughts and mental health data with the highest level of encryption and care. We never sell your personal information to third parties.',
            ),
            const SizedBox(height: 20),
            _buildTermsSection(
              number: '2',
              title: 'COMMUNITY GUIDELINES',
              content:
                  'This platform is a safe space for students. By using our services, you agree to treat others with kindness and compassion. Harassment, hate speech, or bullying of any kind will result in immediate suspension.',
            ),
            const SizedBox(height: 20),
            _buildTermsSection(
              number: '3',
              title: 'PROFESSIONAL DISCLAIMER',
              content:
                  'Our app provides emotional support and wellness tools. It is not a substitute for professional clinical therapy or emergency medical intervention. If you are in immediate danger, please contact local emergency services immediately.',
            ),
            const SizedBox(height: 20),
            _buildTermsSection(
              number: '4',
              title: 'AI CONTENT DISCLAIMER',
              content:
                  'Syndrok uses AI to generate responses. AI responses may be inaccurate or incomplete. Always verify important information with qualified professionals. We do not guarantee the correctness of AI-generated content.',
            ),
            const SizedBox(height: 20),
            _buildTermsSection(
              number: '5',
              title: 'DATA USAGE',
              content:
                  'We collect mood history, journal entries, and wellness data to personalize your experience. All data is encrypted and stored securely. You can request deletion of your data at any time.',
            ),
            const SizedBox(height: 20),
            _buildTermsSection(
              number: '6',
              title: 'AGE REQUIREMENT',
              content:
                  'You must be at least 18 years old to use Syndrok. By using this app, you confirm that you meet this eligibility requirement.',
            ),
            const SizedBox(height: 24),

            // Checkbox
            InkWell(
              onTap: () {
                setState(() {
                  _isAgreed = !_isAgreed;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isAgreed
                      ? t.primary.withOpacity(0.08)
                      : t.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isAgreed ? t.primary : t.divider,
                    width: _isAgreed ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _isAgreed ? t.primary : Colors.white,
                        border: Border.all(
                          color: _isAgreed ? t.primary : t.divider,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: _isAgreed
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: t.text.bodySmall.copyWith(
                            color: t.textPrimary,
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(
                              text: 'I have read and agree to the ',
                            ),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: t.primary,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () async {
                                  try {
                                    final uri = Uri.parse(
                                      'https://syndrok.com/terms',
                                    );

                                    if (!await launchUrl(
                                      uri,
                                      mode: LaunchMode.externalApplication,
                                    )) {
                                      debugPrint("Could not launch $uri");
                                    }
                                  } catch (e) {
                                    debugPrint("Launch error: $e");
                                  }
                                },
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: t.primary,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () async {
                                  final uri = Uri.parse(
                                    'https://syndrok.com/privacy',
                                  );
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(
                                      uri,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsSection({
    required String number,
    required String title,
    required String content,
  }) {
    final t = context.theme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$number. ',
              style: t.text.captionStrong.copyWith(
                color: t.textSecondary,
              ),
            ),
            Text(
              title,
              style: t.text.captionStrong.copyWith(
                color: t.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: t.text.bodySmall.copyWith(
            color: t.textPrimary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}