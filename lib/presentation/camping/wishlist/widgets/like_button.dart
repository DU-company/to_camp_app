import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:to_camp/presentation/common/widgets/custom_icon_button.dart';
import 'package:to_camp/core/theme/service/theme_service.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/wishlist/wishlist_view_model.dart';
import 'package:to_camp/presentation/camping/wishlist/utils/wishlist_utils.dart';

class LikeButton extends ConsumerWidget {
  final CampingModel campingModel;
  final double size;
  final double position;
  final bool isDetail;
  final bool compact;
  const LikeButton({
    super.key,
    required this.campingModel,
    this.position = 4,
    this.size = 28,
    this.isDetail = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final button = _Button(
      campingModel: campingModel,
      size: size,
      compact: compact,
    );
    if (isDetail) return button;
    return Positioned(top: position, right: position, child: button);
  }
}

class _Button extends ConsumerWidget {
  final CampingModel campingModel;
  final double size;
  final bool compact;
  const _Button({
    required this.compact,
    required this.campingModel,
    required this.size,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final wishlist = ref.watch(wishlistViewModelProvider);
    final isLiked = WishlistUtils.checkIsLiked(
      wishlist,
      campingModel,
    );

    final icon = isLiked
        ? PhosphorIconsFill.heart
        : PhosphorIcons.heart();
    final color = isLiked ? theme.color.secondary : theme.color.text;
    void toggle() => ref
        .read(wishlistViewModelProvider.notifier)
        .onLikePressed(
          context: context,
          isLiked: isLiked,
          campingModel: campingModel,
        );

    if (compact) {
      return IconButton(
        tooltip: isLiked ? '찜 해제' : '찜 추가',
        onPressed: toggle,
        style: IconButton.styleFrom(
          fixedSize: Size.square(size + 10),
          minimumSize: Size.zero,
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: EdgeInsets.zero,
          backgroundColor: theme.color.surface,
          foregroundColor: color,
        ),
        icon: Icon(icon, size: size),
      );
    }
    return CustomIconButton(
      onTap: toggle,
      size: size,
      backgroundColor: theme.color.surface,
      foregroundColor: color,
      icon: icon,
    );
  }
}
