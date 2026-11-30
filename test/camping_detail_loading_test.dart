import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_camp/core/provider/current_camping_provider.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/detail/widgets/camping_detail_loading_view.dart';
import 'package:to_camp/presentation/image/widgets/base_network_image.dart';

void main() {
  testWidgets('상세를 기다리는 동안 같은 ID의 사진과 이름만 표시한다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final selected = CampingModel(
      id: 'garden',
      name: '정원 캠핑장',
      thumbUrl: 'https://example.invalid/garden.jpg',
      doNm: '강원',
      sigunguNm: '평창',
      address: '솔길 12',
      lineIntro: '',
      intro: '',
      sbrsCl: '',
      posblFcltyCl: '',
      fire: '',
      pet: '',
      caravan: '',
      lng: 0,
      lat: 0,
      resveUrl: '',
      homepage: '',
      tel: '',
      siteBottomCl1: '',
      siteBottomCl2: '',
      siteBottomCl3: '',
      siteBottomCl4: '',
      siteBottomCl5: '',
    );
    final imageKey = CachedNetworkImageProvider(selected.thumbUrl);
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.putIfAbsent(
      imageKey,
      () =>
          OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
    );
    addTearDown(() => imageCache.evict(imageKey));

    Future<void> open(String id) => tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedCampingProvider.overrideWith((ref) => selected),
        ],
        child: MaterialApp(
          home: Scaffold(body: CampingDetailLoadingView(id: id)),
        ),
      ),
    );

    await open(selected.id);
    expect(
      tester
          .widget<BaseNetworkImage>(find.byType(BaseNetworkImage))
          .imgUrl,
      selected.thumbUrl,
    );
    expect(find.text(selected.name), findsOneWidget);

    await open('forest');
    expect(find.byType(BaseNetworkImage), findsNothing);
    expect(find.text(selected.name), findsNothing);
  });
}
