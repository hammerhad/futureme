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
import '../../widgets/chat_bubble.dart';
import '../../widgets/chat_input.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scrollController = ScrollController();
  final _textController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final settings = ref.read(settingsProvider);
    if (!settings.canSendMessage) {
      _showPaywallPrompt();
      return;
    }

    ref.read(chatProvider.notifier).sendMessage(text);
    _textController.clear();
    _scrollToBottom();
  }

  void _showPaywallPrompt() {
    HapticUtils.notification();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _PaywallPrompt(
        onUpgrade: () {
          Navigator.pop(context);
          context.push('/paywall');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen for new messages to scroll
    ref.listen(chatProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
    });

    return SafeArea(
      child: Column(
        children: [
          // Header
          _buildHeader(context, profile, settings, isDark),

          // Chat mode toggles
          _buildModeToggles(chatState, isDark),

          // Messages
          Expanded(
            child: chatState.messages.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: chatState.messages.length +
                        (chatState.isLoading && chatState.streamingMessageId == null ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == chatState.messages.length) {
                        return const Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: ChatBubbleSkeleton(isUser: false),
                        );
                      }
                      final message = chatState.messages[index];
                      return ChatBubble(
                        message: message,
                        onShare: () => _shareMessage(message),
                      ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1, end: 0);
                    },
                  ),
          ),

          // Input area
          ChatInput(
            controller: _textController,
            onSend: _sendMessage,
            onVoiceRecord: _handleVoiceRecord,
            onVisualize: _handleVisualize,
            isLoading: chatState.isLoading,
            remainingMessages: settings.remainingMessages,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    UserProfile? profile,
    AppSettings settings,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryStart.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Future You',
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  '10 years wiser',
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),

          // Actions
          if (!settings.isPro)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: GestureDetector(
                onTap: () => context.push('/paywall'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.crown5,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'PRO',
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModeToggles(ChatState state, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Tone selector
            ...ChatTone.values.map((tone) {
              final isSelected = state.currentTone == tone;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: PremiumChip(
                  label: tone.label,
                  isSelected: isSelected,
                  onTap: () {
                    ref.read(chatProvider.notifier).setTone(tone);
                  },
                ),
              );
            }),

            const SizedBox(width: 8),

            // Roast mode toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: state.roastMode
                    ? Colors.orange.withOpacity(0.2)
                    : (isDark ? AppColors.darkCard : AppColors.lightCard),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: state.roastMode
                      ? Colors.orange
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
              ),
              child: GestureDetector(
                onTap: () {
                  HapticUtils.mediumImpact();
                  ref.read(chatProvider.notifier).toggleRoastMode();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🔥',
                      style: TextStyle(
                        fontSize: 14,
                        color: state.roastMode
                            ? Colors.orange
                            : AppColors.textSecondaryDark,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Roast',
                      style: AppTypography.labelMedium.copyWith(
                        color: state.roastMode
                            ? Colors.orange
                            : (isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8),

            // 3 Choices mode
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: state.threeChoicesMode
                    ? AppColors.accentCyan.withOpacity(0.2)
                    : (isDark ? AppColors.darkCard : AppColors.lightCard),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: state.threeChoicesMode
                      ? AppColors.accentCyan
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
              ),
              child: GestureDetector(
                onTap: () {
                  HapticUtils.mediumImpact();
                  ref.read(chatProvider.notifier).toggleThreeChoicesMode();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🔮',
                      style: TextStyle(
                        fontSize: 14,
                        color: state.threeChoicesMode
                            ? AppColors.accentCyan
                            : AppColors.textSecondaryDark,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '3 Choices',
                      style: AppTypography.labelMedium.copyWith(
                        color: state.threeChoicesMode
                            ? AppColors.accentCyan
                            : (isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight),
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

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryStart.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 36,
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.05, 1.05),
                  duration: 2000.ms,
                ),
            const SizedBox(height: 24),
            Text(
              'Hey, it\'s Future You',
              style: AppTypography.headlineMedium.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ask me anything about your path ahead.\nI\'ve been where you are.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 32),
            _buildSuggestionChips(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChips() {
    final suggestions = [
      'What should I focus on?',
      'Will I be happy?',
      'Help me decide',
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: suggestions.asMap().entries.map((entry) {
        return GestureDetector(
          onTap: () {
            _textController.text = entry.value;
            _sendMessage();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primaryStart.withOpacity(0.3),
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              entry.value,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primaryStart,
              ),
            ),
          ),
        ).animate(delay: Duration(milliseconds: 200 + entry.key * 100)).fadeIn().slideY(begin: 0.2, end: 0);
      }).toList(),
    );
  }

  void _handleVoiceRecord() {
    // TODO: Implement voice recording
    HapticUtils.notification();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice recording coming soon!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleVisualize() {
    // TODO: Implement scene visualization
    HapticUtils.notification();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Scene visualization coming soon!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareMessage(ChatMessage message) {
    context.push('/share', extra: {
      'content': message.content,
      'type': 'quote',
    });
  }
}

class _PaywallPrompt extends StatelessWidget {
  final VoidCallback onUpgrade;

  const _PaywallPrompt({required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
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
          const SizedBox(height: 24),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: const Icon(
              Iconsax.crown5,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'You\'ve reached today\'s limit',
            style: AppTypography.headlineSmall.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upgrade to Pro for unlimited conversations with your Future Self.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 24),
          PremiumButton(
            text: 'Upgrade to Pro',
            onPressed: onUpgrade,
            width: double.infinity,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Maybe later',
              style: AppTypography.labelMedium.copyWith(
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
