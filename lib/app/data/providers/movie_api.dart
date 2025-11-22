import 'dart:convert';
import 'package:http/http.dart' as http;

class MovieApi {
  static const String _apiKey = '1bf66ca52e88f57611cf7499954c3f9b';
  static const String _base = 'https://api.themoviedb.org/3';

  static Future<Map<String, dynamic>> getPopular({int page = 1}) async {
    final uri = Uri.parse('$_base/movie/popular?api_key=$_apiKey&page=$page');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Popular fetch failed (${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> searchMovies({
    required String query,
    int page = 1,
  }) async {
    final uri = Uri.parse(
      '$_base/search/movie?api_key=$_apiKey&query=${Uri.encodeQueryComponent(query)}&page=$page',
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Search fetch failed (${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
