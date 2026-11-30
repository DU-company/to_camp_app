import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';

/// 지도의 중심을 내 위치로 옮기는 버튼.
class MyLocationButton extends ConsumerWidget {
  const MyLocationButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = ref.watch(themeServiceProvider).color;
    return IconButton.filled(
      tooltip: '내 위치',
      onPressed: onPressed,
      icon: const Icon(PhosphorIconsFill.navigationArrow, size: 21),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(48),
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
