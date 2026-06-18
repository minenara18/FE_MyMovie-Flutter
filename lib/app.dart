import 'package:flutter/material.dart';
import 'package:my_movies/config/routes.dart';
import 'package:my_movies/providers/auth_provider.dart';
import 'package:my_movies/providers/favorites_provider.dart';
import 'package:my_movies/providers/movies_provider.dart';
import 'package:my_movies/providers/search_provider.dart';
import 'package:my_movies/services/favorites_service.dart';
import 'package:my_movies/services/tmdb_api_service.dart';
import 'package:provider/provider.dart';

class AppColors {
  static const crimson = Color(0xFFD32F2F); 
  static const scarlet = Color(0xFFE53935); 
  static const orange = Color(0xFFFF6F00); 
  static const amber = Color(0xFFFF8D23); 
  static const golden = Color(0xFFFFD600); 

  static const darkBg = Color.fromARGB(255, 15, 6, 0); 
  static const darkSurface = Color(0xFF2C1200); 
  static const darkCard = Color(0xFF3D1A00); 

  static const onDark = Color.fromARGB(255, 255, 252, 249); 
  static const onDarkMuted = Color(0xFFFFCC99); 
}

class MyMoviesApp extends StatelessWidget {
  const MyMoviesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = TmdbApiService();
    final favoritesService = FavoritesService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MoviesProvider(apiService)),
        ChangeNotifierProvider(create: (_) => SearchProvider(apiService)),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(favoritesService, apiService),
        ),
      ],
      child: MaterialApp(
        title: 'MyMovies',
        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          useMaterial3: true,
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: AppColors.scarlet,
                brightness: Brightness.light,
              ).copyWith(
                primary: AppColors.scarlet,
                secondary: AppColors.amber,
                tertiary: AppColors.golden,
                error: AppColors.crimson,
              ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.crimson,
            foregroundColor: AppColors.onDark,
            elevation: 0,
            centerTitle: false,
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: AppColors.crimson,
            indicatorColor: AppColors.amber,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: AppColors.darkBg);
              }
              return const IconThemeData(color: AppColors.onDark);
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: AppColors.onDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                );
              }
              return const TextStyle(color: AppColors.onDark, fontSize: 12);
            }),
          ),
          segmentedButtonTheme: SegmentedButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.scarlet;
                }
                return Colors.transparent;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.onDark;
                }
                return AppColors.scarlet;
              }),
              side: WidgetStateProperty.all(
                const BorderSide(color: AppColors.scarlet),
              ),
            ),
          ),
        ),

        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: AppColors.scarlet,
                brightness: Brightness.dark,
              ).copyWith(
                primary: AppColors.amber,
                secondary: AppColors.orange,
                tertiary: AppColors.golden,
                surface: AppColors.darkSurface,
                error: AppColors.crimson,
              ),
          scaffoldBackgroundColor: AppColors.darkBg,

          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.darkBg,
            foregroundColor: AppColors.onDark,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: AppColors.amber,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),

          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: AppColors.darkSurface,
            indicatorColor: AppColors.amber.withValues(alpha: 0.25),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: AppColors.amber);
              }
              return IconThemeData(
                color: AppColors.scarlet.withValues(alpha: 0.8),
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: AppColors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                );
              }
              return TextStyle(
                color: AppColors.onDark.withValues(alpha: 0.5),
                fontSize: 12,
              );
            }),
          ),

          cardTheme: const CardThemeData(
            color: AppColors.darkCard,
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),

          segmentedButtonTheme: SegmentedButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.onDark.withValues(alpha: 0.4);
                }
                return AppColors.darkSurface;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.onDark;
                }
                return AppColors.onDarkMuted;
              }),
              side: WidgetStateProperty.all(
                BorderSide(color: AppColors.scarlet.withValues(alpha: 0.5)),
              ),
            ),
          ),

          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.darkSurface,
            hintStyle: TextStyle(
              color: AppColors.scarlet.withValues(alpha: 0.5),
            ),
            prefixIconColor: AppColors.amber,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: BorderSide.none,
            ),
          ),

          iconTheme: const IconThemeData(color: AppColors.amber),

          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              color: AppColors.onDark,
              fontWeight: FontWeight.bold,
            ),
            headlineMedium: TextStyle(color: AppColors.onDark),
            bodyLarge: TextStyle(color: AppColors.onDark),
            bodyMedium: TextStyle(color: AppColors.onDarkMuted),
            labelLarge: TextStyle(
              color: AppColors.amber,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.login,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
