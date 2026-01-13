import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../providers/providers.dart';

class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Close button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PremiumIconButton(
                    icon: Icons.close,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: Column(
                    children: [
                      // Crown icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryStart.withOpacity(0.4),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Iconsax.crown5,
                          color: Colors.white,
                          size: 48,
                        ),
                      ).animate().scale(
                            begin: const Offset(0, 0),
                            end: const Offset(1, 1),
                            duration: 500.ms,
                            curve: Curves.elasticOut,
                          ),

                      const SizedBox(height: 32),

                      // Title
                      Text(
                        'Unlock Your Full Future',
                        style: AppTypography.displaySmall.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                        textAlign: TextAlign.center,
                      ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 12),

                      Text(
                        'Get unlimited access to everything Future has to offer',
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        textAlign: TextAlign.center,
                      ).animate(delay: 150.ms).fadeIn(),

                      const SizedBox(height: 40),

                      // Features list
                      ..._buildFeatures(isDark),

                      const SizedBox(height: 40),

                      // Pricing options
                      _PricingOption(
                        title: 'Annual',
                        price: '\$59.99',
                        period: '/year',
                        savings: 'Save 50%',
                        isPopular: true,
                        onTap: () => _handlePurchase(context, ref, 'annual'),
                      ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 12),

                      _PricingOption(
                        title: 'Monthly',
                        price: '\$9.99',
                        period: '/month',
                        onTap: () => _handlePurchase(context, ref, 'monthly'),
                      ).animate(delay: 450.ms).fadeIn().slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 24),

                      // Terms
                      Text(
                        'Cancel anytime. Subscriptions auto-renew unless cancelled 24h before the end of the current period.',
                        style: AppTypography.bodySmall.copyWith(
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                        textAlign: TextAlign.center,
                      ).animate(delay: 500.ms).fadeIn(),

                      const SizedBox(height: 16),

                      // Restore purchases
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Checking for purchases...'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Text(
                          'Restore Purchases',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.primaryStart,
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
      ),
    );
  }

  List<Widget> _buildFeatures(bool isDark) {
    final features = [
      ('Unlimited conversations', 'Chat with your Future Self anytime'),
      ('Unlimited image generations', 'Visualize any future scene'),
      ('All letter types', 'Weekly, decisions, hard truths, and more'),
      ('Priority responses', 'Faster AI processing'),
      ('No ads ever', 'Pure, distraction-free experience'),
    ];

    return features.asMap().entries.map((entry) {
      final index = entry.key;
      final feature = entry.value;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: AppColors.success,
                size: 18,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    feature.$1,
                    style: AppTypography.titleSmall.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  Text(
                    feature.$2,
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
      ).animate(delay: Duration(milliseconds: 200 + index * 50)).fadeIn().slideX(begin: 0.1, end: 0);
    }).toList();
  }

  void _handlePurchase(BuildContext context, WidgetRef ref, String plan) {
    HapticUtils.success();

    // TODO: Implement real IAP
    // For now, just enable pro mode as a stub
    ref.read(settingsProvider.notifier).setPro(true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pro activated! (Demo mode)'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }
}

class _PricingOption extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String? savings;
  final bool isPopular;
  final VoidCallback onTap;

  const _PricingOption({
    required this.title,
    required this.price,
    required this.period,
    this.savings,
    this.isPopular = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticUtils.mediumImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isPopular ? AppColors.primaryGradient : null,
          color: isPopular
              ? null
              : (isDark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.circular(20),
          border: isPopular
              ? null
              : Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
          boxShadow: isPopular
              ? [
                  BoxShadow(
                    color: AppColors.primaryStart.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: AppTypography.titleMedium.copyWith(
                          color: isPopular
                              ? Colors.white
                              : (isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight),
                        ),
                      ),
                      if (isPopular) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'BEST VALUE',
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (savings != null)
                    Text(
                      savings!,
                      style: AppTypography.bodySmall.copyWith(
                        color: isPopular
                            ? Colors.white.withOpacity(0.8)
                            : AppColors.success,
                      ),
                    ),
                ],
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: AppTypography.headlineMedium.copyWith(
                    color: isPopular
                        ? Colors.white
                        : (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  period,
                  style: AppTypography.bodySmall.copyWith(
                    color: isPopular
                        ? Colors.white.withOpacity(0.8)
                        : (isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
