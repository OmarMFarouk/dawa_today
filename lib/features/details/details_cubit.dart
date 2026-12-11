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

class DetailsState {
  const DetailsState({
    this.loading = true,
    this.alternatives = const [],
    this.failed = false,
    this.offline = false,
  });
  final bool loading;
  final List<Alternative> alternatives;
  final bool failed;
  final bool offline;
}

/// Same-category alternatives for one drug, cheapest first.
class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit(this._repo, this.product) : super(const DetailsState());
  final DrugRepository _repo;
  final Product product;
  StreamSubscription<Cached<List<Product>>>? _sub;

  void load() {
    final cat = product.category;
    if (cat == null || cat.isEmpty) {
      emit(const DetailsState(loading: false));
      return;
    }
    emit(const DetailsState());
    _sub?.cancel();
    _sub = _repo.alternatives(cat).listen(
      (c) {
        final list = c.value.where((p) => p.id != product.id).toList()
          ..sort((a, b) => a.price.compareTo(b.price));
        emit(
          DetailsState(
            loading: c.source == DataSource.cache,
            offline: c.source == DataSource.cacheOffline,
            alternatives: [
              for (final p in list.take(12))
                Alternative(p, product.price - p.price),
            ],
          ),
        );
      },
      onError: (Object e) => emit(
        DetailsState(
          loading: false,
          failed: true,
          offline: e is ApiException && e.kind == ApiFailure.offline,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
