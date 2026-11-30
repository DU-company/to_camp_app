import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:to_camp/presentation/common/widgets/app_skeleton.dart';
import 'package:to_camp/presentation/common/widgets/error_message_widget.dart';

class BaseNetworkImage extends StatelessWidget {
  final String imgUrl;
  final BoxFit fit;
  final double height;
  final int? memSize;
  const BaseNetworkImage({
    super.key,
    required this.imgUrl,
    this.fit = BoxFit.cover,
    this.height = 250,
    this.memSize,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imgUrl,
      fit: fit,
      width: double.infinity,
      height: height,
      memCacheHeight: memSize, // 메모리 과부하 방지
      memCacheWidth: memSize,
      fadeInDuration: const Duration(milliseconds: 100),
      placeholder: (context, url) => const AppSkeleton(child: Bone()),
      errorWidget: (context, url, error) {
        return const ErrorMessageWidget(
          message: 'NO_IMAGE',
          onTap: null,
        );
      },
    );
  }
}
