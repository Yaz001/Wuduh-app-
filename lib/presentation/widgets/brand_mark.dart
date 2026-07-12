import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56, this.dark = true});

  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? AppColors.ink : Colors.white;
    return Semantics(
      label: 'Wuduh logo',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: dark ? AppColors.mint : Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(size * .31),
          border: dark
              ? null
              : Border.all(color: Colors.white.withValues(alpha: .18)),
        ),
        child: CustomPaint(painter: _BrandPainter(foreground)),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .105
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * .20, size.height * .27)
      ..lineTo(size.width * .34, size.height * .74)
      ..lineTo(size.width * .50, size.height * .44)
      ..lineTo(size.width * .66, size.height * .74)
      ..lineTo(size.width * .80, size.height * .27);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _BrandPainter oldDelegate) =>
      oldDelegate.color != color;
}
