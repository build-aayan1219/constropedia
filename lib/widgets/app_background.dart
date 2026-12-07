import 'dart:ui';
import 'package:flutter/material.dart';

/// Full-screen background wrapper.
///
/// Layout rules (order matters — first child is painted at the bottom):
///   1. Wallpaper image  (Positioned.fill, BoxFit.cover)
///   2. Left-to-right dark gradient overlay
///   3. Bottom-to-top dark gradient (extra contrast at bottom)
///   4. The [child] widget  ← Positioned.fill so it gets full size
///
/// The Stack uses [StackFit.expand] so it always fills its parent.
/// Do NOT add another SafeArea around this widget; one is included inside.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      // ← Critical: without this the Stack collapses to zero size
      fit: StackFit.expand,
      children: [
        // 1. Wallpaper — fixed behind everything
        Positioned.fill(
          child: Image.asset(
            'assets/images/constropedia_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),

        // 2. Dark horizontal gradient (darker on left for text readability)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.85),
                  Colors.black.withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
        ),

        // 3. Bottom-to-top dark gradient (extra contrast for lower content)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.75),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6],
              ),
            ),
          ),
        ),

        // 4. Content — Positioned.fill so Column/children get full dimensions
        Positioned.fill(
          child: SafeArea(child: child),
        ),
      ],
    );
  }
}

/// Frosted-glass container used throughout the app.
///
/// • Background: `Colors.black.withOpacity(0.45)`
/// • Border radius: 16–20 dp (default 18)
/// • 1 dp border at 15 % white opacity
/// • Optional `BackdropFilter` blur (sigmaX/Y = 12)
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 18.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: card,
        ),
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}
