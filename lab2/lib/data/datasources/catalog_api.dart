import 'dart:convert';

import 'package:http/http.dart' as http;

class CatalogApi {
  CatalogApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static final feedUri = Uri.parse(
    'https://test-api-jlbn.onrender.com/lab2026/v1/feed',
  );
  static final detailsUri = Uri.parse(
    'https://test-api-jlbn.onrender.com/lab2026/v1/feed/details',
  );

  Future<Map<String, dynamic>> getFeed() => _get(feedUri);
  Future<Map<String, dynamic>> getDetails() => _get(detailsUri);

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode} pentru $uri');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
