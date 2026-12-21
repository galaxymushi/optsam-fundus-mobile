import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Decorative target used on the blue call-to-action card.
class TargetArt extends StatelessWidget {
  final double size;

  const TargetArt({super.key, this.size = 128});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TargetPainter()),
    );
  }
}

class _TargetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 128.0;
    canvas.save();
    canvas.scale(s);
    const c = Offset(64, 64);

    // Dashed outer ring.
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dashCount = 26;
    for (var i = 0; i < dashCount; i++) {
      final a0 = (i / dashCount) * math.pi * 2;
      const sweep = 0.16;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: 52),
        a0,
        sweep,
        false,
        dash,
      );
    }

    final ring = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, 36, ring);

    canvas.drawCircle(c, 15, Paint()..color = Colors.white.withValues(alpha: 0.25));
    canvas.drawCircle(c, 7, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(88, 44), 4, Paint()..color = Colors.white.withValues(alpha: 0.85));
    canvas.drawCircle(const Offset(40, 82), 3, Paint()..color = Colors.white.withValues(alpha: 0.6));

    final tick = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(20, 64), const Offset(28, 64), tick);
    canvas.drawLine(const Offset(100, 64), const Offset(108, 64), tick);
    canvas.drawLine(const Offset(64, 20), const Offset(64, 28), tick);
    canvas.drawLine(const Offset(64, 100), const Offset(64, 108), tick);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
