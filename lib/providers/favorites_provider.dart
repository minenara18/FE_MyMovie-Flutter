import 'package:flutter/foundation.dart';
import 'package:my_movies/models/movie.dart';
import 'package:my_movies/services/favorites_service.dart';
import 'package:my_movies/services/tmdb_api_service.dart';

enum DetailStatus { idle, loading, success, error }

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._favoritesService, this._apiService);

  final FavoritesService _favoritesService;
  final TmdbApiService _apiService;

  List<Movie> _favorites = [];
  DetailStatus _detailStatus = DetailStatus.idle;
  Movie? _selectedMovie;
  String? _detailError;

  List<Movie> get favorites => _favorites;
  DetailStatus get detailStatus => _detailStatus;
  Movie? get selectedMovie => _selectedMovie;
  String? get detailError => _detailError;

  Future<void> loadFavorites() async {
    _favorites = _favoritesService.getAllFavorites();
    notifyListeners();
  }

  bool isFavorite(int movieId) => _favoritesService.isFavorite(movieId);

  Future<void> toggleFavorite(Movie movie) async {
    await _favoritesService.toggleFavorite(movie);
    _favorites = _favoritesService.getAllFavorites();
    notifyListeners();
  }

  Future<void> loadMovieDetail(int movieId) async {
    _detailStatus = DetailStatus.loading;
    _detailError = null;
    _selectedMovie = null;
    notifyListeners();

    try {
      _selectedMovie = await _apiService.getMovieDetail(movieId);
      _detailStatus = DetailStatus.success;
    } on ApiException catch (error) {
      _detailError = error.message;
      _detailStatus = DetailStatus.error;
    } catch (_) {
      _detailError = 'Gagal memuat detail film.';
      _detailStatus = DetailStatus.error;
    }

    notifyListeners();
  }

  void clearDetail() {
    _selectedMovie = null;
    _detailStatus = DetailStatus.idle;
    _detailError = null;
  }
}
