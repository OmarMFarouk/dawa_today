import 'dart:io';

import 'package:dawa_today/blocs/scan_bloc/cubit.dart';
import 'package:dawa_today/components/general/empty_widget.dart';
import 'package:dawa_today/components/general/snackbar.dart';
import 'package:dawa_today/models/drug_model.dart';
import 'package:dawa_today/screens/details.dart';
import 'package:dawa_today/src/app_colors.dart';
import 'package:dawa_today/src/app_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../components/general/back_button.dart';
import '../components/general/share_sheet.dart';
import '../services/ocr.dart';

class OCRScanScreen extends StatelessWidget {
  const OCRScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanStates>(
      listener: (context, state) {
        if (state is ScanFailure) {
          MySnackBar.show(context: context, isAlert: true, text: state.msg);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ScanCubit>();
        return Scaffold(
          backgroundColor: AppColors.backGround,
          body: SafeArea(
            child: Column(
              children: [
                _AppBar(cubit: cubit, state: state),
                Expanded(child: _buildBody(context, cubit, state)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ScanCubit cubit, ScanStates state) {
    if (state is ScanLoading) {
      return _ScanningStep(cubit: cubit);
    }
    if (state is ScanSuccess) {
      return _ResultsStep(cubit: cubit);
    }
    // ScanInitial or ScanPickStep
    return _PickStep(cubit: cubit);
  }
}

// ── App bar ───────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  const _AppBar({required this.cubit, required this.state});
  final ScanCubit cubit;
  final ScanStates state;

  @override
  Widget build(BuildContext context) {
    final showBack = state is ScanLoading || state is ScanSuccess;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title — always visible
          Row(
            children: const [
              AppBackButton(),
              Expanded(
                child: Row(
                  spacing: 6,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.document_scanner_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    Text(
                      'AI Prescription Scan',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(width: 32),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          if (showBack) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: cubit.goToPickStep,
                  child: Row(
                    spacing: 4,
                    children: const [
                      Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      Text(
                        'Scan Another',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Text(
                  'Custom Prescription Upload',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Step 1: Pick ──────────────────────────────────────────────────────────────

class _PickStep extends StatelessWidget {
  const _PickStep({required this.cubit});
  final ScanCubit cubit;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UploadCard(cubit: cubit),
          const SizedBox(height: 24),
          _RecentScans(cubit: cubit),
        ],
      ),
    );
  }
}

class _UploadCard extends StatelessWidget {
  const _UploadCard({required this.cubit});
  final ScanCubit cubit;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCaptureOptions(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.25),
            style: BorderStyle.solid,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.upload_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const Text(
              'Capture Prescription Image',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const Text(
              'Tap to simulate live camera snapping or gallery selection.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: const [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 15),
                  Text(
                    'Instant AI Processing',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCaptureOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Capture Prescription',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            _CaptureOption(
              icon: Icons.camera_alt_outlined,
              title: 'Open Camera',
              subtitle: 'Take a live photo of the prescription',
              onTap: () {
                Navigator.pop(context);
                cubit.pickImage(true);
              },
            ),
            _CaptureOption(
              icon: Icons.photo_library_outlined,
              title: 'Choose from Gallery',
              subtitle: 'Select an existing photo',
              onTap: () {
                Navigator.pop(context);
                cubit.pickImage(false);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _CaptureOption extends StatelessWidget {
  const _CaptureOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}

// ── Recent scans ──────────────────────────────────────────────────────────────

class _RecentScans extends StatelessWidget {
  const _RecentScans({required this.cubit});
  final ScanCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 6,
          children: const [
            Icon(
              Icons.history_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
            Text(
              'Recent Scans',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (cubit.recentScans.isEmpty)
          Center(
            heightFactor: 2.5,
            child: EmptyWidget(
              icon: FontAwesomeIcons.clockRotateLeft,
              title: "No recent scans found",
              subTitle: "Start scanning a prescription using Instant AI.",
            ),
          ),
        ...cubit.recentScans.map(
          (scan) =>
              _RecentScanTile(scan: scan, onTap: () => cubit.loadRecent(scan)),
        ),
      ],
    );
  }
}

class _RecentScanTile extends StatelessWidget {
  const _RecentScanTile({required this.scan, required this.onTap});
  final RecentScan scan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final drugNames = scan.drugs.map((d) => d.name ?? '').take(3).join(' · ');
    final date = DateFormat('dd MMM yyyy').format(scan.scannedAt);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          spacing: 12,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                File(scan.imagePath),
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.image_not_supported_outlined, size: 52),
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    '$date · ${scan.drugs.length} medication(s)',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  if (drugNames.isNotEmpty)
                    Text(
                      drugNames,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step 2: Scanning ──────────────────────────────────────────────────────────

class _ScanningStep extends StatelessWidget {
  const _ScanningStep({required this.cubit});
  final ScanCubit cubit;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _ScanningOverlay(imagePath: cubit.pickedImagePath!),
          const SizedBox(height: 24),
          _StatusRow(
            icon: Icons.sync_rounded,
            label: 'Cross-referencing real-time prices & shortages...',
            animate: true,
          ),
        ],
      ),
    );
  }
}

class _ScanningOverlay extends StatefulWidget {
  const _ScanningOverlay({required this.imagePath});
  final String imagePath;

  @override
  State<_ScanningOverlay> createState() => _ScanningOverlayState();
}

class _ScanningOverlayState extends State<_ScanningOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scanLine;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanLine = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          // Prescription image
          Image.file(
            File(widget.imagePath),
            width: double.infinity,
            height: 240,
            fit: BoxFit.cover,
          ),

          // Dark overlay with grid
          Container(
            width: double.infinity,
            height: 240,
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.55)),
            child: CustomPaint(painter: _GridPainter()),
          ),

          // Animated scan line
          AnimatedBuilder(
            animation: _scanLine,
            builder: (_, __) => Positioned(
              top: _scanLine.value * 220,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppColors.primary.withOpacity(0.8),
                      Colors.white,
                      AppColors.primary.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Corner brackets
          const Positioned(top: 16, left: 16, child: _Corner(flip: false)),
          const Positioned(
            top: 16,
            right: 16,
            child: _Corner(flip: true, flipH: true),
          ),
          const Positioned(bottom: 16, left: 16, child: _Corner(flip: true)),
          const Positioned(
            bottom: 16,
            right: 16,
            child: _Corner(flip: true, flipH: true, flipV: true),
          ),

          // OCR label
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black.withOpacity(0.75),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: const Text(
                '[ OCR Engine Scanning ]',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFE8C84A),
                  fontSize: 13,
                  fontFamily: 'monospace',
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 0.5;
    const step = 24.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _Corner extends StatelessWidget {
  const _Corner({required this.flip, this.flipH = false, this.flipV = false});
  final bool flip;
  final bool flipH;
  final bool flipV;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flipH ? -1 : 1,
      scaleY: flipV ? -1 : 1,
      child: SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _CornerPainter()),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, size.height), const Offset(0, 0), p);
    canvas.drawLine(const Offset(0, 0), Offset(size.width, 0), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _StatusRow extends StatefulWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    this.animate = false,
  });
  final IconData icon;
  final String label;
  final bool animate;

  @override
  State<_StatusRow> createState() => _StatusRowState();
}

class _StatusRowState extends State<_StatusRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 10,
        children: [
          RotationTransition(
            turns: _ctrl,
            child: Icon(widget.icon, color: AppColors.primary, size: 16),
          ),
          Expanded(
            child: Text(
              widget.label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Step 3: Results ───────────────────────────────────────────────────────────

class _ResultsStep extends StatelessWidget {
  const _ResultsStep({required this.cubit});
  final ScanCubit cubit;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image thumbnail with "OCR Extraction Complete" badge
          _CompletedImageCard(imagePath: cubit.pickedImagePath!),

          const SizedBox(height: 20),

          // Header
          Row(
            children: [
              const Text(
                '✦ ',
                style: TextStyle(color: AppColors.primary, fontSize: 14),
              ),
              const Text(
                'Identified Medications:',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                '${cubit.recognizedDrugs.length} compounds',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (cubit.recognizedDrugs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No medications detected.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else ...[
            ...cubit.recognizedDrugs.asMap().entries.map(
              (e) =>
                  _DrugResultCard(drug: e.value, matchPct: e.value.score ?? 85),
            ),
            const SizedBox(height: 12),
            // Bundle cost + share button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => ShareSheet.show(
                      context,
                      products: cubit.recognizedDrugs,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Share with Pharmacy',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Estimated Bundle Cost:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${cubit.recognizedDrugs.fold(0.0, (a, b) => b.price! + a)} EGP',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
                Expanded(
                  child: Text(
                    'Medications identified using artificial intelligence. Always consult your dispensing pharmacist before consumption.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Deterministic fake match % for display — high first result, slightly lower rest
}

class _CompletedImageCard extends StatelessWidget {
  const _CompletedImageCard({required this.imagePath});
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Image.file(
            File(imagePath),
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: const Color(0xFF1A1A2E).withOpacity(0.9),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                spacing: 8,
                children: const [
                  Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF4CAF50),
                    size: 16,
                  ),
                  Text(
                    'OCR Extraction Complete!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrugResultCard extends StatelessWidget {
  const _DrugResultCard({required this.drug, required this.matchPct});
  final Product drug;
  final int matchPct;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name row
          Row(
            children: [
              Expanded(
                child: Text(
                  drug.name ?? '',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              // Match badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$matchPct% Match',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Shortage badge (shown when availability is low)
              if (drug.hasShortage)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Shortage',
                    style: TextStyle(
                      color: Color(0xFFE65100),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),

          // Active ingredient / description
          if (drug.active != null && drug.active!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              drug.active!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: 10),

          // Price + actions row
          Row(
            children: [
              Text(
                '${drug.price?.toStringAsFixed(1) ?? '--'} EGP',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              // View Alternatives button
              GestureDetector(
                onTap: () => AppNavigator.push(
                  context,
                  ProductDetailsScreen(product: drug, fromApi: true),
                  NavigatorAnimation.fadeSlideAnimation,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'View Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => context.read<ScanCubit>().removeDrug(drug),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.red,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
