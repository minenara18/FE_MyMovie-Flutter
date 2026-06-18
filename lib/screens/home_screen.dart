import 'package:flutter/material.dart';
import 'package:my_movies/config/routes.dart';
import 'package:my_movies/providers/movies_provider.dart';
import 'package:my_movies/widgets/empty_view.dart';
import 'package:my_movies/widgets/error_view.dart';
import 'package:my_movies/widgets/loading_view.dart';
import 'package:my_movies/widgets/movie_grid.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MoviesProvider>().loadMovies();
    });
  }

  void _openDetail(int movieId) {
    Navigator.pushNamed(context, AppRoutes.detail, arguments: movieId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MoviesProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Populer')),
              ButtonSegment(value: 1, label: Text('Sedang Tayang')),
            ],
            selected: {provider.selectedTab},
            onSelectionChanged: (selection) {
              provider.setSelectedTab(selection.first);
            },
          ),
        ),
        Expanded(
          child: switch (provider.status) {
            MoviesStatus.loading || MoviesStatus.idle =>
              const LoadingView(message: 'Memuat daftar film...'),
            MoviesStatus.error => ErrorView(
                message: provider.errorMessage ?? 'Terjadi kesalahan.',
                onRetry: provider.loadMovies,
              ),
            MoviesStatus.success =>
              provider.displayedMovies.isEmpty
                  ? const EmptyView(message: 'Belum ada film tersedia.')
                  : MovieGrid(
                      movies: provider.displayedMovies,
                      onMovieTap: (movie) => _openDetail(movie.id),
                    ),
          },
        ),
      ],
    );
  }
}
