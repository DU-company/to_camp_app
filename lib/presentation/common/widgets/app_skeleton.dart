import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';

/// 앱 테마의 로딩 색상을 적용하고 자리표시자를 접근성 탐색에서 제외한다.
class AppSkeleton extends ConsumerWidget {
  const AppSkeleton({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Skeletonizer.zone(
      effect: SoldColorEffect(color: theme.color.hintContainer),
      child: ExcludeSemantics(child: child),
    );
  }
}
