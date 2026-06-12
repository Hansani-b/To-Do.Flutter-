import 'package:flutter/material.dart';
import '../theme.dart';

class HeatmapWidget extends StatelessWidget {
  const HeatmapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Simple 7x6 contributions style grid
    return LayoutBuilder(builder: (context, constraints) {
      final cellSize = 18.0;
      final rows = 6;
      final cols = 7;
      return Wrap(spacing: 6, runSpacing: 6, children: List.generate(rows * cols, (i) {
        final intensity = (i % 4) / 4.0;
        final color = intensity == 0 ? Colors.grey.shade200 : kPrimary.withOpacity(0.35 + intensity * 0.65);
        return Container(width: cellSize, height: cellSize, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)));
      }));
    });
  }
}
