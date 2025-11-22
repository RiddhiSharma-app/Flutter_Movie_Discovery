import '../models/movie.dart';
import '../providers/movie_api.dart';

class MovieRepository {
  Future<(List<Movie>, int totalPages)> fetchPopular(int page) async {
    final data = await MovieApi.getPopular(page: page);
    final results = (data['results'] as List).map((e) => Movie.fromJson(e)).toList();
    final totalPages = (data['total_pages'] ?? 1) as int;
    return (results, totalPages);
  }

  Future<(List<Movie>, int totalPages)> search(String query, int page) async {
    final data = await MovieApi.searchMovies(query: query, page: page);
    final results = (data['results'] as List).map((e) => Movie.fromJson(e)).toList();
    final totalPages = (data['total_pages'] ?? 1) as int;
    return (results, totalPages);
  }
}
