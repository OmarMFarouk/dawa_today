import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:duckduckgo_search/duckduckgo_search.dart';
import 'package:http/http.dart' as http;

import '../models/product.dart';

enum ApiFailure { offline, server }

class ApiException implements Exception {
  const ApiException(this.kind, [this.message]);
  final ApiFailure kind;
  final String? message;
  @override
  String toString() => 'ApiException($kind, $message)';
}

/// Thin HTTP client for dwaprices.com. Returns typed products and throws
/// [ApiException]; it never caches (see DrugRepository).
class DrugsApi {
  DrugsApi(this._client);
  final http.Client _client;

  static const _timeout = Duration(seconds: 12);
  static const _searchEndpoints = ['routing-new.php', 'routing.php'];

  Future<List<Product>> search(String keyword) async {
    final body = {'searchq': keyword, 'order_by': 'name ASC', 'search': '0'};
    // Newest endpoint first; the legacy one is the fallback. An empty reply
    // counts as a failure so the next endpoint gets its turn.
    ApiException? last;
    for (final file in _searchEndpoints) {
      try {
        final r = await _post(file, body);
        if (r is! Map || r['success'] == false || r['data'] == null) {
          return const [];
        }
        return _parse(r['data'] as List);
      } on ApiException catch (e) {
        last = e;
      }
    }
    throw last!;
  }

  Future<List<Product>> alternatives(String category) async {
    final r = await _post('server.php', {'getaltrz': category});
    return r is List ? _parse(r) : const [];
  }

  List<Product> _parse(List raw) {
    final out = <Product>[];
    for (final item in raw) {
      try {
        out.add(Product.fromApi(item as Map<String, dynamic>));
      } catch (_) {
        // Skip malformed rows rather than failing the whole page.
      }
    }
    return out;
  }

  Future<dynamic> _post(String file, Map<String, String> body) async {
    try {
      final res = await _client
          .post(Uri.parse('https://dwaprices.com/$file'), body: body)
          .timeout(_timeout);
      if (res.statusCode != 200) {
        throw ApiException(ApiFailure.server, 'HTTP ${res.statusCode}');
      }
      return jsonDecode(res.body);
    } on SocketException {
      throw const ApiException(ApiFailure.offline);
    } on TimeoutException {
      throw const ApiException(ApiFailure.offline);
    } on http.ClientException {
      throw const ApiException(ApiFailure.offline);
    } on FormatException {
      throw const ApiException(ApiFailure.server, 'Bad response');
    }
  }

  /// Best-effort box photo for drugs the API has no image for.
  Future<String?> fallbackImage(String drugName) async {
    try {
      final images = await DuckDuckGoSearch().images(
        '$drugName Egypt pharmacy drug box',
        maxResults: 1,
        region: 'xa-ar',
        size: 'Medium',
      );
      return images.isEmpty ? null : images.first.image;
    } catch (_) {
      return null;
    }
  }
}
