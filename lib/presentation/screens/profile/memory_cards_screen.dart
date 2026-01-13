import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class MemoryCardsScreen extends ConsumerWidget {
  const MemoryCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(memoriesProvider);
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
                    Text(
                      'Memory Cards',
                      style: AppTypography.titleLarge.copyWith(
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const Spacer(),
                    if (state.isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      PremiumIconButton(
                        icon: Iconsax.refresh,
                        onPressed: () {
                          HapticUtils.lightImpact();
                          ref.read(memoriesProvider.notifier).extractFromChat();
                        },
                      ),
                  ],
                ),
              ),

              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Facts your Future Self remembers about you. Toggle to include/exclude from conversations.',
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Content
              Expanded(
                child: state.isLoading && state.memories.isEmpty
                    ? _buildLoadingState()
                    : state.memories.isEmpty
                        ? _buildEmptyState(context, ref, isDark)
                        : _buildMemoriesList(context, ref, state.memories, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return const MemoryCardSkeleton();
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref, bool isDark) {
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
                color: AppColors.accentCyan.withOpacity(0.1),
              ),
              child: Icon(
                Iconsax.brain,
                size: 36,
                color: AppColors.accentCyan,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No memories yet',
              style: AppTypography.headlineSmall.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Chat with your Future Self to build up memories about you.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 24),
            PremiumButton(
              text: 'Extract from Chat',
              icon: Iconsax.magic_star,
              onPressed: () {
                ref.read(memoriesProvider.notifier).extractFromChat();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemoriesList(
    BuildContext context,
    WidgetRef ref,
    List<MemoryCard> memories,
    bool isDark,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: memories.length,
      itemBuilder: (context, index) {
        final memory = memories[index];
        return MemoryCardTile(
          memory: memory,
          onToggle: () {
            HapticUtils.selectionClick();
            ref.read(memoriesProvider.notifier).toggleMemory(memory.id);
          },
          onDelete: () {
            HapticUtils.mediumImpact();
            ref.read(memoriesProvider.notifier).deleteMemory(memory.id);
          },
          onEdit: () => _showEditDialog(context, ref, memory),
        ).animate(delay: Duration(milliseconds: index * 50)).fadeIn().slideX(begin: 0.1, end: 0);
      },
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, MemoryCard memory) {
    final controller = TextEditingController(text: memory.content);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        title: Text(
          'Edit Memory',
          style: AppTypography.titleLarge.copyWith(
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Memory content...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(memoriesProvider.notifier)
                  .updateMemoryContent(memory.id, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class MemoryCardTile extends StatelessWidget {
  final MemoryCard memory;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const MemoryCardTile({
    super.key,
    required this.memory,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key(memory.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Iconsax.trash,
          color: AppColors.error,
        ),
      ),
      child: SubtleCard(
        onTap: onEdit,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.accentCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                memory.categoryIcon,
                style: const TextStyle(fontSize: 18),
              ),
            ),

            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memory.content,
                    style: AppTypography.bodyMedium.copyWith(
                      color: memory.isEnabled
                          ? (isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight)
                          : (isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${memory.category.capitalized} • ${memory.createdAt.relative}',
                    style: AppTypography.labelSmall.copyWith(
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Toggle
            PremiumToggle(
              value: memory.isEnabled,
              onChanged: (_) => onToggle(),
            ),
          ],
        ),
      ),
    );
  }
}
