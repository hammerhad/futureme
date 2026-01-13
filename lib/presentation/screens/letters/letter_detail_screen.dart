import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/extensions.dart';
import '../../providers/providers.dart';

class LetterDetailScreen extends ConsumerWidget {
  final String letterId;

  const LetterDetailScreen({super.key, required this.letterId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lettersProvider);
    final letter = state.letters.firstWhere(
      (l) => l.id == letterId,
      orElse: () => state.letters.first,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Column(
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
                    const Spacer(),
                    PremiumIconButton(
                      icon: Iconsax.share,
                      onPressed: () {
                        HapticUtils.lightImpact();
                        context.push('/share', extra: {
                          'content': letter.shortQuote,
                          'type': 'letter',
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Letter type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryStart.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              letter.letterTypeEmoji,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              letter.letterType.label,
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.primaryStart,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 20),

                      // Title
                      Text(
                        letter.title,
                        style: AppTypography.displaySmall.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 8),

                      // Date
                      Text(
                        letter.createdAt.formattedLong,
                        style: AppTypography.bodySmall.copyWith(
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                      ).animate(delay: 150.ms).fadeIn(),

                      const SizedBox(height: 32),

                      // Body
                      Text(
                        letter.body,
                        style: AppTypography.bodyLarge.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                          height: 1.8,
                        ),
                      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 40),

                      // Quote card
                      GradientBorderCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Iconsax.quote_up,
                              color: AppColors.primaryStart,
                              size: 32,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              letter.shortQuote,
                              textAlign: TextAlign.center,
                              style: AppTypography.titleMedium.copyWith(
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                                fontStyle: FontStyle.italic,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '— Future You',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.primaryStart,
                              ),
                            ),
                          ],
                        ),
                      ).animate(delay: 300.ms).fadeIn().scale(
                            begin: const Offset(0.9, 0.9),
                            end: const Offset(1, 1),
                          ),

                      const SizedBox(height: 32),

                      // Share button
                      Center(
                        child: PremiumButton(
                          text: 'Share Quote',
                          icon: Iconsax.share,
                          onPressed: () {
                            HapticUtils.mediumImpact();
                            context.push('/share', extra: {
                              'content': letter.shortQuote,
                              'type': 'letter',
                            });
                          },
                        ),
                      ).animate(delay: 400.ms).fadeIn(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
