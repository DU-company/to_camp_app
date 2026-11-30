import 'package:flutter/material.dart';
import 'package:to_camp/core/const/data.dart';
import 'package:to_camp/core/theme/res/layout.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: context.layout(160, tablet: 200, desktop: 240),
      flexibleSpace: FlexibleSpaceBar(
        background: Image.asset(
          CAMPING_BANNER,
          alignment: AlignmentGeometry.bottomLeft,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
