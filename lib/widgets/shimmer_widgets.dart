import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/constants.dart';

class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: kLightGrey,
      highlightColor: kDarkGrey,
      child: ListTile(
        leading: const CircleAvatar(radius: 30, backgroundColor: kBlack),
        title: Container(
          height: 16,
          width: 150,
          color: kBlack,
        ),
        subtitle: Container(
          height: 12,
          width: 100,
          color: kBlack,
        ),
      ),
    );
  }
}