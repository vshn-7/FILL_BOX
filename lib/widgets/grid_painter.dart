import 'package:flutter/material.dart';
import 'dart:math';

class LinePainter extends CustomPainter {
  final List<Point<int>> path;
  final double cellSize;

  LinePainter(this.path, this.cellSize);

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = Colors.teal
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    var p = Path();
    for (int i = 0; i < path.length; i++) {
      double x = (path[i].y + 0.5) * cellSize;
      double y = (path[i].x + 0.5) * cellSize;
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
