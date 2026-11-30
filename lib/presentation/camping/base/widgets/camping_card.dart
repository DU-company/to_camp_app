import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/base/widgets/address_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/etc_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/features_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/image_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/intro_box.dart';
import 'package:to_camp/presentation/camping/base/widgets/name_box.dart';

class CampingCard extends ConsumerWidget {
  final String id;
  final String thumbUrl;
  final String name;
  final String lineIntro;
  final String intro;
  final String sbrsCl;
  final String posblFcltyCl;
  final String doNm;
  final String sigunguNm;
  final String address;
  final String fire;
  final String pet;
  final String caravan;
  final double lng;
  final double lat;
  final String resveUrl;
  final String tel;
  final String siteBottomCl1; //잔디
  final String siteBottomCl2; //파쇄석
  final String siteBottomCl3; //데크
  final String siteBottomCl4; //자갈
  final String siteBottomCl5; //흙
  final Widget likeButton;
  final bool isDetail;

  const CampingCard({
    super.key,
    required this.id,
    required this.thumbUrl,
    required this.name,
    required this.lineIntro,
    required this.intro,
    required this.sbrsCl,
    required this.posblFcltyCl,
    required this.doNm,
    required this.sigunguNm,
    required this.address,
    required this.fire,
    required this.pet,
    required this.caravan,
    required this.lng,
    required this.lat,
    required this.resveUrl,
    required this.tel,
    required this.siteBottomCl1,
    required this.siteBottomCl2,
    required this.siteBottomCl3,
    required this.siteBottomCl4,
    required this.siteBottomCl5,
    required this.isDetail,
    required this.likeButton,
  });

  factory CampingCard.fromModel({
    required CampingModel model,
    required Widget likeButton,
    bool isDetail = false,
  }) {
    return CampingCard(
      id: model.id,
      thumbUrl: model.thumbUrl,
      name: model.name,
      lineIntro: model.lineIntro,
      intro: model.intro,
      sbrsCl: model.sbrsCl,
      posblFcltyCl: model.posblFcltyCl,
      doNm: model.doNm,
      sigunguNm: model.sigunguNm,
      address: model.address,
      fire: model.fire,
      pet: model.pet,
      caravan: model.caravan,
      lng: model.lng,
      lat: model.lat,
      resveUrl: model.resveUrl,
      tel: model.tel,
      siteBottomCl1: model.siteBottomCl1,
      siteBottomCl2: model.siteBottomCl2,
      siteBottomCl3: model.siteBottomCl3,
      siteBottomCl4: model.siteBottomCl4,
      siteBottomCl5: model.siteBottomCl5,
      likeButton: likeButton,
      isDetail: isDetail,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return _ResponsiveCampingCard(
      imageBox: ImageBox(thumbUrl: thumbUrl, likeButton: likeButton),
      nameBox: NameBox(name: name, theme: theme),
      introBox: IntroBox(
        key: ValueKey(id),
        lineIntro: lineIntro,
        intro: intro,
        theme: theme,
      ),
      featureBox: FeatureBox(
        sbrsCl: sbrsCl,
        posblFcltyCl: posblFcltyCl,
        theme: theme,
      ),
      addressBox: AddressBox(
        doNm: doNm,
        sigunguNm: sigunguNm,
        address: address,
        isDetail: isDetail,
      ),
      etcBox: EtcBox(
        theme: theme,
        pet: pet,
        fire: fire,
        caravan: caravan,
        siteBottomCl1: siteBottomCl1,
        siteBottomCl2: siteBottomCl2,
        siteBottomCl3: siteBottomCl3,
        siteBottomCl4: siteBottomCl4,
        siteBottomCl5: siteBottomCl5,
      ),
      isDetail: isDetail,
    );
  }
}

class _ResponsiveCampingCard extends StatelessWidget {
  final Widget imageBox;
  final Widget nameBox;
  final Widget introBox;
  final Widget featureBox;
  final Widget addressBox;
  final Widget etcBox;
  final bool isDetail;
  const _ResponsiveCampingCard({
    super.key,
    required this.imageBox,
    required this.nameBox,
    required this.introBox,
    required this.featureBox,
    required this.addressBox,
    required this.etcBox,
    required this.isDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: context.layout(
        /// Tablet & Desktop
        _buildHorizontalLayout(),

        /// Mobile
        mobile: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isDetail) imageBox,
            const SizedBox(height: 8),
            nameBox,
            featureBox,
            addressBox,
            etcBox,
            if (isDetail) introBox,
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              nameBox,
              featureBox,
              addressBox,
              etcBox,
              if (isDetail) introBox,
            ],
          ),
        ),
        const SizedBox(width: 16),
        if (!isDetail) Expanded(child: imageBox),
      ],
    );
  }
}
