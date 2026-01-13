import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../providers/providers.dart';

class ShareScreen extends ConsumerStatefulWidget {
  final String content;
  final String type;

  const ShareScreen({
    super.key,
    required this.content,
    required this.type,
  });

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _screenshotController = ScreenshotController();
  int _selectedStyleIndex = 0;
  bool _isSharing = false;

  final List<_ShareStyle> _styles = [
    _ShareStyle(
      name: 'Gradient',
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      ),
    ),
    _ShareStyle(
      name: 'Dark',
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
      ),
    ),
    _ShareStyle(
      name: 'Ocean',
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0EA5E9), Color(0xFF06B6D4)],
      ),
    ),
    _ShareStyle(
      name: 'Sunset',
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
      ),
    ),
    _ShareStyle(
      name: 'Forest',
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF10B981), Color(0xFF059669)],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedStyle = _styles[_selectedStyleIndex];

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
                      icon: const Icon(Icons.close),
                    ),
                    Text(
                      'Share',
                      style: AppTypography.titleLarge.copyWith(
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const Spacer(),
                    PremiumButton(
                      text: 'Share',
                      isLoading: _isSharing,
                      onPressed: _shareImage,
                    ),
                  ],
                ),
              ),

              // Preview
              Expanded(
                child: Center(
                  child: Screenshot(
                    controller: _screenshotController,
                    child: _ShareCard(
                      content: widget.content,
                      style: selectedStyle,
                      showWatermark: settings.exportWatermark,
                      type: widget.type,
                    ),
                  ).animate().scale(
                        begin: const Offset(0.9, 0.9),
                        end: const Offset(1, 1),
                        duration: 300.ms,
                      ),
                ),
              ),

              // Style selector
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Style',
                      style: AppTypography.labelMedium.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _styles.length,
                        itemBuilder: (context, index) {
                          final style = _styles[index];
                          final isSelected = _selectedStyleIndex == index;

                          return GestureDetector(
                            onTap: () {
                              HapticUtils.selectionClick();
                              setState(() => _selectedStyleIndex = index);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 60,
                              height: 60,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                gradient: style.gradient,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 3,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.3),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareImage() async {
    setState(() => _isSharing = true);
    HapticUtils.mediumImpact();

    try {
      final image = await _screenshotController.capture();
      if (image == null) return;

      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/future_share_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(image);

      await Share.shareXFiles(
        [XFile(path)],
        text: 'From my Future Self - ${AppConstants.appName}',
      );

      HapticUtils.success();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }
}

class _ShareStyle {
  final String name;
  final LinearGradient gradient;

  const _ShareStyle({
    required this.name,
    required this.gradient,
  });
}

class _ShareCard extends StatelessWidget {
  final String content;
  final _ShareStyle style;
  final bool showWatermark;
  final String type;

  const _ShareCard({
    required this.content,
    required this.style,
    required this.showWatermark,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: style.gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Quote icon
          Icon(
            Iconsax.quote_up,
            color: Colors.white.withOpacity(0.6),
            size: 32,
          ),

          const SizedBox(height: 20),

          // Content
          Text(
            content,
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge.copyWith(
              color: Colors.white,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 24),

          // Signature
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 14,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '— Future You',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),

          if (showWatermark) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Created with ${AppConstants.appName}',
                style: AppTypography.labelSmall.copyWith(
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
