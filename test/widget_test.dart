import 'package:flutter_test/flutter_test.dart';
import 'package:shakti_hormann_hr/app/app_dependencies.dart';
import 'package:shakti_hormann_hr/core/storage/session_storage.dart';
import 'package:shakti_hormann_hr/main.dart';

class _MemoryStorage extends SessionStorage {
  SessionCredentials? _credentials;

  @override
  Future<void> save(SessionCredentials credentials) async {
    _credentials = credentials;
  }

  @override
  Future<SessionCredentials?> read() async => _credentials;

  @override
  Future<void> clear() async {
    _credentials = null;
  }
}

void main() {
  testWidgets('App starts on the login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      HormannApp(
        dependencies: AppDependencies(storage: _MemoryStorage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('USERNAME'), findsOneWidget);
    expect(find.text('PASSWORD'), findsOneWidget);
    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(find.text('HR Management'), findsOneWidget);
    expect(find.text('Your people and workday in one place.'), findsOneWidget);
    expect(find.text('Hello, Ananya'), findsNothing);
  });
}
