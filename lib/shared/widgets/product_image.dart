import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/product.dart';
import '../../data/repos/drug_repository.dart';
import '../../features/settings/settings_cubit.dart';
import 'drug_glyph.dart';
import 'shimmer.dart';

/// Disk-cached product photo. Falls back to a looked-up box photo, then to a
/// glyph. Respects the "data saver" setting (no image requests at all).
class ProductImage extends StatelessWidget {
  const ProductImage(
    this.product, {
    super.key,
    this.size = 64,
    this.radius = 12,
    this.fit = BoxFit.contain,
    this.padding = 6,
  });

  final Product product;
  final double size;
  final double radius;
  final BoxFit fit;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final saver = context.select<SettingsCubit, bool>((c) => c.state.dataSaver);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        // Pack shots are shot on white; keep that backdrop in dark mode too.
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: context.pal.border),
      ),
      child: saver ? _glyph() : _network(),
    );
  }

  Widget _glyph() => Center(child: DrugGlyph(size: size * .5));

  Widget _network() {
    final url = product.imageUrl;
    if (url != null) return _cached(url);
    return FutureBuilder<String?>(
      future: sl<DrugRepository>().fallbackImage(product),
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) return _skeleton();
        return snap.data == null ? _glyph() : _cached(snap.data!);
      },
    );
  }

  Widget _cached(String url) => CachedNetworkImage(
    imageUrl: url,
    fit: fit,
    memCacheWidth: (size * 3).round(),
    fadeInDuration: const Duration(milliseconds: 160),
    placeholder: (_, __) => _skeleton(),
    errorWidget: (_, __, ___) => _glyph(),
  );

  Widget _skeleton() =>
      const Shimmer(child: Skeleton(height: double.infinity, radius: 8));
}
