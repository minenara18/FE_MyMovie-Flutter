import 'package:dio/dio.dart';
import 'package:my_movies/config/api_config.dart';
import 'package:my_movies/models/movie.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TmdbApiService {
  TmdbApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  Map<String, dynamic> get _queryParams => {'api_key': ApiConfig.apiKey};

  Future<List<Movie>> getPopularMovies() async {
    return _fetchMovieList('/movie/popular');
  }

  Future<List<Movie>> getNowPlayingMovies() async {
    return _fetchMovieList('/movie/now_playing');
  }

  Future<List<Movie>> searchMovies(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/search/movie',
        queryParameters: {
          ..._queryParams,
          'query': query.trim(),
          'include_adult': false,
        },
      );

      final results = response.data?['results'] as List<dynamic>? ?? [];
      return results
          .map((item) => Movie.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  Future<Movie> getMovieDetail(int movieId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/movie/$movieId',
        queryParameters: _queryParams,
      );

      return Movie.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  Future<List<Movie>> _fetchMovieList(String path) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: _queryParams,
      );

      final results = response.data?['results'] as List<dynamic>? ?? [];
      return results
          .map((item) => Movie.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  ApiException _mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ApiException('Koneksi timeout. Periksa jaringan Anda.');
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException('Tidak ada koneksi internet.');
    }

    final statusCode = error.response?.statusCode;
    if (statusCode == 401) {
      return ApiException('API Key tidak valid. Periksa ApiConfig.apiKey.');
    }

    if (statusCode == 404) {
      return ApiException('Data tidak ditemukan.');
    }

    return ApiException('Terjadi kesalahan saat memuat data.');
  }
}
