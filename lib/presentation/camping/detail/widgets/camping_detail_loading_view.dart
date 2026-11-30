import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:to_camp/core/provider/current_camping_provider.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/presentation/camping/detail/widgets/detail_app_bar.dart';
import 'package:to_camp/presentation/camping/detail/widgets/detail_body.dart';
import 'package:to_camp/presentation/common/widgets/app_skeleton.dart';
import 'package:to_camp/presentation/image/widgets/base_network_image.dart';

class CampingDetailLoadingView extends ConsumerWidget {
  final String id;
  const CampingDetailLoadingView({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCampingProvider);
    final preview = selected?.id == id ? selected : null;
    final thumbUrl = preview?.thumbUrl ?? '';
    final imageHeight =
        DetailAppBar.expandedHeight(context) +
        MediaQuery.paddingOf(context).top;

    return FractionallySizedBox(
      alignment: Alignment.topLeft,
      widthFactor: context.layout(1.0, desktop: 0.5),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: imageHeight,
              child: thumbUrl.isEmpty
                  ? const AppSkeleton(child: Bone.square())
                  : BaseNetworkImage(imgUrl: thumbUrl),
            ),
          ),
          if (preview != null)
            DetailBody(campingModel: preview)
          else
            const SliverToBoxAdapter(child: _DetailTextSkeleton()),
        ],
      ),
    );
  }
}

class _DetailTextSkeleton extends ConsumerWidget {
  const _DetailTextSkeleton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typo = ref.watch(themeServiceProvider).typo;
    final title = context.layout(
      typo.headline3,
      mobile: typo.headline5,
    );
    final address = context.layout(
      typo.headline6,
      mobile: typo.subtitle1,
    );
    final scaler = MediaQuery.textScalerOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        8,
        context.layout(8, mobile: 16),
        8,
        8,
      ),
      child: AppSkeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone.text(
              fontSize: scaler.scale(title.fontSize!),
              words: 2,
            ),
            const SizedBox(height: 4),
            Bone.text(
              fontSize: scaler.scale(address.fontSize!),
              words: 3,
            ),
          ],
        ),
      ),
    );
  }
}
