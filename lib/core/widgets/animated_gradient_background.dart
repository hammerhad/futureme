import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Premium animated gradient background with parallax effect
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  final bool enableParallax;

  const AnimatedGradientBackground({
    super.key,
    required this.child,
    this.enableParallax = true,
  });

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _parallaxController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();

    _parallaxController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _parallaxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Base gradient
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(
                    math.cos(_controller.value * 2 * math.pi) * 0.5,
                    math.sin(_controller.value * 2 * math.pi) * 0.5,
                  ),
                  end: Alignment(
                    math.cos((_controller.value + 0.5) * 2 * math.pi) * 0.5,
                    math.sin((_controller.value + 0.5) * 2 * math.pi) * 0.5,
                  ),
                  colors: isDark
                      ? [
                          const Color(0xFF0A0A0F),
                          const Color(0xFF0F0F1A),
                          const Color(0xFF0A0A12),
                        ]
                      : [
                          const Color(0xFFF8F9FC),
                          const Color(0xFFEEF1FA),
                          const Color(0xFFF5F7FC),
                        ],
                ),
              ),
            );
          },
        ),

        // Floating orbs with parallax
        if (widget.enableParallax) ...[
          AnimatedBuilder(
            animation: _parallaxController,
            builder: (context, child) {
              return Positioned(
                top: -100 + math.sin(_parallaxController.value * 2 * math.pi) * 30,
                right: -50 + math.cos(_parallaxController.value * 2 * math.pi) * 20,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primaryStart.withOpacity(isDark ? 0.15 : 0.1),
                        AppColors.primaryStart.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _parallaxController,
            builder: (context, child) {
              return Positioned(
                bottom: -150 + math.cos(_parallaxController.value * 2 * math.pi) * 40,
                left: -100 + math.sin(_parallaxController.value * 2 * math.pi) * 25,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accentPurple.withOpacity(isDark ? 0.12 : 0.08),
                        AppColors.accentPurple.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _parallaxController,
            builder: (context, child) {
              return Positioned(
                top: MediaQuery.of(context).size.height * 0.4 +
                    math.sin((_parallaxController.value + 0.3) * 2 * math.pi) * 35,
                left: MediaQuery.of(context).size.width * 0.3 +
                    math.cos((_parallaxController.value + 0.3) * 2 * math.pi) * 30,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accentCyan.withOpacity(isDark ? 0.1 : 0.06),
                        AppColors.accentCyan.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],

        // Content
        widget.child,
      ],
    );
  }
}
