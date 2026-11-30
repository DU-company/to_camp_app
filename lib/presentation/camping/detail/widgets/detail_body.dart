import 'package:flutter/material.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/camping/base/widgets/camping_card.dart';
import 'package:to_camp/presentation/camping/wishlist/widgets/like_button.dart';

class DetailBody extends StatelessWidget {
  final CampingModel campingModel;
  const DetailBody({super.key, required this.campingModel});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          CampingCard.fromModel(
            likeButton: LikeButton(campingModel: campingModel),
            model: campingModel,
            isDetail: true,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
