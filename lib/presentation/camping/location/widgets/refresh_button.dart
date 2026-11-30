import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';

/// 현재 지도 중심을 기준으로 주변 캠핑장을 다시 찾는 버튼.
class LocationRefreshButton extends ConsumerWidget {
  final VoidCallback onRefresh;
  const LocationRefreshButton({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: TextButton.icon(
          onPressed: onRefresh,
          icon: Icon(
            PhosphorIconsBold.arrowClockwise,
            size: 16,
            color: theme.color.primary,
          ),
          label: const Text('이 지역 재탐색'),
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            backgroundColor: theme.color.surface,
            foregroundColor: theme.color.text,
            textStyle: theme.typo.body1.copyWith(
              fontWeight: theme.typo.semiBold,
            ),
            side: BorderSide(color: theme.color.inactiveContainer),
            shape: const StadiumBorder(),
            elevation: 1,
            shadowColor: Colors.black26,
          ),
        ),
      ),
    );
  }
}
