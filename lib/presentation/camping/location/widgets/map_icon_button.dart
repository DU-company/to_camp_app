import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';

/// 지도 위에서 48dp 터치 영역을 제공하는 아이콘 버튼.
class MapIconButton extends ConsumerWidget {
  const MapIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  const MapIconButton.myLocation({super.key, required this.onPressed})
    : icon = PhosphorIconsFill.navigationArrow,
      tooltip = '내 위치';

  final IconData icon;
  final String tooltip;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = ref.watch(themeServiceProvider).color;
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        fixedSize: Size.square(context.layout(48.0, mobile: 40.0)),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: color.surface,
        foregroundColor: color.primary,
        elevation: 2,
        shadowColor: Colors.black38,
        side: BorderSide(color: color.inactiveContainer),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
