import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:to_camp/core/theme/foundation/app_theme.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/core/utils/deep_link_utils.dart';
import 'package:to_camp/data/models/camping_detail_model.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/detail/view_model/camping_detail_state.dart';
import 'package:to_camp/presentation/camping/detail/view_model/camping_detail_view_model.dart';
import 'package:to_camp/presentation/camping/detail/widgets/detail_app_bar.dart';
import 'package:to_camp/presentation/camping/detail/widgets/detail_body.dart';
import 'package:to_camp/presentation/camping/detail/widgets/detail_footer.dart';
import 'package:to_camp/presentation/camping/detail/widgets/detail_map.dart';
import 'package:to_camp/presentation/common/widgets/app_skeleton.dart';
import 'package:to_camp/presentation/common/widgets/error_message_widget.dart';
import 'package:to_camp/presentation/image/widgets/base_network_image.dart';

/// 지도에서 선택한 캠핑장의 상세 정보를 목록과 같은 패널에 표시한다.
class LocationDetailPanel extends ConsumerWidget {
  final CampingModel model;
  final VoidCallback onBack;

  const LocationDetailPanel({
    super.key,
    required this.model,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    // 상세 본문의 반응형 배치는 패널 너비를 기준으로 계산한다.
    return LayoutBuilder(
      builder: (context, constraints) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: constraints.biggest,
          padding: EdgeInsets.zero,
        ),
        child: Column(
          children: [
            _buildHeader(context, theme),
            Divider(height: 1, color: theme.color.inactiveContainer),
            Expanded(child: _DetailContent(model: model)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppTheme theme) => Row(
    children: [
      IconButton(
        tooltip: '목록으로',
        onPressed: onBack,
        style: IconButton.styleFrom(
          foregroundColor: Colors.black,
          backgroundColor: theme.brightness == Brightness.dark
              ? Colors.white
              : null,
        ),
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(child: Text('캠핑장 상세', style: theme.typo.subtitle1)),
      IconButton(
        tooltip: '공유',
        onPressed: () => DeepLinkUtils.shareLink(context, model),
        icon: Icon(Icons.share_outlined, color: theme.color.text),
      ),
    ],
  );
}

/// 선택한 캠핑장의 상세 조회 상태에 따라 미리보기, 본문 또는 재시도 버튼을 표시한다.
class _DetailContent extends ConsumerWidget {
  const _DetailContent({required this.model});

  final CampingModel model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = campingDetailViewModelProvider(model.id);
    final state = ref.watch(provider);
    if (state is CampingDetailError) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: ErrorMessageWidget(
            message: state.message,
            onTap: () => ref.read(provider.notifier).getDetail(),
          ),
        ),
      );
    }
    final detail = state is CampingDetailSuccess
        ? state.detail
        : null;
    return Column(
      children: [
        Expanded(
          // 사진과 캠핑장 정보는 함께 스크롤한다.
          child: CustomScrollView(
            key: ValueKey(model.id),
            primary: false,
            slivers: [
              SliverToBoxAdapter(
                child: AspectRatio(
                  aspectRatio: 1.5,
                  child: _photo(detail),
                ),
              ),
              DetailBody(campingModel: detail?.campingModel ?? model),
              if (detail != null)
                SliverToBoxAdapter(
                  child: DetailMap(
                    model: detail.campingModel,
                    showMap: false,
                  ),
                ),
            ],
          ),
        ),
        // 예약 버튼은 스크롤 영역 아래에 고정한다.
        if (detail != null) DetailFooter(detailModel: detail),
      ],
    );
  }

  Widget _photo(CampingDetailModel? detail) {
    if (detail != null) return DetailPhotoPager(detailModel: detail);
    if (model.thumbUrl.isNotEmpty) {
      return BaseNetworkImage(imgUrl: model.thumbUrl);
    }
    return const AppSkeleton(child: Bone.square());
  }
}
