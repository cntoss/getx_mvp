import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/features/app/app_initializer.dart';
import 'package:getx_mvp_template/features/app/my_app.dart';
import 'package:getx_mvp_template/features/auth/presentation/screens/login_screen.dart';
import 'package:getx_mvp_template/features/home/presentation/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the whole app the way a user would, on the fake repositories.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    // The connectivity plugin has no platform side in tests.
    for (final name in const [
      'dev.fluttercommunity.plus/connectivity',
      'dev.fluttercommunity.plus/connectivity_status',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (call) async => null);
    }
  });

  tearDown(Get.reset);

  /// Start-up talks to platform plugins, which need real time to answer, so
  /// it runs outside the test's fake clock.
  Future<void> startApp(WidgetTester tester) async {
    await tester.runAsync(AppInitializer.init);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'dev@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
  }

  testWidgets('log in, add a record, then log out', (tester) async {
    await startApp(tester);

    // No stored session, so the splash screen hands over to login.
    expect(find.byType(LoginScreen), findsOneWidget);

    await logIn(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Note 1'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Buy milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('dev@example.com'), findsOneWidget);

    await tester.tap(find.text('Log out').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a wrong password keeps the user on the login screen', (
    tester,
  ) async {
    await startApp(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'dev@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Invalid email or password'), findsOneWidget);
  });

  testWidgets('an empty form shows validation errors and does not log in', (
    tester,
  ) async {
    await startApp(tester);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
