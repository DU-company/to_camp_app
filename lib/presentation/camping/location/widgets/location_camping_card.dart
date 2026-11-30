import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:to_camp/core/theme/foundation/app_theme.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/base/widgets/image_box.dart';
import 'package:to_camp/presentation/camping/wishlist/widgets/like_button.dart';

const _inset = EdgeInsets.all(10);
const _gap = 10.0;
const _photoRatio = 1.25;

double _panelPhotoWidth(double contentWidth) =>
    math.min(112, (contentWidth - _gap) * 0.4);

double _textHeight(BuildContext context, AppTypo typo) {
  final scaler = MediaQuery.textScalerOf(context);
  double twoLines(TextStyle style) =>
      2 *
      (scaler.scale(style.fontSize!) * style.height!).ceilToDouble();
  return twoLines(typo.subtitle1) + 4 + twoLines(typo.body1);
}

String _address(CampingModel model) =>
    '${model.doNm} ${model.sigunguNm}'.trim();

/// 지도 목록과 모바일 카드에서 캠핑장 이름, 주소, 사진을 보여준다.
class LocationCampingCard extends ConsumerWidget {
  const LocationCampingCard({
    super.key,
    required this.model,
    this.onOpenDetail,
  });

  final CampingModel model;
  final VoidCallback? onOpenDetail;

  static double carouselHeight(BuildContext context, AppTypo typo) =>
      math.max(120, _textHeight(context, typo) + 16);

  // 화면 밖의 마커를 선택해도 목록을 이동할 수 있도록 기본 행과 선택 행의 높이를 구한다.
  static ({double normal, double selected}) listCardHeights(
    BuildContext context,
    double width,
    AppTypo typo,
    CampingModel? selection,
  ) {
    final contentWidth = width - _inset.horizontal;
    final photoWidth = _panelPhotoWidth(contentWidth);
    final imageHeight = photoWidth / _photoRatio;
    final normal =
        _inset.vertical +
        math.max(imageHeight, _textHeight(context, typo));
    if (selection == null) return (normal: normal, selected: normal);

    // 선택한 행만 실제 줄바꿈을 재서 이름이 짧을 때 빈 줄을 남기지 않는다.
    final textWidth = contentWidth - photoWidth - _gap;
    double height(String text, TextStyle style, double maxWidth) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        maxLines: 2,
        ellipsis: '…',
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout(maxWidth: maxWidth);
      final result = painter.height.ceilToDouble();
      painter.dispose();
      return result;
    }

    final title = height(
      selection.name,
      typo.subtitle1.copyWith(fontWeight: typo.semiBold),
      textWidth,
    );
    final address = height(
      _address(selection),
      typo.body1.copyWith(fontWeight: typo.regular),
      textWidth,
    );
    final action = height(
      '자세히',
      typo.body1.copyWith(fontWeight: typo.semiBold),
      textWidth - 18,
    );
    return (
      normal: normal,
      selected:
          _inset.vertical +
          math.max(
            imageHeight,
            title +
                4 +
                address +
                math.max(kMinInteractiveDimension, action),
          ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final mobile = context.layout(false, mobile: true);
    return Padding(
      padding: mobile ? const EdgeInsets.all(8) : _inset,
      child: LayoutBuilder(
        builder: (context, slot) {
          final photoWidth = mobile
              ? (slot.maxWidth - 8) * 0.4
              : _panelPhotoWidth(slot.maxWidth);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CampingAddress(
                  model: model,
                  theme: theme,
                  onOpenDetail: onOpenDetail,
                ),
              ),
              SizedBox(width: mobile ? 8 : _gap),
              Align(
                alignment: Alignment.topRight,
                child: SizedBox(
                  width: photoWidth,
                  child: ImageBox(
                    radius: mobile ? 6 : 8,
                    thumbUrl: model.thumbUrl,
                    aspectRatio: mobile
                        ? math.max(1, photoWidth / slot.maxHeight)
                        : _photoRatio,
                    likeButton: LikeButton(
                      campingModel: model,
                      position: mobile ? 0 : -3,
                      size: mobile ? 24 : 18,
                      compact: !mobile,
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

/// 지도 카드 상단의 캠핑장 이름과 주소, 선택한 행의 상세 진입 버튼.
class _CampingAddress extends StatelessWidget {
  const _CampingAddress({
    required this.model,
    required this.theme,
    this.onOpenDetail,
  });

  final CampingModel model;
  final AppTheme theme;
  final VoidCallback? onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          model.name,
          style: theme.typo.subtitle1.copyWith(
            fontWeight: theme.typo.semiBold,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          _address(model),
          style: theme.typo.body1.copyWith(
            color: theme.color.subtext,
            fontWeight: theme.typo.regular,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // 선택한 카드에서는 이름과 주소를 상단에, 상세 버튼을 하단에 고정한다.
        if (onOpenDetail != null) ...[
          const Spacer(),
          TextButton(
            onPressed: onOpenDetail,
            style: TextButton.styleFrom(
              minimumSize: const Size(
                kMinInteractiveDimension,
                kMinInteractiveDimension,
              ),
              padding: EdgeInsets.zero,
              alignment: Alignment.bottomLeft,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.standard,
              overlayColor: Colors.transparent,
              splashFactory: NoSplash.splashFactory,
              foregroundColor: theme.color.primary,
              textStyle: theme.typo.body1.copyWith(
                fontWeight: theme.typo.semiBold,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    '자세히',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    semanticsLabel: '${model.name} 자세히 보기',
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right, size: 16),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
