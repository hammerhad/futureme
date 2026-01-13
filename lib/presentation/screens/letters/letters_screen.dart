import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class LettersScreen extends ConsumerWidget {
  const LettersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lettersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios),
                    ),
                    Text(
                      'Letters',
                      style: AppTypography.titleLarge.copyWith(
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),

              // Letter type buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Get a letter from your Future Self',
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Letter type cards
              SizedBox(
                height: 140,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: LetterType.values.asMap().entries.map((entry) {
                    final index = entry.key;
                    final type = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _LetterTypeCard(
                        type: type,
                        isLoading: state.isLoading,
                        onTap: () {
                          HapticUtils.mediumImpact();
                          ref.read(lettersProvider.notifier).generateLetter(type);
                        },
                      ),
                    ).animate(delay: Duration(milliseconds: index * 100)).fadeIn().slideX(begin: 0.1, end: 0);
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // Past letters section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Past Letters',
                  style: AppTypography.titleMedium.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Letters list
              Expanded(
                child: state.letters.isEmpty
                    ? _buildEmptyState(isDark)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: state.letters.length,
                        itemBuilder: (context, index) {
                          final letter = state.letters[index];
                          return LetterCard(
                            letter: letter,
                            onTap: () {
                              ref.read(lettersProvider.notifier).markAsRead(letter.id);
                              context.push('/letter/${letter.id}');
                            },
                          ).animate(delay: Duration(milliseconds: index * 50)).fadeIn().slideY(begin: 0.1, end: 0);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.document_text,
            size: 48,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            'No letters yet',
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          Text(
            'Generate a letter above to get started',
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterTypeCard extends StatelessWidget {
  final LetterType type;
  final bool isLoading;
  final VoidCallback onTap;

  const _LetterTypeCard({
    required this.type,
    required this.isLoading,
    required this.onTap,
  });

  Color get _color {
    switch (type) {
      case LetterType.weekly:
        return AppColors.accentBlue;
      case LetterType.bigDecision:
        return AppColors.accentPurple;
      case LetterType.hardTruth:
        return Colors.orange;
      case LetterType.proudOfYou:
        return AppColors.success;
    }
  }

  IconData get _icon {
    switch (type) {
      case LetterType.weekly:
        return Iconsax.calendar;
      case LetterType.bigDecision:
        return Iconsax.route_square;
      case LetterType.hardTruth:
        return Iconsax.flash;
      case LetterType.proudOfYou:
        return Iconsax.heart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_icon, color: _color, size: 20),
            ),
            const Spacer(),
            Text(
              type.label,
              style: AppTypography.labelMedium.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Generate',
              style: AppTypography.labelSmall.copyWith(
                color: _color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LetterCard extends StatelessWidget {
  final Letter letter;
  final VoidCallback onTap;

  const LetterCard({
    super.key,
    required this.letter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SubtleCard(
      onTap: onTap,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Icon
          Text(
            letter.letterTypeEmoji,
            style: const TextStyle(fontSize: 28),
          ),

          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        letter.title,
                        style: AppTypography.titleSmall.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!letter.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryStart,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  letter.shortQuote,
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  letter.createdAt.relative,
                  style: AppTypography.labelSmall.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Iconsax.arrow_right_3,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
            size: 20,
          ),
        ],
      ),
    );
  }
}
