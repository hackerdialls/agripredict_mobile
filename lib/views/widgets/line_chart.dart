import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Minimal line chart drawn with a [CustomPainter] (no chart dependency).
class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.points,
    required this.color,
    this.xLabel = '',
    this.yLabel = '',
    this.height = 200,
  });

  final List<(double, double)> points;
  final Color color;
  final String xLabel;
  final String yLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodySmall!;
    return Semantics(
      label: 'Graphique $yLabel en fonction de $xLabel',
      child: SizedBox(
        height: height,
        child: CustomPaint(
          painter: _LineChartPainter(points, color, textStyle, xLabel, yLabel),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter(this.points, this.color, this.textStyle, this.xLabel, this.yLabel);

  final List<(double, double)> points;
  final Color color;
  final TextStyle textStyle;
  final String xLabel;
  final String yLabel;

  static const _left = 48.0;
  static const _bottom = 28.0;
  static const _top = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final plot = Rect.fromLTRB(_left, _top, size.width - 8, size.height - _bottom);

    final xs = points.map((p) => p.$1);
    final ys = points.map((p) => p.$2);
    final minX = xs.reduce(math.min), maxX = xs.reduce(math.max);
    final maxY = ys.reduce(math.max) * 1.1;
    Offset toPx((double, double) p) => Offset(
          plot.left + (p.$1 - minX) / (maxX - minX) * plot.width,
          plot.bottom - (maxY == 0 ? 0 : p.$2 / maxY) * plot.height,
        );

    // Grid and Y labels.
    final grid = Paint()
      ..color = textStyle.color!.withValues(alpha: 0.15)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = plot.bottom - plot.height * i / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, _compact(maxY * i / 4), Offset(0, y - 7), width: _left - 6,
          align: TextAlign.right);
    }
    _text(canvas, yLabel, Offset(plot.left, 0));
    _text(canvas, '${minX.round()}', Offset(plot.left, plot.bottom + 6));
    _text(canvas, '${maxX.round()} $xLabel', Offset(plot.right - 90, plot.bottom + 6),
        width: 90, align: TextAlign.right);

    // Area and line.
    final path = Path()..moveTo(toPx(points.first).dx, toPx(points.first).dy);
    for (final p in points.skip(1)) {
      final o = toPx(p);
      path.lineTo(o.dx, o.dy);
    }
    final area = Path.from(path)
      ..lineTo(toPx(points.last).dx, plot.bottom)
      ..lineTo(toPx(points.first).dx, plot.bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.15));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _text(Canvas canvas, String s, Offset at,
      {double width = 200, TextAlign align = TextAlign.left}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: textStyle),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: width, maxWidth: width);
    tp.paint(canvas, at);
  }

  String _compact(double v) =>
      v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0);

  @override
  bool shouldRepaint(_LineChartPainter old) =>
      old.points != points || old.color != color;
}
