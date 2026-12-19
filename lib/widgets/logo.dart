import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Beyin + devre izi çağrışımlı MediMind logosu.
class MediMindLogo extends StatelessWidget {
  final double size;
  const MediMindLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final rect = RRect.fromRectAndRadius(
        Offset.zero & s, Radius.circular(w * 0.28));
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [C.blue, C.teal],
        ).createShader(Offset.zero & s),
    );
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    // iki yarım küre
    canvas.drawCircle(Offset(w * 0.40, w * 0.46), w * 0.17, line);
    canvas.drawCircle(Offset(w * 0.58, w * 0.46), w * 0.17, line);
    canvas.drawLine(Offset(w * 0.49, w * 0.32), Offset(w * 0.49, w * 0.60), line);
    // devre izleri
    final path = Path()
      ..moveTo(w * 0.40, w * 0.63)
      ..lineTo(w * 0.40, w * 0.74)
      ..lineTo(w * 0.62, w * 0.74)
      ..moveTo(w * 0.58, w * 0.63)
      ..lineTo(w * 0.58, w * 0.68);
    canvas.drawPath(path, line);
    final dot = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.66, w * 0.74), w * 0.035, dot);
    canvas.drawCircle(Offset(w * 0.58, w * 0.69), w * 0.03, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
