import 'package:flutter/material.dart';

class NotchedBottomBarPainter extends CustomPainter {
  final double cornerRadius;
  final double notchRadius;
  final double notchHeight;
  final double notchMargin;
  final Color color;
  final Color shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;

  NotchedBottomBarPainter({
    required this.cornerRadius,
    required this.notchRadius,
    required this.notchHeight,
    required this.notchMargin,
    required this.color,
    required this.shadowColor,
    required this.shadowBlur,
    required this.shadowOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final centerX = size.width / 2;

    path.moveTo(0, size.height);
    // Draw up the left side
    path.lineTo(0, cornerRadius);
    // Draw top-left rounded corner
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    // Draw the left flat top edge up to the beginning of the notch transition
    final notchStartX = centerX - notchRadius - notchMargin;
    path.lineTo(notchStartX, 0);

    // First curve: dips down to the bottom center of the notch
    path.cubicTo(
      notchStartX + notchMargin * 0.5,
      0,
      centerX - notchRadius * 0.8,
      notchHeight,
      centerX,
      notchHeight,
    );

    // Second curve: rises back up to the flat top edge
    final notchEndX = centerX + notchRadius + notchMargin;
    path.cubicTo(
      centerX + notchRadius * 0.8,
      notchHeight,
      notchEndX - notchMargin * 0.5,
      0,
      notchEndX,
      0,
    );

    // Draw the right flat top edge to the top-right corner
    path.lineTo(size.width - cornerRadius, 0);
    // Draw top-right rounded corner
    path.quadraticBezierTo(size.width, 0, size.width, cornerRadius);

    // Draw down the right side
    path.lineTo(size.width, size.height);
    path.close();

    // Paint shadow
    if (shadowColor.opacity > 0) {
      final shadowPaint = Paint()
        ..color = shadowColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur / 2);
      canvas.drawPath(path.shift(shadowOffset), shadowPaint);
    }

    // Paint the filled background path
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant NotchedBottomBarPainter oldDelegate) {
    return oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.notchHeight != notchHeight ||
        oldDelegate.notchMargin != notchMargin ||
        oldDelegate.color != color ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.shadowBlur != shadowBlur ||
        oldDelegate.shadowOffset != shadowOffset;
  }
}
