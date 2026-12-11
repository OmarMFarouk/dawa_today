import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/util/lang.dart';
import '../../data/models/product.dart';
import '../../data/repos/drug_repository.dart';
import '../../data/repos/library_repository.dart';

/// One-shot message for the UI; identity (not text) triggers the listener.
class Notice {
  const Notice(this.text, {this.isError = false});
  final String text;
  final bool isError;
}

class LibraryState {
  const LibraryState({
    this.favorites = const [],
    this.recents = const [],
    this.recentSearches = const [],
    this.frequentSearches = const [],
    this.loaded = false,
    this.refreshing = false,
    this.notice,
  });

  final List<Product> favorites;
  final List<Product> recents;
  final List<String> recentSearches;
  final List<String> frequentSearches;
  final bool loaded;
  final bool refreshing;
  final Notice? notice;

  bool isFavorite(int id) => favorites.any((p) => p.id == id);
  double get favoritesTotal => favorites.fold(0, (s, p) => s + p.price);

  LibraryState copyWith({
    List<Product>? favorites,
    List<Product>? recents,
    List<String>? recentSearches,
    List<String>? frequentSearches,
    bool? loaded,
    bool? refreshing,
    Notice? notice,
  }) => LibraryState(
    favorites: favorites ?? this.favorites,
    recents: recents ?? this.recents,
    recentSearches: recentSearches ?? this.recentSearches,
    frequentSearches: frequentSearches ?? this.frequentSearches,
    loaded: loaded ?? this.loaded,
    refreshing: refreshing ?? this.refreshing,
    notice: notice,
  );
}

/// App-wide user data. Writes are optimistic: the UI updates first and the
/// change is rolled back (with a notice) if persistence fails.
class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this._lib, this._drugs) : super(const LibraryState());
  final LibraryRepository _lib;
  final DrugRepository _drugs;

  Future<void> load() async {
    final r = await (
      _lib.favorites(),
      _lib.recents(),
      _lib.recentSearches(),
      _lib.frequentSearches(),
    ).wait;
    emit(
      LibraryState(
        favorites: r.$1,
        recents: r.$2,
        recentSearches: r.$3,
        frequentSearches: r.$4,
        loaded: true,
      ),
    );
  }

  // ── Saved ─────────────────────────────────────────────────────────────────

  Future<void> toggleFavorite(Product p) async {
    final before = state.favorites;
    final wasSaved = state.isFavorite(p.id);
    emit(
      state.copyWith(
        favorites: wasSaved
            ? before.where((e) => e.id != p.id).toList()
            : [p, ...before],
      ),
    );
    try {
      wasSaved ? await _lib.removeFavorite(p.id) : await _lib.addFavorite(p);
    } catch (_) {
      emit(
        state.copyWith(
          favorites: before,
          notice: Notice('Could not update saved drugs'.tr(), isError: true),
        ),
      );
    }
  }

  /// Re-saves a drug removed by mistake (SnackBar undo).
  Future<void> restore(Product p) async {
    if (!state.isFavorite(p.id)) await toggleFavorite(p);
  }

  Future<void> saveAll(Iterable<Product> items) async {
    final fresh = items.where((p) => !state.isFavorite(p.id)).toList();
    if (fresh.isEmpty) return;
    emit(state.copyWith(favorites: [...fresh, ...state.favorites]));
    for (final p in fresh) {
      await _lib.addFavorite(p);
    }
    emit(
      state.copyWith(
        notice: Notice('Saved {}'.tr(args: [drugCount(fresh.length)])),
      ),
    );
  }

  /// Pulls current prices for saved drugs, one at a time, while online.
  Future<void> refreshFavorites() async {
    if (state.refreshing || state.favorites.isEmpty) return;
    emit(state.copyWith(refreshing: true));
    for (final p in List.of(state.favorites)) {
      try {
        final fresh = await _drugs.refresh(p.id);
        if (fresh == null || isClosed) continue;
        await _lib.addFavorite(fresh);
        emit(
          state.copyWith(
            refreshing: true,
            favorites: [
              for (final e in state.favorites) e.id == p.id ? fresh : e,
            ],
          ),
        );
      } catch (_) {
        break; // offline or server error: keep what we have
      }
    }
    if (!isClosed) emit(state.copyWith(refreshing: false));
  }

  Future<void> clearFavorites() async {
    emit(state.copyWith(favorites: const []));
    await _lib.clearFavorites();
  }

  // ── Recently viewed ───────────────────────────────────────────────────────

  Future<void> viewed(Product p) async {
    emit(
      state.copyWith(
        recents: [
          p,
          ...state.recents.where((e) => e.id != p.id),
        ].take(LibraryRepository.maxRecents).toList(),
      ),
    );
    await _lib.pushRecent(p);
  }

  Future<void> clearRecents() async {
    emit(state.copyWith(recents: const []));
    await _lib.clearRecents();
  }

  // ── Search history ────────────────────────────────────────────────────────

  Future<void> recordSearch(String term) async {
    await _lib.recordSearch(term);
    await _reloadSearches();
  }

  Future<void> removeSearch(String term) async {
    emit(
      state.copyWith(
        recentSearches: state.recentSearches.where((t) => t != term).toList(),
        frequentSearches: state.frequentSearches
            .where((t) => t != term)
            .toList(),
      ),
    );
    await _lib.removeSearch(term);
  }

  Future<void> clearSearches() async {
    emit(state.copyWith(recentSearches: const [], frequentSearches: const []));
    await _lib.clearSearches();
  }

  Future<void> _reloadSearches() async {
    final r = await (_lib.recentSearches(), _lib.frequentSearches()).wait;
    if (!isClosed)
      emit(state.copyWith(recentSearches: r.$1, frequentSearches: r.$2));
  }
}
