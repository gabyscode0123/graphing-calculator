import 'package:flutter/material.dart';

import '../models/graph_function.dart';
import '../painters/graph_painter.dart';
import 'glass_panel.dart';

class GraphPanel extends StatelessWidget {
  const GraphPanel({
    required this.function,
    required this.center,
    required this.scale,
    required this.onPan,
    super.key,
  });

  final GraphFunction? function;
  final Offset center;
  final double scale;
  final ValueChanged<DragUpdateDetails> onPan;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final graphSize = Size(
            constraints.maxWidth,
            constraints.hasBoundedHeight
                ? constraints.maxHeight
                : constraints.maxWidth.clamp(320, 560) * 0.78,
          );
          return GestureDetector(
            onPanUpdate: onPan,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: graphSize.height,
                child: CustomPaint(
                  key: const ValueKey('graph-canvas'),
                  painter: GraphPainter(
                    function: function,
                    center: center,
                    scale: scale,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
