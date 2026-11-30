import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';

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
