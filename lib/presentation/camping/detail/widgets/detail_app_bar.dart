import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/core/const/data.dart';
import 'package:to_camp/data/models/camping_detail_model.dart';
import 'package:to_camp/presentation/common/widgets/custom_icon_button.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/presentation/image/widgets/base_network_image.dart';
import 'package:to_camp/presentation/image/screen/image_grid_screen.dart';
import 'package:to_camp/presentation/camping/wishlist/widgets/like_button.dart';
import 'package:to_camp/core/utils/deep_link_utils.dart';

class DetailAppBar extends ConsumerWidget {
  final CampingDetailModel detailModel;
  const DetailAppBar({super.key, required this.detailModel});

  static double expandedHeight(BuildContext context) =>
      context.layout(300, tablet: 450, desktop: 350);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SliverAppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 8,
      toolbarHeight: 42,
      title: _Buttons(detailModel: detailModel),
      expandedHeight: expandedHeight(context),
      flexibleSpace: FlexibleSpaceBar(
        background: DetailPhotoPager(detailModel: detailModel),
      ),
    );
  }
}

class _Buttons extends ConsumerWidget {
  final CampingDetailModel detailModel;
  const _Buttons({required this.detailModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        CustomIconButton(
          onTap: () {
            context.pop();
          },
          icon: PhosphorIconsBold.caretLeft,
          foregroundColor: Colors.black,
          backgroundColor: Colors.white,
        ),
        const Spacer(),
        LikeButton(
          campingModel: detailModel.campingModel,
          isDetail: true,
          size: 24,
        ),
        CustomIconButton(
          onTap: () => DeepLinkUtils.shareLink(
            context,
            detailModel.campingModel,
          ),
          icon: PhosphorIcons.shareNetwork(),
        ),
      ],
    );
  }
}

/// 캠핑장 상세 화면과 지도 패널에서 함께 사용하는 사진 뷰어.
class DetailPhotoPager extends StatefulWidget {
  final CampingDetailModel detailModel;
  const DetailPhotoPager({super.key, required this.detailModel});

  @override
  State<DetailPhotoPager> createState() => _DetailPhotoPagerState();
}

class _DetailPhotoPagerState extends State<DetailPhotoPager> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final detail = widget.detailModel;
    final images = [
      /// 썸네일이 있으면 첫 사진으로 표시한다. 상세 사진이 없으면 썸네일만 보여준다.
      if (detail.campingModel.thumbUrl.isNotEmpty)
        detail.campingModel.thumbUrl,
      ...detail.imgUrls,
    ];

    /// 썸네일 및 상세 이미지가 없는 경우
    if (images.isEmpty) {
      return Image.asset(
        CAMPING_IMAGE,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => context.pushNamed(
            ImageGridScreen.routeName,
            extra: detail.imgUrls,
          ),

          /// 상세 이미지가 있으면 페이지를 넘겨 볼 수 있다.
          child: PageView.builder(
            onPageChanged: (index) => setState(() => _index = index),
            itemCount: images.length,
            itemBuilder: (context, index) =>
                BaseNetworkImage(imgUrl: images[index]),
          ),
        ),
        _IndexBox(index: _index, length: images.length),
      ],
    );
  }
}

class _IndexBox extends ConsumerWidget {
  final int index;
  final int length;
  const _IndexBox({required this.index, required this.length});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Positioned(
      bottom: 16,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: theme.color.surface.withValues(alpha: 0.6),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8),
            bottomLeft: Radius.circular(8),
          ),
        ),
        child: Text(
          '전경 | ${index + 1}/$length',
          style: theme.typo.body1,
        ),
      ),
    );
  }
}
