import 'package:to_camp/presentation/camping/location/widgets/map_action_button.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/presentation/camping/location/widgets/map_icon_button.dart';

/// 모바일 지도에서 카드 접기·펼치기, 목록 열기, 내 위치 이동을 제공한다.
class ShowCardButton extends StatelessWidget {
  final bool showCard;
  final VoidCallback onToggle;
  final VoidCallback onOpenList;
  final VoidCallback onTapMyLocation;
  const ShowCardButton({
    super.key,
    required this.showCard,
    required this.onToggle,
    required this.onOpenList,
    required this.onTapMyLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: MapIconButton(
                icon: showCard
                    ? PhosphorIconsFill.caretDown
                    : PhosphorIconsFill.caretUp,
                tooltip: showCard ? '접기' : '펼치기',
                onPressed: onToggle,
              ),
            ),
          ),
          MapActionButton(
            icon: PhosphorIconsBold.list,
            label: '목록',
            onPressed: onOpenList,
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: MapIconButton.myLocation(
                onPressed: onTapMyLocation,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
