import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/util/debouncer.dart';
import '../../data/models/drug_category.dart';
import '../../data/models/drug_form.dart';
import '../../data/models/product.dart';
import '../../data/remote/drugs_api.dart';
import '../../data/repos/drug_repository.dart';

enum SearchStatus { idle, loading, success, empty, error }

enum StockFilter { all, available, shortage }

enum SortMode {
  relevance('Relevance'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  name('Name A–Z');

  const SortMode(this.label);
  final String label;
  String get title => label.tr();
}

class SearchFilters {
  const SearchFilters({this.stock = StockFilter.all, this.form, this.category});
  final StockFilter stock;
  final DrugForm? form;
  final DrugCategory? category;

  int get activeCount =>
      (stock != StockFilter.all ? 1 : 0) +
      (form != null ? 1 : 0) +
      (category != null ? 1 : 0);

  SearchFilters copyWith({
    StockFilter? stock,
    DrugForm? form,
    DrugCategory? category,
    bool clearForm = false,
    bool clearCategory = false,
  }) => SearchFilters(
    stock: stock ?? this.stock,
    form: clearForm ? null : (form ?? this.form),
    category: clearCategory ? null : (category ?? this.category),
  );

  bool accepts(Product p) {
    if (stock == StockFilter.available && p.shortage) return false;
    if (stock == StockFilter.shortage && !p.shortage) return false;
    if (form != null && !form!.matches(p.form)) return false;
    if (category != null &&
        (p.category ?? '').toLowerCase() != category!.keyWord.toLowerCase()) {
      return false;
    }
    return true;
  }
}

class SearchState {
  const SearchState({
    this.query = '',
    this.status = SearchStatus.idle,
    this.results = const [],
    this.source,
    this.filters = const SearchFilters(),
    this.sort = SortMode.relevance,
    this.error,
  });

  final String query;
  final SearchStatus status;
  final List<Product> results;
  final DataSource? source;
  final SearchFilters filters;
  final SortMode sort;
  final ApiFailure? error;

  bool get isOfflineData => source == DataSource.cacheOffline;

  /// Results after filters and sort.
  List<Product> get visible {
    final list = results.where(filters.accepts).toList();
    switch (sort) {
      case SortMode.relevance:
        break;
      case SortMode.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortMode.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortMode.name:
        list.sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );
    }
    return list;
  }

  SearchState copyWith({
    String? query,
    SearchStatus? status,
    List<Product>? results,
    DataSource? source,
    SearchFilters? filters,
    SortMode? sort,
    ApiFailure? error,
    bool clearSource = false,
  }) => SearchState(
    query: query ?? this.query,
    status: status ?? this.status,
    results: results ?? this.results,
    source: clearSource ? null : (source ?? this.source),
    filters: filters ?? this.filters,
    sort: sort ?? this.sort,
    error: error,
  );
}

/// Debounced, cancel-safe search. Cached results appear instantly while the
/// network refresh runs; stale responses are dropped via a request token.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._repo, {
    Duration debounce = const Duration(milliseconds: 350),
  }) : _debounce = Debouncer(debounce),
       super(const SearchState());

  final DrugRepository _repo;
  final Debouncer _debounce;
  StreamSubscription<Cached<List<Product>>>? _sub;
  int _token = 0;

  void onChanged(String q) {
    emit(state.copyWith(query: q, error: null));
    _debounce.cancel();
    if (q.trim().length < 2) {
      _cancel();
      emit(
        state.copyWith(
          status: SearchStatus.idle,
          results: state.filters.category != null ? state.results : const [],
          clearSource: true,
        ),
      );
      return;
    }
    // Optimistic: keep old results on screen, show progress only.
    emit(state.copyWith(status: SearchStatus.loading));
    _debounce(() => _run(() => _repo.search(q.trim())));
  }

  /// Search immediately (keyboard submit, history chip, barcode).
  void submit([String? q]) {
    final text = (q ?? state.query).trim();
    if (text.length < 2) return;
    _debounce.cancel();
    emit(
      state.copyWith(query: text, status: SearchStatus.loading, error: null),
    );
    _run(() => _repo.search(text));
  }

  void browseCategory(DrugCategory c) {
    _debounce.cancel();
    emit(
      state.copyWith(
        query: '',
        filters: state.filters.copyWith(category: c),
        status: SearchStatus.loading,
        results: const [],
        error: null,
      ),
    );
    _run(() => _repo.alternatives(c.keyWord));
  }

  void retry() {
    final c = state.filters.category;
    if (state.query.trim().length >= 2) {
      submit();
    } else if (c != null) {
      browseCategory(c);
    }
  }

  void setFilters(SearchFilters f) {
    final categoryChanged = f.category != state.filters.category;
    emit(state.copyWith(filters: f));
    if (categoryChanged && state.query.trim().length < 2) {
      f.category == null ? clear() : browseCategory(f.category!);
    }
  }

  void setSort(SortMode m) => emit(state.copyWith(sort: m));

  void clear() {
    _debounce.cancel();
    _cancel();
    emit(
      SearchState(
        filters: state.filters.copyWith(clearCategory: true),
        sort: state.sort,
      ),
    );
  }

  // ── internals ─────────────────────────────────────────────────────────────

  void _cancel() {
    _token++;
    _sub?.cancel();
    _sub = null;
  }

  void _run(Stream<Cached<List<Product>>> Function() open) {
    _cancel();
    final token = _token;
    _sub = open().listen(
      (c) {
        if (token != _token) return;
        // A cache hit is shown at once; the network refresh is still running.
        final status = c.source == DataSource.cache
            ? SearchStatus.loading
            : c.value.isEmpty
            ? SearchStatus.empty
            : SearchStatus.success;
        emit(
          state.copyWith(status: status, results: c.value, source: c.source),
        );
      },
      onError: (Object e) {
        if (token != _token) return;
        emit(
          state.copyWith(
            status: SearchStatus.error,
            results: const [],
            error: e is ApiException ? e.kind : ApiFailure.server,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _debounce.dispose();
    _sub?.cancel();
    return super.close();
  }
}
