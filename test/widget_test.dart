import 'package:flutter_test/flutter_test.dart';
import 'package:my_movies/app.dart';

void main() {
  testWidgets('MyMovies app shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyMoviesApp());
    await tester.pumpAndSettle();

    expect(find.text('MyMovies'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
