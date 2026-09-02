import 'package:flutter/material.dart';

class ProductCardSkeleton extends StatefulWidget {
  const ProductCardSkeleton({super.key});

  @override
  State<ProductCardSkeleton> createState() => _ProductCardSkeletonState();
}

class _ProductCardSkeletonState extends State<ProductCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 4500,
      ), // Increased from 1400 to 2800 (slower)
    )..repeat();
    _anim = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic),
    ); // Changed from linear to easeInOutCubic for smoother feel
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            spacing: 12,
            children: [
              // Image placeholder
              _ShimmerBox(anim: _anim, width: 64, height: 64, radius: 12),

              // Middle column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    // Chips row
                    Row(
                      spacing: 5,
                      children: [
                        _ShimmerBox(anim: _anim, width: 52, height: 16),
                        _ShimmerBox(anim: _anim, width: 80, height: 16),
                      ],
                    ),
                    // Drug name
                    _ShimmerBox(anim: _anim, height: 16, widthFactor: 0.75),
                    // Active ingredient
                    _ShimmerBox(anim: _anim, height: 13, widthFactor: 0.55),
                    // Price + status row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ShimmerBox(anim: _anim, width: 60, height: 16),
                        _ShimmerBox(
                          anim: _anim,
                          width: 68,
                          height: 22,
                          radius: 8,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Favourite icon placeholder
              _ShimmerBox(anim: _anim, width: 22, height: 22, radius: 11),
            ],
          ),
        );
      },
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({
    required this.anim,
    this.width,
    this.widthFactor,
    required this.height,
    this.radius = 6,
  });

  final Animation<double> anim;
  final double? width;
  final double? widthFactor;
  final double height;
  final double radius;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w =
            widget.width ?? (constraints.maxWidth * (widget.widthFactor ?? 1));

        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: AnimatedBuilder(
            animation: widget.anim,
            builder: (context, _) {
              return Container(
                width: w,
                height: widget.height,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFE0E0E0),
                      Color(0xFFF5F5F5),
                      Color(0xFFE0E0E0),
                    ],
                  ),
                ),
                child: Transform.translate(
                  offset: Offset(w * widget.anim.value, 0),
                  child: Container(
                    width: w * 0.5,
                    height: widget.height,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.white54,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
