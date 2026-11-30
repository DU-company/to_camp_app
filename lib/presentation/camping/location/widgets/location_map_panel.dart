import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/core/theme/foundation/app_theme.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/presentation/common/widgets/botoom_navi.dart';

/// 넓은 화면에서 지도 왼쪽에 목록이나 캠핑장 상세를 띄우는 패널.
class LocationMapPanel extends ConsumerWidget {
  const LocationMapPanel({
    super.key,
    required this.open,
    required this.onToggle,
    required this.list,
    this.detail,
  });

  final bool open;
  final VoidCallback onToggle;
  final Widget list;
  final Widget? detail;

  static const _horizontalMargin = 12.0;
  static const _verticalMargin = 6.0;
  static double _width(BuildContext context) =>
      (context.width * 0.36).clamp(256.0, 360.0);

  static double rightEdge(BuildContext context) =>
      MediaQuery.paddingOf(context).left + _horizontalMargin + _width(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(themeServiceProvider).color;
    final safe = MediaQuery.paddingOf(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final top = safe.top + _verticalMargin;
    final bottom = safe.bottom + BottomNavi.occupiedHeight + _verticalMargin;
    return Stack(
      children: [
        // 하단 내비게이션 위에 패널을 띄우고 왼쪽으로 밀어 접는다.
        AnimatedPositioned(
          duration: duration,
          curve: Curves.easeOutCubic,
          top: top,
          bottom: bottom,
          left: open
              ? safe.left + _horizontalMargin
              : -_width(context) - _horizontalMargin,
          width: _width(context),
          child: IgnorePointer(
            ignoring: !open,
            child: ExcludeFocus(
              excluding: !open,
              child: ExcludeSemantics(
                excluding: !open,
                child: _surface(colors),
              ),
            ),
          ),
        ),
        // 열린 상태에서는 패널 우측 중앙에, 접힌 상태에서는 지도 왼쪽에 붙인다.
        AnimatedPositioned(
          duration: duration,
          curve: Curves.easeOutCubic,
          // 32dp 손잡이를 패널에 붙이고, 양쪽 8dp는 터치 여유로 둔다.
          left: open ? rightEdge(context) - 8 : safe.left,
          top: open ? top : 0,
          bottom: open ? bottom : 0,
          child: Center(child: _toggleButton(colors)),
        ),
      ],
    );
  }

  Widget _surface(AppColor colors) => Material(
    elevation: 5,
    shadowColor: Colors.black38,
    color: colors.surface,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    // 상세를 보는 동안 목록의 스크롤 위치를 유지한다.
    child: IndexedStack(
      sizing: StackFit.expand,
      index: detail == null ? 0 : 1,
      children: [list, if (detail != null) detail!],
    ),
  );

  Widget _toggleButton(AppColor colors) => IconButton.filled(
    tooltip: open ? '목록 접기' : '목록 펼치기',
    onPressed: onToggle,
    icon: Icon(
      open
          ? PhosphorIconsBold.caretLeft
          : PhosphorIconsBold.caretRight,
      size: 18,
    ),
    style: IconButton.styleFrom(
      fixedSize: Size(open ? 32 : 48, 52),
      minimumSize: Size.zero,
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      foregroundColor: colors.text,
      backgroundColor: colors.surface,
      elevation: 2,
      shadowColor: Colors.black38,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(14),
        ),
      ),
    ),
  );
}
