import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:to_camp/core/const/data.dart';
import 'package:to_camp/core/models/pagination_state.dart';
import 'package:to_camp/core/provider/current_camping_provider.dart';
import 'package:to_camp/core/service/toast_service.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/base/based_list_view_model.dart';
import 'package:to_camp/presentation/camping/base/camping_screen.dart';
import 'package:to_camp/presentation/camping/location/utils/location_utils.dart';
import 'package:to_camp/presentation/camping/location/view_model/location_camping_view_model.dart';
import 'package:to_camp/presentation/camping/location/view_model/location_state.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_card_carousel.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_detail_panel.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_list_panel.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_map_panel.dart';
import 'package:to_camp/presentation/camping/location/widgets/map_icon_button.dart';
import 'package:to_camp/presentation/camping/location/widgets/refresh_button.dart';
import 'package:to_camp/presentation/camping/location/widgets/show_card_button.dart';
import 'package:to_camp/presentation/camping/recent/recent_camping_view_model.dart';
import 'package:to_camp/presentation/camping/wishlist/wishlist_view_model.dart';
import 'package:to_camp/presentation/common/layout/default_layout.dart';
import 'package:to_camp/presentation/common/widgets/botoom_navi.dart';
import 'package:to_camp/presentation/common/widgets/custom_map_view.dart';

/// 주변 캠핑장의 지도 마커와 목록에서 선택한 캠핑장을 함께 보여주는 화면.
class LocationCampingScreen extends ConsumerStatefulWidget {
  final LocationState location;
  final void Function(NaverMapController controller) onTapMyLocation;
  const LocationCampingScreen({
    super.key,
    required this.location,
    required this.onTapMyLocation,
  });

  @override
  ConsumerState<LocationCampingScreen> createState() =>
      _LocationCampingScreenState();
}

