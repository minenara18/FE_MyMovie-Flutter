import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_movies/config/api_config.dart';
import 'package:my_movies/providers/favorites_provider.dart';
import 'package:my_movies/widgets/error_view.dart';
import 'package:my_movies/widgets/loading_view.dart';
import 'package:provider/provider.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.movieId});

  final int movieId;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesProvider>().loadMovieDetail(widget.movieId);
    });
  }

  String _formatDate(String date) {
    if (date.isEmpty) {
      return '-';
    }
    try {
      return DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoritesProvider>();

    return Scaffold(
      body: switch (provider.detailStatus) {
        DetailStatus.loading || DetailStatus.idle =>
          const LoadingView(message: 'Memuat detail film...'),
        DetailStatus.error => ErrorView(
            message: provider.detailError ?? 'Terjadi kesalahan.',
            onRetry: () =>
                provider.loadMovieDetail(widget.movieId),
          ),
        DetailStatus.success => _buildContent(context, provider),
      },
    );
  }

  Widget _buildContent(BuildContext context, FavoritesProvider provider) {
    final movie = provider.selectedMovie!;
    final colorScheme = Theme.of(context).colorScheme;
    final isFavorite = provider.isFavorite(movie.id);
    final imagePath = movie.backdropPath ?? movie.posterPath;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            background: imagePath != null
                ? CachedNetworkImage(
                    imageUrl: '${ApiConfig.imageBaseUrlOriginal}$imagePath',
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.movie_outlined, size: 64),
                    ),
                  )
                : Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.movie_outlined, size: 64),
                  ),
          ),
          actions: [
            IconButton(
              onPressed: () => provider.toggleFavorite(movie),
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
              ),
              tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      avatar: Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      label: Text(movie.voteAverage.toStringAsFixed(1)),
                    ),
                    const SizedBox(width: 8),
                    if (movie.releaseDate.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.calendar_today, size: 16),
                        label: Text(_formatDate(movie.releaseDate)),
                      ),
                  ],
                ),
                if (movie.genreLabel.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Genre',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(movie.genreLabel),
                ],
                if (movie.runtime != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Durasi',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text('${movie.runtime} menit'),
                ],
                const SizedBox(height: 16),
                Text(
                  'Sinopsis',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  movie.overview.isNotEmpty
                      ? movie.overview
                      : 'Sinopsis belum tersedia.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
