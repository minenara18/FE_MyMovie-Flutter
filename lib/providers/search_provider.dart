import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:my_movies/models/movie.dart';
import 'package:my_movies/services/tmdb_api_service.dart';

enum SearchStatus { idle, loading, success, error }

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._apiService);

  final TmdbApiService _apiService;

  SearchStatus _status = SearchStatus.idle;
  String? _errorMessage;
  List<Movie> _results = [];
  String _query = '';
  Timer? _debounce;

  SearchStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<Movie> get results => _results;
  String get query => _query;

  void search(String value) {
    _query = value;
    _debounce?.cancel();

    if (value.trim().isEmpty) {
      _results = [];
      _status = SearchStatus.idle;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      _status = SearchStatus.loading;
      _errorMessage = null;
      notifyListeners();

      try {
        _results = await _apiService.searchMovies(value);
        _status = SearchStatus.success;
      } on ApiException catch (error) {
        _errorMessage = error.message;
        _status = SearchStatus.error;
      } catch (_) {
        _errorMessage = 'Gagal mencari film.';
        _status = SearchStatus.error;
      }

      notifyListeners();
    });
  }

  void clear() {
    _debounce?.cancel();
    _query = '';
    _results = [];
    _status = SearchStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
