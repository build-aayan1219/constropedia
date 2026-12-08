import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Monochrome editorial design tokens and responsive scale helpers
/// scoped exclusively to the redesigned homepage.
class HomeTokens {
  HomeTokens._();

  // Colours — strict monochrome
  static const Color heroPaper = Color(0xFFDADADA);
  static const Color heroInk = Color(0xFF111111);
  static const Color statsFrameBg = Color(0xFFCDCDCD);

  static const Color canvasBlack = Color(0xFF000000);
  static const Color lightText = Color(0xFFF4F4F4);
  static const Color mutedText = Color(0xFF6F6F6F);

  static const Color panelLightCard = Color(0xFFD6D6D6);
  static const Color panelDarkCard = Color(0xFF262626);

  static const Color hairline14 = Color(0x24FFFFFF); // 14% white
  static const Color hairline28 = Color(0x47FFFFFF); // 28% white
  static const Color darkHairline18 = Color(0x2E111111);

  static const double desktopBreakpoint = 760.0;

  static bool isPhone(double width) => width <= desktopBreakpoint;

  /// Responsive unit `u`:
  /// - Wide (> 760 px): min(width / 1440, 1.333)
  /// - Phone (<= 760 px): width / 390
  static double unit(double width) {
    if (isPhone(width)) {
      return width / 390.0;
    }
    return math.min(width / 1440.0, 1.333);
  }

  /// Font size in `u` clamped to at least 11 logical px.
  static double fs(double uValue, double u) => math.max(11.0, uValue * u);

  static TextStyle interTight({
    required double size,
    double weight = 500,
    Color color = lightText,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'InterTight',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static TextStyle archivo({
    required double size,
    double weight = 600,
    double widthAxis = 100,
    Color color = lightText,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontVariations: [
        FontVariation('wdth', widthAxis),
        FontVariation('wght', weight),
      ],
    );
  }
}

/// Ensures any interactive widget has at least a 44x44 logical px tap target.
class HomeTapTarget extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  final BorderRadius? borderRadius;

  const HomeTapTarget({
    super.key,
    required this.child,
    this.onTap,
    this.tooltip,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius ?? BorderRadius.circular(22),
          child: content,
        ),
      );
    }

    if (tooltip != null) {
      content = Tooltip(message: tooltip!, child: content);
    }

    return content;
  }
}

/// Pill or button with subtle 1px lift on web hover.
class HomeHoverButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color? borderColor;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double? minWidth;
  final double? minHeight;

  const HomeHoverButton({
    super.key,
    required this.child,
    required this.onTap,
    this.backgroundColor = HomeTokens.heroInk,
    this.borderColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    this.minWidth,
    this.minHeight,
  });

  @override
  State<HomeHoverButton> createState() => _HomeHoverButtonState();
}

class _HomeHoverButtonState extends State<HomeHoverButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dy = (!reduceMotion && _hovered) ? -1.0 : 0.0;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, dy, 0),
        constraints: BoxConstraints(
          minWidth: widget.minWidth ?? 44,
          minHeight: widget.minHeight ?? 44,
        ),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: widget.borderRadius,
          border: widget.borderColor != null
              ? Border.all(color: widget.borderColor!, width: 1)
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius,
            onTap: widget.onTap,
            child: Padding(
              padding: widget.padding,
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Number count-up text that respects reduced motion and runs once when triggered.
class HomeCountUpText extends StatefulWidget {
  final int targetValue;
  final TextStyle style;
  final bool trigger;
  final String suffix;

  const HomeCountUpText({
    super.key,
    required this.targetValue,
    required this.style,
    this.trigger = true,
    this.suffix = '',
  });

  @override
  State<HomeCountUpText> createState() => _HomeCountUpTextState();
}

class _HomeCountUpTextState extends State<HomeCountUpText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    if (widget.trigger) {
      _hasStarted = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant HomeCountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !_hasStarted) {
      _hasStarted = true;
      _controller.forward(from: 0);
    } else if (widget.targetValue != oldWidget.targetValue && widget.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatNumber(int value) {
    final raw = value.toString();
    if (raw.length <= 3) return raw;
    final buffer = StringBuffer();
    int count = 0;
    for (int i = raw.length - 1; i >= 0; i--) {
      buffer.write(raw[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(',');
      }
    }
    return buffer.toString().split('').reversed.join();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(
        '${_formatNumber(widget.targetValue)}${widget.suffix}',
        style: widget.style,
      );
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final current = (widget.targetValue * _animation.value).round();
        return Text(
          '${_formatNumber(current)}${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}
