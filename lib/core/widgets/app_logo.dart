import 'package:flutter/material.dart';

/// Logo MI CASA : maison géométrique linéaire, fidèle au SVG du design Stitch.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 80, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo MI CASA',
      child: CustomPaint(
        size: Size.square(size),
        painter: _HouseLogoPainter(
          color: color ?? IconTheme.of(context).color ?? Colors.white,
        ),
      ),
    );
  }
}

class _HouseLogoPainter extends CustomPainter {
  const _HouseLogoPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 80;
    canvas.save();
    canvas.scale(scale);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Toit
    final roof = Path()
      ..moveTo(12, 36)
      ..lineTo(40, 13)
      ..lineTo(68, 36);
    canvas.drawPath(roof, stroke);

    // Murs
    final walls = Path()
      ..moveTo(21, 29)
      ..lineTo(21, 63)
      ..cubicTo(21, 64.6569, 22.3431, 66, 24, 66)
      ..lineTo(56, 66)
      ..cubicTo(57.6569, 66, 59, 64.6569, 59, 63)
      ..lineTo(59, 29);
    canvas.drawPath(walls, stroke);

    // Porte
    final door = Path()
      ..moveTo(33, 66)
      ..lineTo(33, 47)
      ..cubicTo(33, 45.3431, 34.3431, 44, 36, 44)
      ..lineTo(44, 44)
      ..cubicTo(45.6569, 44, 47, 45.3431, 47, 47)
      ..lineTo(47, 66);
    canvas.drawPath(door, stroke);

    // Fenêtre
    final window = RRect.fromRectAndRadius(
      const Rect.fromLTWH(36, 28, 8, 8),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(window, Paint()..color = color);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_HouseLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
