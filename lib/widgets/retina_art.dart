import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Vector illustration of a fundus photograph, shown inside the capture stage.
class RetinaArt extends StatelessWidget {
  final double size;

  const RetinaArt({super.key, this.size = 220});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RetinaPainter()),
    );
  }
}

class _RetinaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn in a 240 x 240 design space.
    final s = size.width / 240.0;
    canvas.save();
    canvas.scale(s);

    const c = Offset(120, 120);
    const r = 104.0;

    // Outer glow shadow.
    final shadowPaint = Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(c.translate(0, 10), r, shadowPaint);

    // Retina body.
    final bodyPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.04, -0.08),
        radius: 0.58,
        colors: [Color(0xFFF7B267), Color(0xFFE8863A), Color(0xFFA6451A)],
        stops: [0.0, 0.52, 1.0],
      ).createShader(const Rect.fromLTWH(16, 16, 208, 208));
    canvas.drawCircle(c, r, bodyPaint);

    // Vessels.
    final clip = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    canvas.save();
    canvas.clipPath(clip);

    final vessel = Paint()
      ..color = const Color(0xD97A2E12)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawVessel(List<Offset> pts, double width) {
      final p = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        p.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(p, vessel..strokeWidth = width);
    }

    drawVessel(const [Offset(168, 120), Offset(150, 116), Offset(134, 104), Offset(108, 95)], 3.4);
    drawVessel(const [Offset(168, 120), Offset(152, 126), Offset(142, 142), Offset(120, 160)], 3.0);
    drawVessel(const [Offset(168, 120), Offset(166, 106), Offset(172, 82), Offset(176, 55)], 2.6);
    drawVessel(const [Offset(168, 120), Offset(170, 136), Offset(188, 152), Offset(197, 173)], 2.4);
    drawVessel(const [Offset(168, 120), Offset(152, 120), Offset(124, 128)], 2.0);
    drawVessel(const [Offset(160, 106), Offset(150, 100), Offset(143, 86)], 1.6);
    drawVessel(const [Offset(158, 134), Offset(148, 142), Offset(145, 158)], 1.6);
    drawVessel(const [Offset(180, 100), Offset(184, 90), Offset(181, 76)], 1.4);
    drawVessel(const [Offset(182, 140), Offset(190, 146), Offset(198, 160)], 1.4);
    drawVessel(const [Offset(120, 78), Offset(112, 74), Offset(98, 73)], 1.2);
    drawVessel(const [Offset(112, 164), Offset(104, 167), Offset(89, 165)], 1.2);

    // Optic disc.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(170, 120), width: 30, height: 34),
      Paint()..color = const Color(0xEBF3D3AC),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(170, 120), width: 16, height: 18),
      Paint()..color = const Color(0xCCE9A97A),
    );

    // Macula.
    canvas.drawCircle(
      const Offset(84, 126),
      17,
      Paint()..color = const Color(0x528A3A16),
    );
    canvas.drawCircle(
      const Offset(84, 126),
      7,
      Paint()..color = const Color(0x597A2E12),
    );
    canvas.restore();

    // Rims.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFF4A1B08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      c,
      112,
      Paint()
        ..color = const Color(0x802E1106)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Small highlight for depth.
    final shine = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 94),
      -math.pi * 0.72,
      math.pi * 0.22,
      false,
      shine,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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
