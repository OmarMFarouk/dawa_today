import 'dart:async';

import 'package:dawa_today/data/models/product.dart';
import 'package:dawa_today/data/repos/drug_repository.dart';
import 'package:dawa_today/features/search/search_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

Product _p(int id) => Product(id: id, name: 'Drug $id', price: id.toDouble());

class _FakeRepo implements DrugRepository {
  final calls = <String>[];
  final controllers = <String, StreamController<Cached<List<Product>>>>{};

  @override
  Stream<Cached<List<Product>>> search(String q) {
    calls.add(q);
    return (controllers[q] = StreamController()).stream;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void main() {
  const wait = Duration(milliseconds: 40);

  test('debounces typing into a single request', () async {
    final repo = _FakeRepo();
    final cubit = SearchCubit(repo, debounce: const Duration(milliseconds: 10));
    cubit
      ..onChanged('pa')
      ..onChanged('pan')
      ..onChanged('pana');
    await Future<void>.delayed(wait);
    expect(repo.calls, ['pana']);
    await cubit.close();
  });

  test('a late response for an old query is ignored', () async {
    final repo = _FakeRepo();
    final cubit = SearchCubit(repo, debounce: const Duration(milliseconds: 5));
    cubit.submit('first');
    cubit.submit('second');
    repo.controllers['second']!.add(Cached([_p(2)], DataSource.network));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    repo.controllers['first']!.add(Cached([_p(1)], DataSource.network));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(cubit.state.results.single.id, 2);
    expect(cubit.state.status, SearchStatus.success);
    await cubit.close();
  });

  test('cached rows show immediately, then network replaces them', () async {
    final repo = _FakeRepo();
    final cubit = SearchCubit(repo);
    cubit.submit('abc');
    repo.controllers['abc']!.add(Cached([_p(1)], DataSource.cache));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(cubit.state.status, SearchStatus.loading); // still refreshing
    expect(cubit.state.results.length, 1); // but rows are already visible
    repo.controllers['abc']!.add(Cached([_p(1), _p(2)], DataSource.network));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(cubit.state.status, SearchStatus.success);
    expect(cubit.state.results.length, 2);
    await cubit.close();
  });

  test('filters and sorts without refetching', () {
    final s = SearchState(
      results: [_p(3), Product(id: 1, name: 'B', price: 1, shortage: true), _p(2)],
      sort: SortMode.priceLow,
      filters: const SearchFilters(stock: StockFilter.available),
    );
    expect(s.visible.map((e) => e.id), [2, 3]);
  });
}
