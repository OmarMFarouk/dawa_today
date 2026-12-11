import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import 'illustration_painter.dart';

/// Plays once on first build, then rests as a static picture.
/// Honours the system "remove animations" setting.
class AnimatedIllustration extends StatefulWidget {
  const AnimatedIllustration(
    this.kind, {
    super.key,
    this.height = 220,
    this.delay = Duration.zero,
    this.play = true,
    this.duration = const Duration(milliseconds: 1600),
  });

  final IllustrationKind kind;
  final double height;
  final Duration delay;
  final Duration duration;

  /// Start the one-shot animation once this is true (e.g. when a page is shown).
  final bool play;

  @override
  State<AnimatedIllustration> createState() => _AnimatedIllustrationState();
}

class _AnimatedIllustrationState extends State<AnimatedIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeStart();
  }

  @override
  void didUpdateWidget(AnimatedIllustration old) {
    super.didUpdateWidget(old);
    _maybeStart();
  }

  void _maybeStart() {
    if (_started || !widget.play) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          child: AspectRatio(
            aspectRatio: IllustrationPainter.aspect,
            child: CustomPaint(
              painter: IllustrationPainter(widget.kind, _c, context.pal),
            ),
          ),
        ),
      ),
    );
  }
}
