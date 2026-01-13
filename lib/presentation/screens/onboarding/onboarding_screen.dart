import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _goalController = TextEditingController();
  final _fearController = TextEditingController();
  final _habitController = TextEditingController();
  final _pageController = PageController();

  final List<String> _valueOptions = [
    'Money',
    'Freedom',
    'Love',
    'Impact',
    'Peace',
  ];

  @override
  void dispose() {
    _goalController.dispose();
    _fearController.dispose();
    _habitController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    final state = ref.read(onboardingProvider);
    if (state.currentStep < 4) {
      ref.read(onboardingProvider.notifier).nextStep();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
      HapticUtils.lightImpact();
    } else {
      _completeOnboarding();
    }
  }

  void _previousStep() {
    final state = ref.read(onboardingProvider);
    if (state.currentStep > 0) {
      ref.read(onboardingProvider.notifier).previousStep();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
      HapticUtils.lightImpact();
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      ref.read(onboardingProvider.notifier).setPhotoPath(image.path);
      HapticUtils.success();
    }
  }

  Future<void> _completeOnboarding() async {
    final state = ref.read(onboardingProvider);

    // Create user profile
    final profile = UserProfile(
      id: const Uuid().v4(),
      currentGoal: state.currentGoal,
      biggestFear: state.biggestFear,
      topValues: state.selectedValues,
      habitToChange: state.habitToChange,
      toneIndex: state.toneIndex ?? 0,
      photoPath: state.photoPath,
      createdAt: DateTime.now(),
      generatedBio: _generateBio(state),
    );

    await ref.read(profileProvider.notifier).saveProfile(profile);
    await ref.read(settingsProvider.notifier).completeOnboarding();

    HapticUtils.success();

    if (mounted) {
      context.go('/chat');
    }
  }

  String _generateBio(OnboardingState state) {
    final values = state.selectedValues.join(' & ');
    return 'Focused on ${state.currentGoal ?? "growth"}. Values $values. Working on becoming the best version of myself.';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header with progress
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (state.currentStep > 0)
                          IconButton(
                            onPressed: _previousStep,
                            icon: const Icon(Icons.arrow_back_ios, size: 20),
                          )
                        else
                          const SizedBox(width: 48),
                        Expanded(
                          child: Text(
                            '${state.currentStep + 1} of 5',
                            textAlign: TextAlign.center,
                            style: AppTypography.labelMedium.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: state.currentStep == 4
                              ? _completeOnboarding
                              : _nextStep,
                          child: Text(
                            state.currentStep == 4 ? 'Done' : 'Skip',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primaryStart,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GradientProgressIndicator(
                      progress: (state.currentStep + 1) / 5,
                    ),
                  ],
                ),
              ),

              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildGoalStep(state, isDark),
                    _buildFearStep(state, isDark),
                    _buildValuesStep(state, isDark),
                    _buildHabitStep(state, isDark),
                    _buildToneStep(state, isDark),
                  ],
                ),
              ),

              // Continue button
              Padding(
                padding: const EdgeInsets.all(20),
                child: PremiumButton(
                  text: state.currentStep == 4 ? 'Meet Your Future Self' : 'Continue',
                  onPressed: state.canProceed || state.currentStep == 4
                      ? _nextStep
                      : null,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalStep(OnboardingState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'What are you building or working toward right now?',
            style: AppTypography.headlineLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'Your Future Self needs to know where you\'re headed.',
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 32),
          TextField(
            controller: _goalController,
            onChanged: (value) {
              ref.read(onboardingProvider.notifier).setCurrentGoal(value);
            },
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Starting my own business, learning to code, building meaningful relationships...',
              filled: true,
              fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
            ),
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildFearStep(OnboardingState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'What\'s your biggest fear about the next 10 years?',
            style: AppTypography.headlineLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'Be honest. This helps your Future Self give you real advice.',
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 32),
          TextField(
            controller: _fearController,
            onChanged: (value) {
              ref.read(onboardingProvider.notifier).setBiggestFear(value);
            },
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Not achieving my potential, being alone, financial instability...',
              filled: true,
              fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
            ),
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildValuesStep(OnboardingState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Pick the two that matter most to you',
            style: AppTypography.headlineLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'These will guide how your Future Self advises you.',
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 32),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _valueOptions.asMap().entries.map((entry) {
              final index = entry.key;
              final value = entry.value;
              final isSelected = state.selectedValues.contains(value);
              return PremiumChip(
                label: value,
                isSelected: isSelected,
                onTap: () {
                  ref.read(onboardingProvider.notifier).toggleValue(value);
                },
              ).animate(delay: Duration(milliseconds: 100 + index * 50)).fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
            }).toList(),
          ),
          const SizedBox(height: 24),
          if (state.selectedValues.length == 2)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryStart.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryStart.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.primaryStart,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${state.selectedValues.join(" & ")} - great combination!',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.primaryStart,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildHabitStep(OnboardingState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'What habit are you trying to change?',
            style: AppTypography.headlineLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'Your Future Self can help keep you accountable.',
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 32),
          TextField(
            controller: _habitController,
            onChanged: (value) {
              ref.read(onboardingProvider.notifier).setHabitToChange(value);
            },
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Procrastination, overthinking, not exercising...',
              filled: true,
              fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
            ),
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildToneStep(OnboardingState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'How should your Future Self talk to you?',
            style: AppTypography.headlineLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'You can always change this later.',
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 32),
          ...ChatTone.values.asMap().entries.map((entry) {
            final index = entry.key;
            final tone = entry.value;
            final isSelected = state.toneIndex == index;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SubtleCard(
                onTap: () {
                  ref.read(onboardingProvider.notifier).setTone(index);
                },
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryStart
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                          width: 2,
                        ),
                        color: isSelected
                            ? AppColors.primaryStart
                            : Colors.transparent,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tone.label,
                            style: AppTypography.titleMedium.copyWith(
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tone.description,
                            style: AppTypography.bodySmall.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate(delay: Duration(milliseconds: 100 + index * 80)).fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0),
            );
          }),
          const SizedBox(height: 24),
          // Photo upload section
          GestureDetector(
            onTap: _pickPhoto,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCard.withOpacity(0.5)
                    : AppColors.lightCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryStart.withOpacity(0.1),
                    ),
                    child: state.photoPath != null
                        ? ClipOval(
                            child: Image.asset(
                              state.photoPath!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.person,
                                color: AppColors.primaryStart,
                                size: 28,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.add_a_photo_outlined,
                            color: AppColors.primaryStart,
                            size: 28,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.photoPath != null
                              ? 'Photo added!'
                              : 'Add a photo (optional)',
                          style: AppTypography.titleMedium.copyWith(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Used to generate your Future Self avatar',
                          style: AppTypography.bodySmall.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
                ],
              ),
            ),
          ).animate(delay: 400.ms).fadeIn(duration: 300.ms),
        ],
      ),
    );
  }
}
