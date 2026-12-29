import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heer_beauty_saloon/customer/authentication/login_screen.dart';
import 'package:heer_beauty_saloon/customer/authentication/sign_up_screen.dart';
import 'package:heer_beauty_saloon/customer/authentication/welcome_screen.dart';
import 'package:heer_beauty_saloon/theme/heer_theme.dart';

void main() {
  Widget buildApp() {
    return MaterialApp(
      theme: HeerTheme.lightTheme,
      home: const WelcomeScreen(),
      routes: {
        '/staff-login': (_) => const Scaffold(
              body: Center(child: Text('Staff Login Destination')),
            ),
      },
    );
  }

  testWidgets('WelcomeScreen displays unified branding and actions', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());

    expect(find.text('HEER BEAUTY SALOON'), findsOneWidget);
    expect(find.text('Look Beautiful, Feel Confident.'), findsOneWidget);
    expect(find.text('Your Sanctuary of\nTimeless Beauty'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Staff / Admin Access'), findsOneWidget);

    expect(find.text('CUSTOMER LOGIN'), findsNothing);
    expect(find.text('ADMIN / STAFF LOGIN'), findsNothing);
  });

  testWidgets('Login button navigates to LoginScreen', (tester) async {
    await tester.pumpWidget(buildApp());

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Sign Up button navigates to SignUpScreen', (tester) async {
    await tester.pumpWidget(buildApp());

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.byType(SignUpScreen), findsOneWidget);
  });

  testWidgets('Staff / Admin Access navigates to /staff-login', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());

    await tester.tap(find.text('Staff / Admin Access'));
    await tester.pumpAndSettle();

    expect(find.text('Staff Login Destination'), findsOneWidget);
  });
}
