import 'package:flutter/material.dart';
import 'package:my_movies/config/routes.dart';
import 'package:my_movies/providers/search_provider.dart';
import 'package:my_movies/widgets/empty_view.dart';
import 'package:my_movies/widgets/error_view.dart';
import 'package:my_movies/widgets/loading_view.dart';
import 'package:my_movies/widgets/movie_grid.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  void _openDetail(BuildContext context, int movieId) {
    Navigator.pushNamed(context, AppRoutes.detail, arguments: movieId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: 'Cari film berdasarkan judul...',
            leading: const Icon(Icons.search),
            trailing: provider.query.isNotEmpty
                ? [
                    IconButton(
                      onPressed: provider.clear,
                      icon: const Icon(Icons.clear),
                    ),
                  ]
                : null,
            onChanged: provider.search,
          ),
        ),
        Expanded(
          child: switch (provider.status) {
            SearchStatus.idle when provider.query.isEmpty =>
              const EmptyView(
                message: 'Ketik judul film untuk mulai mencari.',
                icon: Icons.search,
              ),
            SearchStatus.loading => const LoadingView(message: 'Mencari film...'),
            SearchStatus.error => ErrorView(
                message: provider.errorMessage ?? 'Terjadi kesalahan.',
                onRetry: () => provider.search(provider.query),
              ),
            SearchStatus.success || SearchStatus.idle =>
              provider.results.isEmpty
                  ? const EmptyView(message: 'Film tidak ditemukan.')
                  : MovieGrid(
                      movies: provider.results,
                      onMovieTap: (movie) => _openDetail(context, movie.id),
                    ),
          },
        ),
      ],
    );
  }
}
