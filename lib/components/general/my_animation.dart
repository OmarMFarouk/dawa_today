import 'package:flutter/material.dart';

class MyCustomAnimation extends StatelessWidget {
  const MyCustomAnimation({
    super.key,
    required this.child,
    this.duration,
    this.reversed = false,
    this.curve = Curves.elasticOut,
  });
  final Widget child;
  final int? duration;
  final bool reversed;
  final Curve curve;
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Offset>(
      curve: curve,
      tween: Tween<Offset>(
        begin: reversed ? const Offset(0.3, 0) : const Offset(0, 0.3),
        end: Offset.zero,
      ),
      duration: Duration(
        milliseconds: duration == null ? 400 : duration! + 100,
      ),
      builder: (context, offset, _) {
        return Transform.translate(
          offset: reversed
              ? Offset(offset.dx * MediaQuery.of(context).size.width, 0)
              : Offset(0, offset.dy * MediaQuery.of(context).size.height),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeInOut,
            duration: Duration(milliseconds: duration ?? 300),
            builder: (context, opacity, _) {
              return Opacity(opacity: opacity, child: child);
            },
          ),
        );
      },
    );
  }
}
