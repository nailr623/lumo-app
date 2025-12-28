import 'package:flutter/material.dart';
import '../theme/lumo_design_system.dart';
import 'dart:math' as math;

class AppLogo extends StatelessWidget {
  final double size;
  final bool isDark;

  const AppLogo({super.key, this.size = 120, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoPainter(
          color: isDark ? Colors.white : LumoDesign.primary,
          accent: isDark ? LumoDesign.accent : LumoDesign.primarySoft,
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color color;
  final Color accent;

  _LogoPainter({required this.color, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintMain = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final paintAccent = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.1
      ..strokeCap = StrokeCap.round;

    // Draw Central Orb
    canvas.drawCircle(center, radius * 0.4, paintMain);

    // Draw Orbit Ring (Partial)
    final rect = Rect.fromCircle(center: center, radius: radius * 0.75);
    canvas.drawArc(rect, -math.pi / 2, 3 * math.pi / 2, false, paintAccent);

    // Draw connection dot on the ring
    const dotAngle = -math.pi / 2;
    final dotX = center.dx + (radius * 0.75) * math.cos(dotAngle);
    final dotY = center.dy + (radius * 0.75) * math.sin(dotAngle);

    canvas.drawCircle(
      Offset(dotX, dotY),
      radius * 0.15,
      paintMain..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
