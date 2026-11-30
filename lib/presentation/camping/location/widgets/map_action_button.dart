import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:to_camp/core/theme/res/layout.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';

/// 지도 위에서 아이콘과 라벨을 함께 표시하는 작업 버튼.
class MapActionButton extends ConsumerWidget {
  const MapActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: theme.color.primary),
      label: Text(label),
      style: TextButton.styleFrom(
        minimumSize: Size(80, context.layout(36.0, mobile: 40.0)),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        backgroundColor: theme.color.surface,
        foregroundColor: theme.color.text,
        textStyle: theme.typo.body1.copyWith(
          fontWeight: theme.typo.regular,
        ),
        side: BorderSide(color: theme.color.inactiveContainer),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 1,
        shadowColor: Colors.black26,
      ),
    );
  }
}
