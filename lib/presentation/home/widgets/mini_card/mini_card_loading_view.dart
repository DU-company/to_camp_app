import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/presentation/camping/base/widgets/address_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/name_box.dart';
import 'package:to_camp/presentation/common/widgets/app_skeleton.dart';
import 'package:to_camp/presentation/home/widgets/mini_card/camping_mini_card.dart';

class MiniCardLoadingView extends ConsumerWidget {
  const MiniCardLoadingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      itemCount: 10,
      itemBuilder: (context, index) => AppSkeleton(
        child: MiniCardLayout(
          image: const AspectRatio(
            aspectRatio: MiniCardLayout.photoAspectRatio,
            child: Bone(uniRadius: MiniCardLayout.photoRadius),
          ),
          name: Skeleton.leaf(
            child: NameBox(name: '숲속 카라반 캠핑장', theme: theme),
          ),
          address: const Skeleton.leaf(
            child: AddressBox(
              doNm: '강원도',
              sigunguNm: '평창군',
              address: '',
              isDetail: false,
            ),
          ),
        ),
      ),
    );
  }
}
