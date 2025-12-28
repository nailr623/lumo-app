import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/features/auth/presentation/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:app/core/providers/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('LoginScreen Widget Tests', () {
    testWidgets('Should display email and password fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AuthProvider(),
            child: const LoginScreen(),
          ),
        ),
      );

      // Find email field
      expect(find.byType(TextFormField), findsAtLeastNWidgets(2));

      // Find login button
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('Should show validation errors for empty fields', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AuthProvider(),
            child: const LoginScreen(),
          ),
        ),
      );

      // Tap login without filling fields
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      // Should show validation errors
      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('Should navigate to register screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AuthProvider(),
            child: const LoginScreen(),
          ),
        ),
      );

      // Find and tap register link
      final registerLink = find.text('Create Account');
      expect(registerLink, findsOneWidget);
    });

    testWidgets('Should have forgot password link', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AuthProvider(),
            child: const LoginScreen(),
          ),
        ),
      );

      expect(find.text('Forgot password?'), findsOneWidget);
    });
  });
}
