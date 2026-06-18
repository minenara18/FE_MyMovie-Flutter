import 'package:flutter/material.dart';
import 'package:my_movies/screens/detail_screen.dart';
import 'package:my_movies/screens/favorites_screen.dart';
import 'package:my_movies/screens/home_screen.dart';
import 'package:my_movies/screens/login_screen.dart';
import 'package:my_movies/screens/main_shell_screen.dart';
import 'package:my_movies/screens/search_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/';
  static const String main = '/main';
  static const String home = '/home';
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String detail = '/detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case main:
        return MaterialPageRoute(builder: (_) => const MainShellScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case search:
        return MaterialPageRoute(builder: (_) => const SearchScreen());
      case favorites:
        return MaterialPageRoute(builder: (_) => const FavoritesScreen());
      case detail:
        final movieId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => DetailScreen(movieId: movieId),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Halaman tidak ditemukan')),
          ),
        );
    }
  }
}
