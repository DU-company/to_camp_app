import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:to_camp/core/theme/foundation/app_theme.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/location/widgets/location_camping_card.dart';

/// 지도에서 선택한 캠핑장의 행을 강조하고 해당 위치로 스크롤하는 목록.
class LocationListPanel extends ConsumerStatefulWidget {
  const LocationListPanel({
    super.key,
    required this.models,
    required this.selectedId,
    required this.revealRequest,
    required this.onSelect,
    required this.onOpenDetail,
    this.emptyMessage = '근처 캠핑장을 찾을 수 없어요',
  });

  final List<CampingModel> models;
  final String? selectedId;
  final int revealRequest;
  final ValueChanged<CampingModel> onSelect;
  final ValueChanged<CampingModel> onOpenDetail;
  final String emptyMessage;

  @override
  ConsumerState<LocationListPanel> createState() =>
      _LocationListPanelState();
}

class _LocationListPanelState
    extends ConsumerState<LocationListPanel> {
  static const _listPadding = EdgeInsets.symmetric(horizontal: 8);
  static const _rowPadding = EdgeInsets.symmetric(vertical: 4);
  final _scroll = ScrollController(keepScrollOffset: false);
  ({
    String? id,
    int index,
    int request,
    double extent,
    double selectedExtent,
    double viewport,
  })?
  _lastReveal;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _revealSelection(
    int index,
    double extent,
    double selectedExtent,
    double viewport,
  ) {
    final reveal = (
      id: widget.selectedId,
      index: index,
      request: widget.revealRequest,
      extent: extent,
      selectedExtent: selectedExtent,
      viewport: viewport,
    );
    if (reveal == _lastReveal && _scroll.hasClients) return;
    _lastReveal = reveal;
    if (index < 0) return;

    // 레이아웃이 끝나면 선택한 행이 보이는 데 필요한 만큼만 스크롤한다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || reveal != _lastReveal || !_scroll.hasClients) {
        return;
      }
      final position = _scroll.position;
      final top = index * extent;
      final bottom = top + selectedExtent;
      final offset = position.pixels
          .clamp(math.min(top, bottom - viewport), top)
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (offset != position.pixels) {
        _scroll.jumpTo(offset.toDouble());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    // 조회 결과에 따라 캠핑장 목록이나 안내 문구를 표시한다.
    if (widget.models.isEmpty) {
      return Center(
        child: Text(
          widget.emptyMessage,
          textAlign: TextAlign.center,
          style: theme.typo.subtitle1,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildList(context, constraints, theme),
    );
  }

  Widget _buildList(
    BuildContext context,
    BoxConstraints constraints,
    AppTheme theme,
  ) {
    final index = widget.models.indexWhere(
      (model) => model.id == widget.selectedId,
    );
    final heights = LocationCampingCard.listCardHeights(
      context,
      constraints.maxWidth - _listPadding.horizontal,
      theme.typo,
      index < 0 ? null : widget.models[index],
    );
    final extent = heights.normal + _rowPadding.vertical;
    final selectedExtent = heights.selected + _rowPadding.vertical;
    _revealSelection(
      index,
      extent,
      selectedExtent,
      constraints.maxHeight,
    );
    return ListView.builder(
      controller: _scroll,
      itemCount: widget.models.length,
      itemExtentBuilder: (index, _) {
        if (index >= widget.models.length) return null;
        return widget.models[index].id == widget.selectedId
            ? selectedExtent
            : extent;
      },
      padding: _listPadding,
      itemBuilder: (context, index) => _buildRow(index, theme),
    );
  }

  Widget _buildRow(int index, AppTheme theme) {
    final model = widget.models[index];
    final selected = model.id == widget.selectedId;
    return Padding(
      key: ValueKey(model.id),
      padding: _rowPadding,
      child: Material(
        color: selected
            ? Color.alphaBlend(
                theme.color.primary.withValues(alpha: 0.055),
                theme.color.surface,
              )
            : theme.color.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected
                ? theme.color.primary
                : theme.color.inactiveContainer,
            width: selected ? 1.25 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          selected: selected,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            onTap: () => widget.onSelect(model),
            child: LocationCampingCard(
              model: model,
              onOpenDetail: selected
                  ? () => widget.onOpenDetail(model)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
