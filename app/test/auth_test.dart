// Auth screen with the fake auth service: validation, wrong password, sign-in, create account.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:njia_careers/app/app.dart';
import 'package:njia_careers/app/theme.dart';
import 'package:njia_careers/data/auth_service.dart';
import 'package:njia_careers/features/auth/auth_view.dart';
import 'package:njia_careers/features/profile/profile_sections.dart';
import 'package:njia_careers/preview/fakes.dart';

Future<void> pumpApp(WidgetTester tester, {Size size = const Size(1400, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(overrides: previewOverrides(signedIn: false), child: const NjiaApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the pitch and the sign-in form', (tester) async {
    await pumpApp(tester);
    expect(find.text('Plan the path to the job you want.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('validates email and password', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('eye icon shows and hides the password', (tester) async {
    await pumpApp(tester);
    bool obscured() => tester.widget<TextField>(find.descendant(of: find.byType(TextFormField).at(1), matching: find.byType(TextField))).obscureText;
    expect(obscured(), isTrue);
    await tester.tap(find.byKey(const Key('toggle-password')));
    await tester.pump();
    expect(obscured(), isFalse);
    await tester.tap(find.byKey(const Key('toggle-password')));
    await tester.pump();
    expect(obscured(), isTrue);
  });

  testWidgets('wrong password shows the auth error', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'aminata.kamara@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'nope');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-error')), findsOneWidget);
    expect(find.text('Email or password is wrong.'), findsOneWidget);
  });

  testWidgets('sign in lands on the cockpit', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'aminata.kamara@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'prototype');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Head of Department · Deutsche Bank'), findsWidgets); // goal switcher in the nav
  });

  testWidgets('create account needs the terms checkbox, then signs in', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Create account').first);
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Fatmata Sesay');
    await tester.enterText(find.byType(TextFormField).at(1), 'fatmata@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'longpassword');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Please agree to the privacy policy.'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsNothing);
    expect(find.text('Add your first goal'), findsOneWidget); // new user, no goals yet
  });

  testWidgets('narrow layout stacks the pitch above the form', (tester) async {
    await pumpApp(tester, size: const Size(400, 900));
    expect(find.text('Plan the path to the job you want.'), findsOneWidget);
    expect(find.text('Tell us your dream job'), findsNothing); // steps hidden ≤ 860 px
  });

  testWidgets('only enabled social logins show; Google is the default', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('social-google')), findsOneWidget);
    expect(find.byKey(const Key('social-facebook')), findsNothing);
    expect(find.byKey(const Key('social-apple')), findsNothing);
    expect(find.text('By continuing with Google, you agree to the privacy policy.'), findsOneWidget);
  });

  testWidgets('Google login lands on the cockpit', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('social-google')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Head of Department · Deutsche Bank'), findsWidgets);
  });

  for (final width in [1400.0, 360.0]) {
    testWidgets('all three social logins fit at $width px', (tester) async {
      // The real app font: the test font is much wider and would overflow at phone width.
      final font = FontLoader('Plus Jakarta Sans');
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
      }
      await tester.runAsync(font.load);
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: previewOverrides(signedIn: false),
        child: MaterialApp(theme: njiaTheme(Brightness.light), home: const AuthView(social: SocialProvider.values)),
      ));
      await tester.pumpAndSettle();
      for (final p in SocialProvider.values) {
        expect(find.text('Continue with ${p.label}', skipOffstage: false), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  test('build flag: known names only, fixed order', () {
    expect(SocialProvider.parse('google'), [SocialProvider.google]);
    expect(SocialProvider.parse(' Apple, facebook,google,x'), SocialProvider.values);
    expect(SocialProvider.parse(''), isEmpty);
  });

  test('social login errors are readable', () {
    expect(FirebaseAuthService.messageFor('popup-closed-by-user'), 'Sign-in was cancelled.');
    expect(FirebaseAuthService.messageFor('account-exists-with-different-credential'), contains('already have an account'));
    expect(FirebaseAuthService.messageFor('popup-blocked'), contains('pop-ups'));
  });

  testWidgets('no password form for accounts that only use a social login', (tester) async {
    Future<void> pump(SecuritySection s) => tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: s))));
    await pump(SecuritySection(onChangePassword: (_) async {}, hasPassword: false, social: const ['Google']));
    expect(find.text('You sign in with Google.'), findsOneWidget);
    expect(find.text('Change password'), findsNothing);
    await pump(SecuritySection(onChangePassword: (_) async {}));
    expect(find.text('Change password'), findsOneWidget);
  });
}
