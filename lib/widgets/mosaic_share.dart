import 'package:flutter/material.dart';

class MosaicShare extends StatelessWidget {
  final List<int> resolvedGroups;
  const MosaicShare({super.key, required this.resolvedGroups});

  @override
  Widget build(BuildContext context) {
    // Placeholder mosaic of 4x4 squares
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
        itemCount: 16,
        itemBuilder: (_, i) {
          final color = Colors.grey.shade300;
          return Container(margin: const EdgeInsets.all(2), color: color);
        },
      ),
    );
  }
}


