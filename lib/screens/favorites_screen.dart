import 'package:flutter/material.dart';
import 'package:my_movies/config/routes.dart';
import 'package:my_movies/providers/favorites_provider.dart';
import 'package:my_movies/widgets/empty_view.dart';
import 'package:my_movies/widgets/movie_grid.dart';
import 'package:provider/provider.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesProvider>().loadFavorites();
    });
  }

  void _openDetail(int movieId) {
    Navigator.pushNamed(context, AppRoutes.detail, arguments: movieId);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().favorites;

    if (favorites.isEmpty) {
      return const EmptyView(
        message: 'Belum ada film favorit.\nTekan ikon hati di halaman detail.',
        icon: Icons.favorite_border,
      );
    }

    return MovieGrid(
      movies: favorites,
      onMovieTap: (movie) => _openDetail(movie.id),
    );
  }
}
