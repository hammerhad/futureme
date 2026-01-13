import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../core/utils/extensions.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/models.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onShare;

  const ChatBubble({
    super.key,
    required this.message,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (message.isThreeChoices && message.threeChoicesData != null) {
      return _buildThreeChoicesBubble(context, isDark);
    }

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          if (!message.isUser) {
            HapticUtils.mediumImpact();
            _showOptions(context);
          }
        },
        child: Container(
          margin: EdgeInsets.only(
            left: message.isUser ? 60 : 16,
            right: message.isUser ? 16 : 60,
            top: 4,
            bottom: 4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: message.isUser ? AppColors.primaryGradient : null,
            color: message.isUser
                ? null
                : (isDark ? AppColors.darkCard : AppColors.lightCard),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(message.isUser ? 20 : 4),
              bottomRight: Radius.circular(message.isUser ? 4 : 20),
            ),
            boxShadow: message.isUser
                ? [
                    BoxShadow(
                      color: AppColors.primaryStart.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.isVoiceNote)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.microphone,
                      size: 14,
                      color: message.isUser
                          ? Colors.white.withOpacity(0.8)
                          : AppColors.primaryStart,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Voice note',
                      style: AppTypography.labelSmall.copyWith(
                        color: message.isUser
                            ? Colors.white.withOpacity(0.8)
                            : AppColors.primaryStart,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              if (message.isStreaming)
                StreamingText(
                  text: message.content,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                    height: 1.5,
                  ),
                )
              else
                Text(
                  message.content,
                  style: AppTypography.bodyMedium.copyWith(
                    color: message.isUser
                        ? Colors.white
                        : (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
                    height: 1.5,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                message.timestamp.formattedTime,
                style: AppTypography.labelSmall.copyWith(
                  color: message.isUser
                      ? Colors.white.withOpacity(0.6)
                      : (isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThreeChoicesBubble(BuildContext context, bool isDark) {
    final lines = message.threeChoicesData!.split('\n');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GradientBorderCard(
        padding: const EdgeInsets.all(20),
        gradientColors: [
          AppColors.accentCyan,
          AppColors.primaryStart,
          AppColors.accentPurple,
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🔮', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  '3 Choices Analysis',
                  style: AppTypography.titleMedium.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...lines.map((line) {
              if (line.trim().isEmpty) return const SizedBox(height: 8);

              final isHeader = line.startsWith('OPTION') ||
                  line.startsWith('MY RECOMMENDATION') ||
                  line.startsWith('YOUR NEXT');

              if (isHeader) {
                return Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Text(
                    line,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.primaryStart,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  line,
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onShare,
                    icon: const Icon(Iconsax.share, size: 16),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryStart,
                      side: const BorderSide(color: AppColors.primaryStart),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Iconsax.share),
              title: const Text('Share as quote'),
              onTap: () {
                Navigator.pop(context);
                onShare?.call();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.copy),
              title: const Text('Copy text'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Copy to clipboard
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
}
