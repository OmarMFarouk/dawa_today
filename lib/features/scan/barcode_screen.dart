import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';
import '../../core/util/haptics.dart';

/// Scans one barcode and pops with its value.
class BarcodeScreen extends StatefulWidget {
  const BarcodeScreen({super.key});
  @override
  State<BarcodeScreen> createState() => _BarcodeScreenState();
}

class _BarcodeScreenState extends State<BarcodeScreen> {
  final _controller = MobileScannerController(
    detectionTimeoutMs: 800,
    autoZoom: true,
  );
  bool _done = false;
  bool _torch = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture c) {
    if (_done) return;
    final v = c.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (v == null) return;
    _done = true;
    Haptics.confirm();
    Navigator.pop(context, v);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final box = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * .42),
      width: size.width * .78,
      height: 190,
    );
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            scanWindow: box,
            errorBuilder: (_, __) => const _CameraError(),
          ),
          CustomPaint(painter: _Overlay(box)),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Close'.tr(),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Flashlight'.tr(),
                  onPressed: () {
                    _controller.toggleTorch();
                    setState(() => _torch = !_torch);
                  },
                  icon: Icon(
                    _torch ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: box.bottom + 28,
            child: Text(
              'Point the camera at the barcode on the box'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Text(
        'Camera access is needed to scan barcodes. Allow it in your phone settings and try again.'
            .tr(),
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white70, height: 1.5),
      ),
    ),
  );
}

class _Overlay extends CustomPainter {
  _Overlay(this.box);
  final Rect box;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(box, const Radius.circular(20));
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(hole),
      ),
      Paint()..color = Colors.black.withValues(alpha: .6),
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary;
    const a = 28.0;
    for (final c in [
      (box.topLeft, 1.0, 1.0),
      (box.topRight, -1.0, 1.0),
      (box.bottomLeft, 1.0, -1.0),
      (box.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.$1.dx, c.$1.dy + a * c.$3)
          ..lineTo(c.$1.dx, c.$1.dy)
          ..lineTo(c.$1.dx + a * c.$2, c.$1.dy),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Overlay old) => old.box != box;
}
