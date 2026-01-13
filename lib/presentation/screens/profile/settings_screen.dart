import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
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
                      'Settings',
                      style: AppTypography.titleLarge.copyWith(
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),

              // Settings list
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                  children: [
                    // Appearance section
                    _SectionHeader(title: 'Appearance'),
                    _SettingsTile(
                      icon: Iconsax.moon,
                      title: 'Dark Mode',
                      trailing: PremiumToggle(
                        value: settings.isDarkMode,
                        onChanged: (_) {
                          ref.read(settingsProvider.notifier).toggleDarkMode();
                        },
                      ),
                    ).animate().fadeIn().slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // Experience section
                    _SectionHeader(title: 'Experience'),
                    _SettingsTile(
                      icon: Iconsax.cpu,
                      title: 'Haptics',
                      subtitle: 'Tactile feedback on interactions',
                      trailing: PremiumToggle(
                        value: settings.hapticsEnabled,
                        onChanged: (_) {
                          ref.read(settingsProvider.notifier).toggleHaptics();
                        },
                      ),
                    ).animate(delay: 50.ms).fadeIn().slideX(begin: 0.1, end: 0),
                    _SettingsTile(
                      icon: Iconsax.emoji_happy,
                      title: 'Default Roast Mode',
                      subtitle: 'Start chats in roast mode',
                      trailing: PremiumToggle(
                        value: settings.roastModeDefault,
                        onChanged: (_) {
                          ref.read(settingsProvider.notifier).toggleRoastModeDefault();
                        },
                      ),
                    ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.1, end: 0),
                    _SettingsTile(
                      icon: Iconsax.message_text,
                      title: 'Default Tone',
                      subtitle: ChatTone.values[settings.defaultToneIndex].label,
                      onTap: () => _showToneSelector(context, ref),
                    ).animate(delay: 150.ms).fadeIn().slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // Export section
                    _SectionHeader(title: 'Sharing'),
                    _SettingsTile(
                      icon: Iconsax.gallery,
                      title: 'Export Watermark',
                      subtitle: 'Show "Created with FUTURE" on exports',
                      trailing: PremiumToggle(
                        value: settings.exportWatermark,
                        onChanged: (_) {
                          ref.read(settingsProvider.notifier).toggleExportWatermark();
                        },
                      ),
                    ).animate(delay: 200.ms).fadeIn().slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // Account section
                    _SectionHeader(title: 'Account'),
                    if (!settings.isPro)
                      _SettingsTile(
                        icon: Iconsax.crown5,
                        title: 'Upgrade to Pro',
                        subtitle: 'Unlimited everything',
                        onTap: () => context.push('/paywall'),
                        showArrow: true,
                        highlight: true,
                      ).animate(delay: 250.ms).fadeIn().slideX(begin: 0.1, end: 0),

                    _SettingsTile(
                      icon: Iconsax.refresh,
                      title: 'Restore Purchases',
                      onTap: () {
                        HapticUtils.lightImpact();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Checking for purchases...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      showArrow: true,
                    ).animate(delay: 300.ms).fadeIn().slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // Data section
                    _SectionHeader(title: 'Data & Privacy'),
                    _SettingsTile(
                      icon: Iconsax.export_1,
                      title: 'Export My Data',
                      onTap: () {
                        HapticUtils.lightImpact();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Preparing your data export...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      showArrow: true,
                    ).animate(delay: 350.ms).fadeIn().slideX(begin: 0.1, end: 0),
                    _SettingsTile(
                      icon: Iconsax.trash,
                      title: 'Clear My Data',
                      subtitle: 'Delete all conversations and memories',
                      onTap: () => _showClearDataDialog(context, ref),
                      showArrow: true,
                      danger: true,
                    ).animate(delay: 400.ms).fadeIn().slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // About section
                    _SectionHeader(title: 'About'),
                    _SettingsTile(
                      icon: Iconsax.info_circle,
                      title: 'Version',
                      subtitle: AppConstants.appVersion,
                    ).animate(delay: 450.ms).fadeIn().slideX(begin: 0.1, end: 0),
                    _SettingsTile(
                      icon: Iconsax.document,
                      title: 'Privacy Policy',
                      onTap: () {
                        // TODO: Open privacy policy
                      },
                      showArrow: true,
                    ).animate(delay: 500.ms).fadeIn().slideX(begin: 0.1, end: 0),
                    _SettingsTile(
                      icon: Iconsax.document_text,
                      title: 'Terms of Service',
                      onTap: () {
                        // TODO: Open terms
                      },
                      showArrow: true,
                    ).animate(delay: 550.ms).fadeIn().slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 40),

                    // App name ideas (for reference)
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Made with ❤️',
                            style: AppTypography.bodySmall.copyWith(
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppConstants.appName,
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primaryStart,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 600.ms).fadeIn(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showToneSelector(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.read(settingsProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Default Tone',
              style: AppTypography.headlineSmall.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 16),
            ...ChatTone.values.asMap().entries.map((entry) {
              final index = entry.key;
              final tone = entry.value;
              final isSelected = settings.defaultToneIndex == index;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SubtleCard(
                  onTap: () {
                    HapticUtils.selectionClick();
                    ref.read(settingsProvider.notifier).setDefaultTone(index);
                    Navigator.pop(context);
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
                                : AppColors.darkBorder,
                            width: 2,
                          ),
                          color: isSelected
                              ? AppColors.primaryStart
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tone.label,
                            style: AppTypography.titleSmall.copyWith(
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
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
                    ],
                  ),
                ),
              );
            }),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'This will delete all your conversations, memories, letters, and timeline. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              HapticUtils.heavyImpact();
              ref.read(repositoryProvider).clearAllData();
              ref.read(chatProvider.notifier).refresh();
              ref.read(memoriesProvider.notifier).refresh();
              ref.read(timelineProvider.notifier).refresh();
              ref.read(lettersProvider.notifier).refresh();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All data cleared'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showArrow;
  final bool highlight;
  final bool danger;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showArrow = false,
    this.highlight = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = highlight
        ? AppColors.primaryStart
        : (danger ? AppColors.error : AppColors.primaryStart);

    return SubtleCard(
      onTap: onTap,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    color: danger
                        ? AppColors.error
                        : (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (showArrow)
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
