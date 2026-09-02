import 'package:duckduckgo_search/duckduckgo_search.dart';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class DrugsApi {
  Future fetchApiDrugs({required String keyWord}) async {
    try {
      var request = await http.post(
        Uri.parse("https://dwaprices.com/routing.php"),
        body: {'searchq': keyWord, "order_by": "name ASC", "search": "0"},
      );

      var response = jsonDecode(request.body);
      return response;
    } catch (e) {
      log(e.toString());
      return "error $e";
    }
  }

  Future fetchAlternatives({required String keyWord}) async {
    try {
      var request = await http.post(
        Uri.parse("https://dwaprices.com/server.php"),
        body: {'getaltrz': keyWord},
      );
      var response = jsonDecode(request.body);
      return response;
    } catch (e) {
      log(e.toString());
      return "error $e";
    }
  }

  Future<String> fetchAltImage(String drugName) async {
    final search = DuckDuckGoSearch();

    final strictQuery = "$drugName Egypt pharmacy drug box";

    try {
      final images = await search.images(
        strictQuery,
        maxResults: 1,
        region: 'xa-ar',
        size: 'Medium',
      );

      if (images.isEmpty) {
        return "";
      }

      return images.first.image;
    } catch (e) {
      return "";
    }
  }
}
