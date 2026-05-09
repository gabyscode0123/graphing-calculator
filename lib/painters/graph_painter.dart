import 'package:flutter/material.dart';

import '../models/graph_function.dart';

class GraphPainter extends CustomPainter {
  GraphPainter({
    required this.function,
    required this.center,
    required this.scale,
  });

  final GraphFunction? function;
  final Offset center;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF6FEFF), Color(0xFFDDF8FF), Color(0xFFEFFFD5)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    _drawGrid(canvas, size);
    _drawFunction(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF078EB9).withValues(alpha: 0.24)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = const Color(0xFF06445E).withValues(alpha: 0.76)
      ..strokeWidth = 2;

    final step = _gridStep();
    final startX = center.dx - size.width / (2 * scale);
    final endX = center.dx + size.width / (2 * scale);
    final startY = center.dy - size.height / (2 * scale);
    final endY = center.dy + size.height / (2 * scale);

    for (var x = (startX / step).floor() * step; x <= endX; x += step) {
      final screenX = _toScreen(Offset(x, 0), size).dx;
      canvas.drawLine(
        Offset(screenX, 0),
        Offset(screenX, size.height),
        gridPaint,
      );
    }

    for (var y = (startY / step).floor() * step; y <= endY; y += step) {
      final screenY = _toScreen(Offset(0, y), size).dy;
      canvas.drawLine(
        Offset(0, screenY),
        Offset(size.width, screenY),
        gridPaint,
      );
    }

    final axisX = _toScreen(Offset(0, 0), size).dx;
    final axisY = _toScreen(Offset(0, 0), size).dy;
    if (axisX >= 0 && axisX <= size.width) {
      canvas.drawLine(Offset(axisX, 0), Offset(axisX, size.height), axisPaint);
    }
    if (axisY >= 0 && axisY <= size.height) {
      canvas.drawLine(Offset(0, axisY), Offset(size.width, axisY), axisPaint);
    }
  }

  void _drawFunction(Canvas canvas, Size size) {
    if (function == null) return;

    final glowPaint = Paint()
      ..color = const Color(0xFF00A9D8).withValues(alpha: 0.2)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final linePaint = Paint()
      ..color = const Color(0xFF004A6A)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final paths = _pathsFor(size);
    for (final path in paths) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, linePaint);
    }
  }

  List<Path> _pathsFor(Size size) {
    final paths = <Path>[];
    var path = Path();
    var drawing = false;
    double? previousY;

    for (var px = 0.0; px <= size.width; px += 1) {
      final x = (px - size.width / 2) / scale + center.dx;
      final y = function!(x);
      final visible = y.isFinite && y.abs() < 1000000;

      if (!visible ||
          (previousY != null && (y - previousY).abs() * scale > size.height)) {
        if (drawing) paths.add(path);
        path = Path();
        drawing = false;
        previousY = visible ? y : null;
        continue;
      }

      final screen = _toScreen(Offset(x, y), size);
      if (drawing) {
        path.lineTo(screen.dx, screen.dy);
      } else {
        path.moveTo(screen.dx, screen.dy);
        drawing = true;
      }
      previousY = y;
    }

    if (drawing) paths.add(path);
    return paths;
  }

  double _gridStep() {
    const targets = [0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0];
    for (final target in targets) {
      if (target * scale >= 28) return target;
    }
    return 20;
  }

  Offset _toScreen(Offset graph, Size size) {
    return Offset(
      size.width / 2 + (graph.dx - center.dx) * scale,
      size.height / 2 - (graph.dy - center.dy) * scale,
    );
  }

  @override
  bool shouldRepaint(GraphPainter oldDelegate) {
    return function != oldDelegate.function ||
        center != oldDelegate.center ||
        scale != oldDelegate.scale;
  }
}
