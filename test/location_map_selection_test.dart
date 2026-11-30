import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_camp/core/models/pagination_state.dart';
import 'package:to_camp/data/models/camping_detail_model.dart';
import 'package:to_camp/presentation/camping/detail/view_model/camping_detail_state.dart';
import 'package:to_camp/presentation/camping/detail/view_model/camping_detail_view_model.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_detail_panel.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_list_panel.dart';
import 'package:to_camp/presentation/camping/recent/recent_camping_view_model.dart';
import 'package:to_camp/presentation/common/layout/default_layout.dart';
import 'package:to_camp/presentation/common/widgets/botoom_navi.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/data/models/like_category_model.dart';
import 'package:to_camp/presentation/camping/location/screen/location_camping_screen.dart';
import 'package:to_camp/presentation/camping/location/view_model/location_camping_view_model.dart';
import 'package:to_camp/presentation/camping/location/view_model/location_state.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_card_carousel.dart';
import 'package:to_camp/presentation/camping/wishlist/wishlist_view_model.dart';
import 'package:to_camp/presentation/common/widgets/custom_map_view.dart';

CampingModel _camp(int number) => CampingModel(
  id: 'camp-$number',
  name: '캠핑장 $number',
  thumbUrl: '',
  doNm: '강원',
  sigunguNm: '평창군',
  address: '평창군 $number',
  lat: 37 + number / 100,
  lng: 127 + number / 100,
  lineIntro: '숲속에 있는 캠핑장',
  intro: '',
  sbrsCl: '전기,온수',
  posblFcltyCl: '',
  fire: '',
  pet: '',
  caravan: '',
  resveUrl: '',
  homepage: '',
  tel: '',
  siteBottomCl1: '',
  siteBottomCl2: '',
  siteBottomCl3: '',
  siteBottomCl4: '',
  siteBottomCl5: '',
);

class _Details extends CampingDetailViewModel {
  _Details(this.camp) : super(camp.id);
  final CampingModel camp;

  @override
  CampingDetailState build() => CampingDetailSuccess(
    CampingDetailModel(campingModel: camp, imgUrls: const []),
  );
}

class _Recent extends RecentCampingViewModel {
  @override
  List<CampingModel> build() => [];
  @override
  Future<void> addRecentCamping(CampingModel model) async =>
      state = [model, ...state];
}

class _Nearby extends LocationCampingViewModel {
  void publish(PaginationState value) => state = value;

  @override
  PaginationState build() => PaginationSuccess<CampingModel>(
    items: List.generate(30, _camp),
    hasMore: false,
  );
}

class _RefreshNearby extends _Nearby {
  final result = Completer<List<CampingModel>>();

  @override
  Future<void> paginate({bool isReFetch = false}) async {
    final current = state as PaginationSuccess<CampingModel>;
    publish(
      PaginationFetchingMore(items: current.items, hasMore: false),
    );
    publish(
      PaginationSuccess(items: await result.future, hasMore: false),
    );
  }
}

class _Wishlist extends WishlistViewModel {
  @override
  List<LikeCategoryModel> build() => [
    LikeCategoryModel(
      id: 1,
      name: '주말',
      items: [_camp(0), _camp(30)],
    ),
  ];
}

class _Camera extends Fake implements NaverMapController {
  final moves = <Completer<bool>>[];

  @override
  Future<NCameraPosition> getCameraPosition() async =>
      const NCameraPosition(target: NLatLng(37.02, 127.02), zoom: 12);

  @override
  Future<bool> updateCamera(NCameraUpdate update) {
    final move = Completer<bool>();
    moves.add(move);
    return move.future;
  }
}

