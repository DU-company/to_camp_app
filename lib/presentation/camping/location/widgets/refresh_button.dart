import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/presentation/camping/location/widgets/map_action_button.dart';

/// 현재 지도 중심을 기준으로 주변 캠핑장을 다시 찾는 버튼.
class LocationRefreshButton extends StatelessWidget {
  final VoidCallback onRefresh;
  const LocationRefreshButton({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: MapActionButton(
          icon: PhosphorIconsBold.arrowClockwise,
          label: '이 지역 재탐색',
          onPressed: onRefresh,
        ),
      ),
    );
  }
}