class _LocationCampingScreenState
    extends ConsumerState<LocationCampingScreen>
    with AutomaticKeepAliveClientMixin {
  bool showRefresh = false;
  bool showCard = true;
  bool panelOpen = true;
  int interactionRevision = 0;
  int? refreshRevision;
  bool gesturePending = false;
  String? selectedId;
  String? detailId;
  int revealRequest = 0;
  NaverMapController? mapController;
  late final NLatLng initialLatLng;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final location = widget.location;
    // 현재 위치를 받지 못하면 서울 좌표에서 지도를 시작한다.
    initialLatLng = location is LocationSuccess
        ? NLatLng(location.lat, location.lng)
        : const NLatLng(LAT_OF_SEOUL, LNG_OF_SEOUL);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final nearby = ref.watch(locationCampingViewModelProvider);
    final byId = ref.watch(mapCampingsProvider);
    // 홈에서 시작한 조회가 늦게 끝나도 첫 캠핑장을 선택해 카드에 표시한다.
    ref.listen(
      mapCampingsProvider,
      (_, next) => _syncSelection(next),
    );
    final models = byId.values.toList();
    final selected = byId[selectedId] ?? models.firstOrNull;
    final safe = MediaQuery.paddingOf(context);
    final bottom = safe.bottom + BottomNavi.occupiedHeight;
    final loading =
        nearby is PaginationLoading ||
        nearby is PaginationFetchingMore;
    final showSearchButton =
        showRefresh ||
        (_usesPanel && !panelOpen) ||
        nearby is PaginationError ||
        nearby is PaginationFetchingError ||
        (nearby is PaginationSuccess<CampingModel> &&
            nearby.items.isEmpty);
    final detail = byId[detailId];
    final theme = Theme.of(context);
    final quietPress = ButtonStyle(
      splashFactory: NoSplash.splashFactory,
      animationDuration: Duration.zero,
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? Colors.transparent
            : null,
      ),
    );
    return DefaultLayout(
      child: Theme(
        data: theme.copyWith(
          splashFactory: NoSplash.splashFactory,
          textButtonTheme: TextButtonThemeData(
            style:
                theme.textButtonTheme.style?.merge(quietPress) ??
                quietPress,
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style:
                theme.outlinedButtonTheme.style?.merge(quietPress) ??
                quietPress,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildMap(models, byId, selected),
            // 지도 위에 표시하는 조회 상태와 재탐색 버튼
            if (loading)
              Positioned(
                top: safe.top,
                left: 0,
                right: 0,
                child: const _MapLoadingIndicator(),
              ),
            if (showSearchButton && !loading)
              Padding(
                padding: EdgeInsets.only(
                  top: context.layout(52.0, mobile: 0.0),
                  left: _usesPanel && panelOpen
                      ? LocationMapPanel.rightEdge(context)
                      : 0,
                ),
                child: LocationRefreshButton(onRefresh: _refresh),
              ),
            // 넓은 화면의 목록·상세 패널
            if (_usesPanel)
              _buildPanel(models, selected?.id, detail, nearby),
            // 하단의 내 위치 버튼과 모바일 카드
            if (_usesPanel || selected == null)
              Positioned(
                right: 12 + safe.right,
                bottom: bottom + 8,
                child: MapIconButton.myLocation(
                  onPressed: _myLocation,
                ),
              )
            else
              _mobileControls(models, selected, bottom),
          ],
        ),
      ),
    );
  }

  bool get _usesPanel => context.layout(true, mobile: false);

  Widget _buildPanel(
    List<CampingModel> models,
    String? selection,
    CampingModel? detail,
    PaginationState nearby,
  ) => LocationMapPanel(
    key: const ValueKey('camping-panel'),
    open: panelOpen,
    onToggle: _togglePanel,
    list: LocationListPanel(
      models: models,
      selectedId: selection,
      revealRequest: revealRequest,
      emptyMessage: switch (nearby) {
        PaginationError(:final message) => message,
        PaginationFetchingError<CampingModel>(:final message) =>
          message,
        PaginationLoading() => '캠핑장을 찾고 있어요',
        _ => '근처 캠핑장을 찾을 수 없어요',
      },
      onSelect: _select,
      onOpenDetail: _openPanelDetail,
    ),
    detail: detail == null
        ? null
        : LocationDetailPanel(
            key: ValueKey(detail.id),
            model: detail,
            onBack: () => setState(() => detailId = null),
          ),
  );

  Widget _buildMap(
    List<CampingModel> models,
    Map<String, CampingModel> byId,
    CampingModel? selected,
  ) {
    return CustomMapView(
      forceGesture: true,
      logoTopInset: MediaQuery.paddingOf(context).top,
      logoAlign: context.layout(
        NLogoAlign.rightTop,
        mobile: NLogoAlign.leftTop,
      ),
      initialCameraPosition: NCameraPosition(
        target: initialLatLng,
        zoom: 12,
      ),
      selectedId: selected?.id,
      infoText: selected == null
          ? null
          : [
              selected.name,
              selected.address,
            ].where((part) => part.isNotEmpty).join('\n'),
      markers: LocationUtils.createMarkers(
        totalModels: models,
        wishlist: ref.watch(wishlistViewModelProvider),
        selectedId: selected?.id,
      ),
      onMarkerTap: (id) {
        final model = byId[id];
        if (model != null) _select(model);
      },
      onMapCreated: (controller) {
        mapController = controller;
        if (selected != null) {
          setState(() => selectedId = selected.id);
          _moveTo(selected);
        }
      },
      onMapGestureStarted: _onMapGestureStarted,
      onCameraMove: (position) =>
          ref.read(cameraPositionProvider.notifier).state = position,
      onCameraIdle: _onCameraIdle,
    );
  }

  void _syncSelection(Map<String, CampingModel> next) {
    if (!next.containsKey(selectedId)) {
      final first = next.values.firstOrNull;
      setState(() {
        selectedId = first?.id;
        detailId = null;
      });
      if (first != null &&
          (refreshRevision == null || !_usesPanel || panelOpen) &&
          (refreshRevision ?? 0) == interactionRevision) {
        _moveTo(first);
      }
    }
  }

  void _togglePanel() => setState(() {
    interactionRevision++;
    panelOpen = !panelOpen;
  });

  void _onMapGestureStarted() {
    gesturePending = true;
    interactionRevision++;
  }

  void _onCameraIdle() {
    if (gesturePending) {
      gesturePending = false;
      setState(() => showRefresh = true);
    } else if (!_usesPanel &&
        refreshRevision == null &&
        !showRefresh) {
      setState(() => showRefresh = true);
    }
  }

  Widget _mobileControls(
    List<CampingModel> models,
    CampingModel selected,
    double bottom,
  ) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedPadding(
        duration: duration,
        curve: Curves.easeOutCubic,
        // 접힌 상태에서는 카드 간격 4dp와 버튼의 투명 터치 여백 4dp를 보정한다.
        padding: EdgeInsets.only(
          bottom: showCard ? bottom : bottom - 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Show Card / List Button
            ShowCardButton(
              showCard: showCard,
              // 목록은 카드의 접힘 상태와 관계없이 같은 화면을 연다.
              onToggle: () => setState(() {
                interactionRevision++;
                showCard = !showCard;
              }),
              onOpenList: () => _openList(models),
              onTapMyLocation: _myLocation,
            ),
            const SizedBox(height: 4),

            /// CampingCard
            Flexible(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: showCard ? 1.0 : 0.0),
                duration: duration,
                curve: Curves.easeOutCubic,
                builder: (context, fraction, child) {
                  if (fraction == 0) return const SizedBox.shrink();
                  return ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: fraction,
                      child: child,
                    ),
                  );
                },
                child: IgnorePointer(
                  ignoring: !showCard,
                  child: ExcludeFocus(
                    excluding: !showCard,
                    child: ExcludeSemantics(
                      excluding: !showCard,
                      child: LocationCardCarousel(
                        models: models,
                        selectedIndex: models.indexOf(selected),
                        onSelect: _select,
                        onOpen: _openDetail,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _moveTo(CampingModel model) {
    final update = NCameraUpdate.withParams(
      target: NLatLng(model.lat, model.lng),
    );
    if (_usesPanel && panelOpen) {
      // 펼친 패널을 제외한 지도 영역의 가운데에 마커를 맞춘다.
      final covered = LocationMapPanel.rightEdge(context);
      update.setPivot(
        NPoint(0.5 + covered / (2 * context.width), 0.5),
      );
    }
    mapController?.updateCamera(update);
  }

  void _select(CampingModel model, {bool showDetail = false}) {
    setState(() {
      interactionRevision++;
      gesturePending = false;
      selectedId = model.id;
      detailId = showDetail ? model.id : null;
      if (_usesPanel) {
        panelOpen = true;
        revealRequest++;
      } else {
        showCard = true;
      }
    });
    _moveTo(model);
  }

  void _myLocation() {
    final controller = mapController;
    if (controller == null) return;
    if (widget.location is LocationSuccess) {
      interactionRevision++;
      setState(() {
        gesturePending = false;
        showRefresh = true;
        if (!_usesPanel) showCard = false;
      });
    }
    widget.onTapMyLocation(controller);
  }

  void _openPanelDetail(CampingModel model) {
    ref.read(selectedCampingProvider.notifier).state = model;
    _select(model, showDetail: true);
    ref
        .read(recentCampingViewModelProvider.notifier)
        .addRecentCamping(model);
  }

  void _openDetail(CampingModel model) => ref
      .read(basedListViewModelProvider.notifier)
      .onCampingCardTap(context, model);

  void _openList(List<CampingModel> models) => context.pushNamed(
    CampingScreen.routeName,
    extra: models,
    pathParameters: {'title': '이 지역 캠핑장'},
  );

  Future<void> _refresh() async {
    final controller = mapController;
    if (refreshRevision != null || controller == null) return;
    refreshRevision = interactionRevision;
    try {
      final position = await controller.getCameraPosition();
      if (!mounted) return;
      ref.read(cameraPositionProvider.notifier).state = position;
      await ref
          .read(locationCampingViewModelProvider.notifier)
          .paginate(isReFetch: true);
      if (!mounted) return;
      final state = ref.read(locationCampingViewModelProvider);
      if (state is PaginationFetchingError<CampingModel>) {
        ToastService.show(text: state.message, isError: true);
      } else if (state is PaginationError) {
        ToastService.show(text: state.message, isError: true);
      } else if (state is PaginationSuccess<CampingModel>) {
        if (state.items.isEmpty) {
          ToastService.show(text: '근처 캠핑장을 찾을 수 없어요', isError: true);
        } else if (refreshRevision == interactionRevision) {
          if (_usesPanel && !panelOpen) {
            // 재탐색 결과는 조회한 지도 중심에서 가까운 순서다.
            setState(() => showRefresh = false);
            _select(state.items.first);
            return;
          }
          showCard = true;
        }
      }
      if (refreshRevision == interactionRevision) {
        setState(() => showRefresh = false);
      }
    } finally {
      refreshRevision = null;
    }
  }
}

/// 지도를 조작하는 동안에도 주변 캠핑장 조회 상태를 보여주는 표시줄.
class _MapLoadingIndicator extends ConsumerWidget {
  const _MapLoadingIndicator();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(themeServiceProvider).color;
    return IgnorePointer(
      child: LinearProgressIndicator(
        minHeight: 3,
        color: colors.primary,
        backgroundColor: colors.surface,
        semanticsLabel: '주변 캠핑장 조회 중',
      ),
    );
  }
}