Future<void> _showMap(WidgetTester tester, _Nearby nearby) async {
  dotenv.testLoad(fileInput: 'TEST_MODE=local');
  SharedPreferences.setMockInitialValues({});
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(600, 800);
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        locationCampingViewModelProvider.overrideWith(() => nearby),
        wishlistViewModelProvider.overrideWith(_Wishlist.new),
        recentCampingViewModelProvider.overrideWith(_Recent.new),
        campingDetailViewModelProvider(
          'camp-1',
        ).overrideWith(() => _Details(_camp(1))),
      ],
      child: MaterialApp(
        home: DefaultLayout(
          bottomNavigationBar: BottomNavi(
            currentIndex: 2,
            onTap: (_) {},
          ),
          child: LocationCampingScreen(
            location: LocationSuccess(lat: 37, lng: 127),
            onTapMyLocation: (_) {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('모바일은 드래그 후에도 카드를 유지하고 접힌 상태에서도 지도 버튼을 표시한다', (
    tester,
  ) async {
    await _showMap(tester, _Nearby());
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    final map = tester.widget<CustomMapView>(
      find.byType(CustomMapView),
    );
    expect(find.byType(LocationCardCarousel), findsOneWidget);
    map.onMapGestureStarted!();
    map.onCameraIdle!();
    await tester.pumpAndSettle();
    expect(find.byType(LocationCardCarousel), findsOneWidget);
    final openY = tester.getCenter(find.text('목록')).dy;
    await tester.tap(find.byTooltip('접기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    final midwayY = tester.getCenter(find.text('목록')).dy;
    await tester.pumpAndSettle();
    expect(midwayY, greaterThan(openY));
    expect(midwayY, lessThan(tester.getCenter(find.text('목록')).dy));
    expect(find.text('목록').hitTestable(), findsOneWidget);
    expect(find.byTooltip('내 위치').hitTestable(), findsOneWidget);
    expect(find.byType(LocationCardCarousel), findsNothing);
    await tester.tap(find.byTooltip('펼치기'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationCardCarousel), findsOneWidget);
    await tester.tap(find.byTooltip('접기'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationCardCarousel), findsNothing);
    map.onMarkerTap!('camp-2');
    await tester.pumpAndSettle();
    expect(find.text('캠핑장 2').hitTestable(), findsOneWidget);
  });
  testWidgets('마커를 연속으로 선택하면 마지막 행이 보이고 화면 폭 변경 후에도 선택이 유지된다', (
    tester,
  ) async {
    await _showMap(tester, _Nearby());
    CustomMapView map() =>
        tester.widget<CustomMapView>(find.byType(CustomMapView));
    final camera = _Camera();
    map().onMapCreated!(camera);
    for (final move in camera.moves) {
      move.complete(false);
    }
    camera.moves.clear();
    await tester.pumpAndSettle();

    expect(map().markers.map((marker) => marker.info.id), [
      for (var i = 0; i <= 30; i++) 'camp-$i',
    ]);
    expect(find.byTooltip('목록 접기').hitTestable(), findsOneWidget);
    final listPanel = find.byType(LocationListPanel);
    final panelBounds = tester.getRect(listPanel);
    expect(panelBounds.left, 12);
    expect(panelBounds.top, 24 + 6);
    expect(panelBounds.bottom, 800 - 20 - 94);
    final nav = find
        .descendant(
          of: find.byType(BottomNavi),
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getTopLeft(nav).dy - panelBounds.bottom, 6);

    final openMap = tester.getRect(find.byType(CustomMapView));
    expect(openMap, const Rect.fromLTWH(0, 0, 600, 800));
    map().onCameraIdle!();
    await tester.pumpAndSettle();
    expect(find.byTooltip('목록 펼치기'), findsNothing);
    map().onMapGestureStarted!();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(CustomMapView)), openMap);
    map().onCameraIdle!();
    await tester.pump();
    expect(find.text('캠핑장 0').hitTestable(), findsOneWidget);
    final collapse = tester.getRect(find.byTooltip('목록 접기'));
    expect(collapse.width, 32);
    expect(collapse.left, panelBounds.right);
    expect(find.text('이 지역 캠핑장'), findsNothing);
    expect(collapse.center.dy, panelBounds.center.dy);
    // 손잡이 밖의 투명한 터치 여유도 접기 버튼에 속한다.
    await tester.tapAt(collapse.centerRight + const Offset(4, 0));
    await tester.pump();
    expect(find.text('캠핑장 0').hitTestable(), findsNothing);
    await tester.pump(const Duration(milliseconds: 110));
    final halfway = tester.getTopLeft(listPanel).dx;
    expect(halfway, lessThan(panelBounds.left));
    expect(halfway, greaterThan(-panelBounds.width));
    expect(tester.getRect(find.byType(CustomMapView)), openMap);
    await tester.pumpAndSettle();
    expect(find.text('캠핑장 0').hitTestable(), findsNothing);
    expect(find.byTooltip('목록 펼치기').hitTestable(), findsOneWidget);

    final fullMap = tester.getRect(find.byType(CustomMapView));
    final reopen = tester.getCenter(find.byTooltip('목록 펼치기'));
    expect(fullMap, openMap);
    expect(reopen.dx, lessThan(60));
    expect(reopen.dy, closeTo(fullMap.center.dy, 1));
    map().onMapGestureStarted!();
    await tester.tap(find.byTooltip('목록 펼치기'));
    map().onCameraIdle!();
    await tester.pumpAndSettle();
    expect(find.text('캠핑장 0').hitTestable(), findsOneWidget);

    map().onMapGestureStarted!();
    map().onMarkerTap!('camp-12');
    map().onMarkerTap!('camp-30');
    map().onCameraIdle!();
    expect(camera.moves, hasLength(2));
    for (final move in camera.moves.reversed) {
      move.complete(false);
    }
    await tester.pumpAndSettle();
    expect(map().selectedId, 'camp-30');
    expect(find.text('캠핑장 30').hitTestable(), findsOneWidget);

    tester.view.physicalSize = const Size(599, 800);
    await tester.pumpAndSettle();
    final carousel = tester.widget<LocationCardCarousel>(
      find.byType(LocationCardCarousel),
    );
    expect(carousel.models[carousel.selectedIndex].id, 'camp-30');

    tester.view.physicalSize = const Size(1000, 700);
    await tester.pumpAndSettle();
    expect(map().selectedId, 'camp-30');
    expect(find.text('캠핑장 30').hitTestable(), findsOneWidget);
  });
  testWidgets('주변 캠핑장을 조회하거나 재검색하는 동안 지도가 터치를 받는다', (tester) async {
    final nearby = _Nearby();
    await _showMap(tester, nearby);
    final map = find.byType(CustomMapView);
    await tester.pumpAndSettle();
    expect(map.hitTestable(), findsOneWidget);
    for (final pending in [
      PaginationLoading(),
      PaginationFetchingMore<CampingModel>(
        items: [_camp(0)],
        hasMore: false,
      ),
    ]) {
      nearby.publish(pending);
      await tester.pump();
      expect(map.hitTestable(), findsOneWidget);
    }
    expect(tester.widget<CustomMapView>(map).forceGesture, isTrue);
  });

  testWidgets('자세히는 지도 위 패널만 전환하고 목록으로 돌아온 뒤에도 선택이 유지된다', (
    tester,
  ) async {
    await _showMap(tester, _Nearby());
    await tester.pumpAndSettle();
    final map = find.byType(CustomMapView);
    final mapState = tester.state(map);
    final bounds = tester.getRect(find.byType(LocationListPanel));
    final row = find.byKey(const ValueKey('camp-1'));
    final compactHeight = tester.getSize(row).height;
    expect(
      find.descendant(of: row, matching: find.text('자세히')),
      findsNothing,
    );
    await tester.tap(find.text('캠핑장 1'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(row).height,
      lessThanOrEqualTo(compactHeight + 24),
    );
    final link = tester.getRect(find.text('자세히'));
    final photo = tester.getRect(
      find.descendant(of: row, matching: find.byType(Image)).first,
    );
    expect(photo.top, tester.getTopLeft(find.text('캠핑장 1')).dy);
    expect(link.right, lessThan(photo.left));
    final button = tester.getRect(
      find.ancestor(
        of: find.text('자세히'),
        matching: find.byType(TextButton),
      ),
    );
    expect(
      button.height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
    expect(link.bottom, closeTo(button.bottom, 1));
    expect(tester.getRect(row).bottom - link.bottom, closeTo(14, 1));
    expect(find.text('자세히'), findsOneWidget);
    await tester.tap(
      find.descendant(of: row, matching: find.text('자세히')),
    );
    await tester.pumpAndSettle();

    final detail = find.byType(LocationDetailPanel);
    expect(
      tester.widget<LocationDetailPanel>(detail).model.id,
      'camp-1',
    );
    expect(tester.getRect(detail), bounds);
    expect(bounds.width, 256);
    expect(find.text('숲속에 있는 캠핑장').hitTestable(), findsOneWidget);
    final booking = tester.getRect(find.text('예약 사이트'));
    expect(bounds.contains(booking.bottomRight), isTrue);
    expect(tester.widget<CustomMapView>(map).selectedId, 'camp-1');
    final context = tester.element(detail);
    expect(Navigator.of(context).canPop(), isFalse);
    expect(
      ProviderScope.containerOf(
        context,
      ).read(recentCampingViewModelProvider).single.id,
      'camp-1',
    );
    await tester.tap(find.byTooltip('목록으로'));
    await tester.pumpAndSettle();

    expect(find.byType(LocationListPanel), findsOneWidget);
    expect(find.text('캠핑장 1').hitTestable(), findsOneWidget);
    expect(tester.widget<CustomMapView>(map).selectedId, 'camp-1');
    expect(tester.state(map), same(mapState));
  });

  testWidgets('접힌 패널에서 재탐색하면 새 결과의 첫 캠핑장을 선택하고 패널을 펼친다', (
    tester,
  ) async {
    final nearby = _RefreshNearby();
    await _showMap(tester, nearby);
    CustomMapView map() =>
        tester.widget<CustomMapView>(find.byType(CustomMapView));
    final camera = _Camera();
    map().onMapCreated!(camera);
    map().onMarkerTap!('camp-1');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('목록 접기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이 지역 재탐색'));
    await tester.pump();
    expect(find.byTooltip('목록 펼치기'), findsOneWidget);
    // 기존 선택도 결과에 남아 있지만 조회 중심에 더 가까운 2번이 첫 번째다.
    nearby.result.complete([_camp(2), _camp(1)]);
    await tester.pumpAndSettle();
    expect(find.byTooltip('목록 접기').hitTestable(), findsOneWidget);
    expect(map().selectedId, 'camp-2');
    expect(
      find
          .descendant(
            of: find.byKey(const ValueKey('camp-2')),
            matching: find.text('자세히'),
          )
          .hitTestable(),
      findsOneWidget,
    );
    expect(find.text('이 지역 재탐색'), findsNothing);
  });

  testWidgets('동작 줄이기 설정에서는 지도 패널을 즉시 접고 펼친다', (tester) async {
    final dispatcher = tester.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    await _showMap(tester, _Nearby());
    await tester.pumpAndSettle();
    final panel = find.byType(LocationListPanel);
    await tester.tap(find.byTooltip('목록 접기'));
    await tester.pump();
    await tester.pump();
    expect(tester.getRect(panel).right, lessThanOrEqualTo(0));
    await tester.tap(find.byTooltip('목록 펼치기'));
    await tester.pump();
    await tester.pump();
    expect(tester.getRect(panel).left, 12);
    expect(find.text('캠핑장 0').hitTestable(), findsOneWidget);
  });
}
