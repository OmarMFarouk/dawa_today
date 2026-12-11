import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Quiet two-tone capsule used wherever a drug photo is missing.
class DrugGlyph extends StatelessWidget {
  const DrugGlyph({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _GlyphPainter()),
  );
}

class _GlyphPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.translate(w / 2, h / 2);
    c.rotate(-.7);
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * .9, height: h * .42),
      Radius.circular(h * .21),
    );
    c.clipRRect(body);
    c.drawRect(Rect.fromLTRB(-w, -h, 0, h), Paint()..color = AppColors.primary);
    c.drawRect(
      Rect.fromLTRB(0, -h, w, h),
      Paint()..color = AppColors.primary.withValues(alpha: .35),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
