import 'package:flutter/material.dart';

import 'home_tokens.dart';

/// Section 5: 111u black bar + scroll-driven word-by-word fill statement + sub-line.
class HomeStatementSection extends StatefulWidget {
  final double u;
  final bool isPhone;
  final ScrollController scrollController;
  final GlobalKey statementKey;
  final VoidCallback onScrollToStatement;

  const HomeStatementSection({
    super.key,
    required this.u,
    required this.isPhone,
    required this.scrollController,
    required this.statementKey,
    required this.onScrollToStatement,
  });

  @override
  State<HomeStatementSection> createState() => _HomeStatementSectionState();
}

class _HomeStatementSectionState extends State<HomeStatementSection> {
  static const List<List<String>> _statementLines = [
    ['We', 'believe', 'good', 'construction', 'starts'],
    ['with', 'understanding,', 'not', 'guesswork.'],
    ['Every', 'term,', 'material', 'and', 'practice', 'is'],
    ['explained', 'to', 'help', 'you', 'learn,', 'test', 'yourself,'],
    ['and', 'build', 'with', 'confidence.'],
  ];

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      color: HomeTokens.canvasBlack,
      child: Column(
        children: [
          // 111u black bar with bottom hairline
          _buildTopBar(u, reduceMotion),

          // Statement section
          Container(
            key: widget.statementKey,
            padding: EdgeInsets.only(
              top: widget.isPhone ? 72 * u : 170 * u,
              bottom: widget.isPhone ? 96 * u : 230 * u,
              left: widget.isPhone ? 20 * u : 40 * u,
              right: widget.isPhone ? 20 * u : 40 * u,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: widget.isPhone ? double.infinity : 830 * u,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _ScrollFillStatement(
                      lines: _statementLines,
                      u: u,
                      isPhone: widget.isPhone,
                      reduceMotion: reduceMotion,
                      scrollController: widget.scrollController,
                      sectionKey: widget.statementKey,
                    ),
                    SizedBox(height: widget.isPhone ? 56 * u : 150 * u),
                    Text(
                      'From first definition to quiz score.\nBuilt for students and site engineers.',
                      textAlign: TextAlign.center,
                      style: HomeTokens.interTight(
                        size: HomeTokens.fs(widget.isPhone ? 16 : 23, u),
                        weight: 500,
                        color: HomeTokens.lightText,
                        height: 1.45,
                      ),
                    ).let((textWidget) {
                      // Last sentence in grey as specified
                      return RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: HomeTokens.interTight(
                            size: HomeTokens.fs(widget.isPhone ? 16 : 23, u),
                            weight: 500,
                            color: HomeTokens.lightText,
                            height: 1.45,
                          ),
                          children: const [
                            TextSpan(
                              text: 'From first definition to quiz score.\n',
                            ),
                            TextSpan(
                              text: 'Built for students and site engineers.',
                              style: TextStyle(color: HomeTokens.mutedText),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(double u, bool reduceMotion) {
    final barStyle = HomeTokens.archivo(
      size: HomeTokens.fs(widget.isPhone ? 11.5 : 14, u),
      weight: 500,
      widthAxis: 112,
      color: HomeTokens.lightText,
      letterSpacing: 0.9,
    );

    return Container(
      height: widget.isPhone ? 72 * u : 111 * u,
      padding: EdgeInsets.symmetric(horizontal: widget.isPhone ? 16 * u : 57 * u),
      decoration: const BoxDecoration(
        color: HomeTokens.canvasBlack,
        border: Border(
          bottom: BorderSide(color: HomeTokens.hairline28, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Left: CIVIL ENGG (second word grey)
          RichText(
            text: TextSpan(
              style: barStyle,
              children: const [
                TextSpan(text: 'CIVIL '),
                TextSpan(
                  text: 'ENGG',
                  style: TextStyle(color: HomeTokens.mutedText),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Centre: SCROLL DOWN with white round arrow
          InkWell(
            onTap: widget.onScrollToStatement,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('SCROLL DOWN', style: barStyle),
                  SizedBox(width: 10 * u),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_downward_rounded,
                      size: 18,
                      color: HomeTokens.heroInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          if (!widget.isPhone)
            Text(
              'LEARN ON SITE',
              style: barStyle.copyWith(color: HomeTokens.mutedText),
            ),
        ],
      ),
    );
  }
}

class _ScrollFillStatement extends StatelessWidget {
  final List<List<String>> lines;
  final double u;
  final bool isPhone;
  final bool reduceMotion;
  final ScrollController scrollController;
  final GlobalKey sectionKey;

  const _ScrollFillStatement({
    required this.lines,
    required this.u,
    required this.isPhone,
    required this.reduceMotion,
    required this.scrollController,
    required this.sectionKey,
  });

  double _computeProgress(BuildContext context) {
    if (reduceMotion) return 1.0;

    final box = sectionKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return 0.0;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final top = box.localToGlobal(Offset.zero).dy;
    final startY = viewportHeight * 0.85;
    final endY = viewportHeight * 0.18;
    final raw = (startY - top) / (startY - endY);
    return raw.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = isPhone ? HomeTokens.fs(28, u) : HomeTokens.fs(52, u);
    final baseStyle = HomeTokens.interTight(
      size: fontSize,
      weight: 500,
      color: HomeTokens.mutedText,
      height: 1.33,
      letterSpacing: -0.028 * fontSize,
    );

    final totalWords = lines.fold<int>(0, (sum, line) => sum + line.length);

    Widget buildText(double progress) {
      final filledHead = progress * (totalWords + 3.0);
      int wordIndex = 0;
      final spans = <InlineSpan>[];

      for (int lineIdx = 0; lineIdx < lines.length; lineIdx++) {
        final line = lines[lineIdx];
        for (int wIdx = 0; wIdx < line.length; wIdx++) {
          final word = line[wIdx];
          final t = ((filledHead - wordIndex) / 3.0).clamp(0.0, 1.0);
          final color = Color.lerp(
            HomeTokens.mutedText,
            HomeTokens.lightText,
            t,
          )!;
          final trailing = wIdx < line.length - 1
              ? ' '
              : (lineIdx < lines.length - 1 ? '\n' : '');

          spans.add(
            TextSpan(
              text: '$word$trailing',
              style: baseStyle.copyWith(color: color),
            ),
          );
          wordIndex++;
        }
      }

      return RichText(
        textAlign: TextAlign.center,
        text: TextSpan(children: spans),
      );
    }

    if (reduceMotion) {
      return buildText(1.0);
    }

    return AnimatedBuilder(
      animation: scrollController,
      builder: (context, _) {
        return buildText(_computeProgress(context));
      },
    );
  }
}

extension _WidgetLet<T> on T {
  R let<R>(R Function(T) block) => block(this);
}
