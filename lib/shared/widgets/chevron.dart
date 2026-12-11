import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Forward arrow that points the way text reads (right in English, left in Arabic).
class Chevron extends StatelessWidget {
  const Chevron({super.key, this.size = 14, this.color});
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Icon(
      rtl ? FontAwesomeIcons.chevronLeft : FontAwesomeIcons.chevronRight,
      size: size,
      color: color,
    );
  }
}
