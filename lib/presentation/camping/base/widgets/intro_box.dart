import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/presentation/common/widgets/custom_icon_button.dart';
import 'package:to_camp/core/theme/foundation/app_theme.dart';
import 'package:to_camp/core/theme/res/layout.dart';

/// 상세 설명이 접힌 줄 수를 넘을 때만 펼치기 버튼을 표시한다.
class IntroBox extends StatefulWidget {
  final String lineIntro;
  final String intro;
  final AppTheme theme;
  final int maxLine;
  const IntroBox({
    super.key,
    required this.lineIntro,
    required this.intro,
    required this.theme,
    this.maxLine = 5,
  });

  @override
  State<IntroBox> createState() => _IntroBoxState();
}

class _IntroBoxState extends State<IntroBox> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final intro = widget.intro.trim();
    final short = widget.lineIntro.trim();
    final text = short.length > intro.length ? short : intro;
    if (text.isEmpty) return const SizedBox.shrink();

    final style = DefaultTextStyle.of(context).style.merge(
      context.layout(
        widget.theme.typo.subtitle1.copyWith(
          height: 1.5,
          wordSpacing: 4,
        ),
        tablet: widget.theme.typo.headline6.copyWith(
          height: 1.5,
          wordSpacing: 4,
          fontWeight: widget.theme.typo.regular,
        ),
        desktop: widget.theme.typo.headline5.copyWith(
          height: 1.5,
          wordSpacing: 4,
          fontWeight: widget.theme.typo.regular,
        ),
      ),
    );
    final span = TextSpan(text: text, style: style);
    final scaler = MediaQuery.textScalerOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 현재 너비와 글자 배율로 접힌 본문을 측정해, 실제로 잘릴 때만 더보기를 표시한다.
          final painter = TextPainter(
            text: span,
            maxLines: widget.maxLine,
            ellipsis: '…',
            textDirection: Directionality.of(context),
            textScaler: scaler,
            locale: Localizations.maybeLocaleOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          final overflows = painter.didExceedMaxLines;
          painter.dispose();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                text,
                style: style,
                textScaler: scaler,
                maxLines: expanded ? null : widget.maxLine,
                overflow: expanded
                    ? TextOverflow.clip
                    : TextOverflow.ellipsis,
              ),

              /// ReadMoreButton
              if (overflows)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Tooltip(
                      message: expanded ? '설명 접기' : '설명 더보기',
                      child: CustomIconButton(
                        foregroundColor: widget.theme.color.primary,
                        onTap: () =>
                            setState(() => expanded = !expanded),
                        icon: expanded
                            ? PhosphorIconsBold.caretUp
                            : PhosphorIconsBold.caretDown,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
