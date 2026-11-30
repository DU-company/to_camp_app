import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/base/widgets/address_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/image_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/name_box.dart';
import 'package:to_camp/presentation/camping/wishlist/widgets/like_button.dart';

class CampingMiniCard extends ConsumerWidget {
  final CampingModel campingModel;

  const CampingMiniCard({super.key, required this.campingModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MiniCardLayout(
      image: ImageBox(
        aspectRatio: MiniCardLayout.photoAspectRatio,
        radius: MiniCardLayout.photoRadius,
        thumbUrl: campingModel.thumbUrl,
        likeButton: LikeButton(campingModel: campingModel, size: 24),
      ),
      name: NameBox(
        name: campingModel.name,
        theme: ref.watch(themeServiceProvider),
      ),
      address: AddressBox(
        doNm: campingModel.doNm,
        sigunguNm: campingModel.sigunguNm,
        address: campingModel.address,
        isDetail: false,
      ),
    );
  }
}

/// 홈 캠핑장 카드와 로딩 카드가 공유하는 사진·이름·주소 배치.
class MiniCardLayout extends StatelessWidget {
  static const photoAspectRatio = 1.3;
  static const photoRadius = 8.0;

  final Widget image;
  final Widget name;
  final Widget address;
  const MiniCardLayout({
    super.key,
    required this.image,
    required this.name,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: SizedBox(
        width: 250,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            image,
            name,
            Expanded(child: address),
          ],
        ),
      ),
    );
  }
}
