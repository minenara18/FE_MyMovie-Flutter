import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_movies/models/movie.dart';

class FavoritesService {
  static const String boxName = 'favorites_box';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<Map>(boxName);
    }
  }

  Box<Map> get _box => Hive.box<Map>(boxName);

  List<Movie> getAllFavorites() {
    return _box.values
        .map((item) => Movie.fromJson(Map<String, dynamic>.from(item)))
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));
  }

  bool isFavorite(int movieId) => _box.containsKey(movieId);

  Future<void> addFavorite(Movie movie) async {
    await _box.put(movie.id, movie.toJson());
  }

  Future<void> removeFavorite(int movieId) async {
    await _box.delete(movieId);
  }

  Future<void> toggleFavorite(Movie movie) async {
    if (isFavorite(movie.id)) {
      await removeFavorite(movie.id);
    } else {
      await addFavorite(movie);
    }
  }
}
