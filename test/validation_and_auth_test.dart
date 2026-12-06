import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guaranteed_app/core/models/app_user.dart';
import 'package:guaranteed_app/core/repositories/auth_repository.dart';
import 'package:guaranteed_app/features/auth/bloc/auth_bloc.dart';
import 'package:guaranteed_app/core/widgets/guaranteed_button.dart';
import 'package:guaranteed_app/core/widgets/guaranteed_text_field.dart';
import 'package:guaranteed_app/features/auth/sign_up_screen.dart';

void main() {
  group('Guaranteed Widgets & Validation Tests (Lab 4)', () {
    testWidgets('GuaranteedButton displays label and responds to taps', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuaranteedButton(
              label: 'Submit',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Submit'), findsOneWidget);
      await tester.tap(find.text('Submit'));
      expect(tapped, isTrue);
    });

    testWidgets(
      'GuaranteedButton shows loader and ignores taps when isLoading is true',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: GuaranteedButton(
                label: 'Submit',
                isLoading: true,
                onPressed: () => tapped = true,
              ),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Submit'), findsNothing);
        await tester.tap(find.byType(GuaranteedButton));
        expect(tapped, isFalse);
      },
    );

    testWidgets('GuaranteedTextField performs validation properly in Form', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: GuaranteedTextField(
                label: 'Test Email',
                controller: controller,
                hint: 'test@example.com',
                icon: Icons.email,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'This field is required';
                  if (!val.contains('@'))
                    return 'Please enter a valid email address';
                  return null;
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test Email'), findsOneWidget);

      // Trigger validation on empty field
      formKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text('This field is required'), findsOneWidget);

      // Enter invalid email
      await tester.enterText(find.byType(TextFormField), 'invalid-email');
      formKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address'), findsOneWidget);

      // Enter valid email
      await tester.enterText(find.byType(TextFormField), 'test@domain.com');
      formKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address'), findsNothing);
      expect(find.text('This field is required'), findsNothing);
    });

    testWidgets(
      'SignUpScreen displays all required fields for Lab 4 and validates',
      (tester) async {
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          BlocProvider(
            create: (_) => AuthBloc(_FakeAuthRepository()),
            child: const MaterialApp(home: SignUpScreen()),
          ),
        );

        expect(find.text('Create account'), findsOneWidget);
        expect(find.text('Name'), findsOneWidget);
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Confirm password'), findsOneWidget);
        expect(find.text('Sign Up'), findsOneWidget);

        // Scroll to button and tap with empty fields
        await tester.ensureVisible(
          find.widgetWithText(GuaranteedButton, 'Sign Up'),
        );
        await tester.tap(find.widgetWithText(GuaranteedButton, 'Sign Up'));
        await tester.pumpAndSettle();

        expect(find.text('Please enter your name'), findsOneWidget);
        expect(find.text('Please enter your email address'), findsOneWidget);
        expect(find.text('Please enter a password'), findsOneWidget);
        expect(find.text('Please confirm your password'), findsOneWidget);
      },
    );
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  AppUser? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
