import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../data/remote/drugs_api.dart';
import '../../data/repos/drug_repository.dart';

class Alternative {
  const Alternative(this.product, this.savings);
  final Product product;

  /// Positive when cheaper than the reference drug.
  final double savings;
}

enum AltMode { ingredient, category }

class DetailsState {
  const DetailsState({
    this.mode = AltMode.ingredient,
    this.loading = true,
    this.alternatives = const [],
    this.failed = false,
    this.offline = false,
  });
  final AltMode mode;
  final bool loading;
  final List<Alternative> alternatives;
  final bool failed;
  final bool offline;
}

/// Alternatives for one drug, cheapest first. Defaults to the same ingredient
/// and form; "same category" is the wider, opt-in list.
class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit(this._repo, this.product) : super(const DetailsState());
  final DrugRepository _repo;
  final Product product;
  StreamSubscription<Cached<List<Product>>>? _sub;

  void setMode(AltMode m) {
    if (m != state.mode) load(m);
  }

  Future<void> load([AltMode? mode]) async {
    final m = mode ?? state.mode;
    await _sub?.cancel();
    if (isClosed) return;
    emit(DetailsState(mode: m));
    if (m == AltMode.ingredient) {
      final list = await _repo.sameIngredient(product);
      if (!isClosed && state.mode == m) _show(m, list);
      return;
    }
    final cat = product.category;
    if (cat == null || cat.isEmpty) {
      emit(DetailsState(mode: m, loading: false));
      return;
    }
    _sub = _repo.alternatives(cat).listen(
      (c) => _show(
        m,
        c.value,
        loading: c.source == DataSource.cache,
        offline: c.source == DataSource.cacheOffline,
      ),
      onError: (Object e) => emit(
        DetailsState(
          mode: m,
          loading: false,
          failed: true,
          offline: e is ApiException && e.kind == ApiFailure.offline,
        ),
      ),
    );
  }

  void _show(
    AltMode m,
    List<Product> found, {
    bool loading = false,
    bool offline = false,
  }) {
    // The catalogue has a few twin rows: same name and price is the same box.
    final list = found
        .where(
          (p) =>
              p.id != product.id &&
              !(p.price == product.price &&
                  p.name.toLowerCase() == product.name.toLowerCase()),
        )
        .toList()
      ..sort((a, b) => a.price.compareTo(b.price));
    emit(
      DetailsState(
        mode: m,
        loading: loading,
        offline: offline,
        alternatives: [
          for (final p in list.take(m == AltMode.ingredient ? 30 : 12))
            Alternative(p, product.price - p.price),
        ],
      ),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
