import 'package:flutter/foundation.dart';
import 'package:my_movies/models/movie.dart';
import 'package:my_movies/services/tmdb_api_service.dart';

enum MoviesStatus { idle, loading, success, error }

class MoviesProvider extends ChangeNotifier {
  MoviesProvider(this._apiService);

  final TmdbApiService _apiService;

  MoviesStatus _status = MoviesStatus.idle;
  String? _errorMessage;
  List<Movie> _popularMovies = [];
  List<Movie> _nowPlayingMovies = [];
  int _selectedTab = 0;

  MoviesStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<Movie> get popularMovies => _popularMovies;
  List<Movie> get nowPlayingMovies => _nowPlayingMovies;
  int get selectedTab => _selectedTab;

  List<Movie> get displayedMovies =>
      _selectedTab == 0 ? _popularMovies : _nowPlayingMovies;

  Future<void> loadMovies() async {
    _status = MoviesStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getPopularMovies(),
        _apiService.getNowPlayingMovies(),
      ]);

      _popularMovies = results[0];
      _nowPlayingMovies = results[1];
      _status = MoviesStatus.success;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _status = MoviesStatus.error;
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar film.';
      _status = MoviesStatus.error;
    }

    notifyListeners();
  }

  void setSelectedTab(int index) {
    if (_selectedTab == index) {
      return;
    }
    _selectedTab = index;
    notifyListeners();
  }
}
