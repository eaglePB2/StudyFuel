import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/profile/change_password_screen.dart';
import 'package:studyfuel/features/profile/data/faq.dart';
import 'package:studyfuel/features/profile/data/faq_repository.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';
import 'package:studyfuel/features/profile/data/profile_stats.dart';
import 'package:studyfuel/features/profile/edit_profile_screen.dart';
import 'package:studyfuel/features/profile/faq_screen.dart';
import 'package:studyfuel/features/profile/profile_screen.dart';
import 'package:studyfuel/features/profile/providers/profile_providers.dart';
import 'package:studyfuel/features/profile/providers/theme_mode_notifier.dart';

import 'browse_harness.dart';
import 'cart_support.dart';
import 'profile_fixtures.dart';
import 'session_overrides.dart';

/// A phone-wide view tall enough that a whole page is built.
const tall = Size(360, 2400);

/// A [ProfileRepository] whose every call is replaced by a test; calls are
/// recorded in [calls].
class FakeProfileRepo extends ProfileRepository {
  FakeProfileRepo() : super(Dio());

  Future<User> Function(String name, String? phone) onUpdate =
      (name, phone) async => profileUser(name: name, phone: phone);
  Future<void> Function(String current, String password, String confirmation)
  onPassword = (_, _, _) async {};
  Future<User> Function(String path, String filename) onUpload =
      (_, _) async => profileUser(avatar: avatarUrl);
  Future<User> Function() onRemove = () async => profileUser();
  Future<ProfileStats> Function() onStats = () async =>
      ProfileStats.fromJson(statsJson()['data'] as Map<String, dynamic>);

  final calls = <String>[];

  @override
  Future<User> updateProfile({required String name, required String? phone}) {
    calls.add('update $name $phone');
    return onUpdate(name, phone);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    calls.add('password');
    return onPassword(currentPassword, password, passwordConfirmation);
  }

  @override
  Future<User> uploadAvatar({required String path, required String filename}) {
    calls.add('upload $filename');
    return onUpload(path, filename);
  }

  @override
  Future<User> removeAvatar() {
    calls.add('remove');
    return onRemove();
  }

  @override
  Future<ProfileStats> stats() {
    calls.add('stats');
    return onStats();
  }
}

/// A [FaqRepository] with no cache whose fetch is [onFetch].
class FakeFaqRepo extends FaqRepository {
  FakeFaqRepo(SharedPreferences prefs, this.onFetch) : super(Dio(), prefs);

  Future<List<FaqCategory>> Function() onFetch;
  var fetches = 0;

  @override
  Future<List<FaqCategory>> fetch() {
    fetches++;
    return onFetch();
  }
}

class _App extends ConsumerWidget {
  const _App(this.router, this.textScale);

  final GoRouter router;
  final double textScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    theme: SfTheme.light(),
    darkTheme: SfTheme.dark(),
    themeMode: ref.watch(themeModeProvider),
    routerConfig: router,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
  );
}

/// Pumps the Profile tab as `/` with the real edit / password / FAQ routes
/// on top of it, signed in as [user], the API answered by [repo]. [prefs] is
/// the stored shared_preferences content (e.g. the theme mode); [picker]
/// replaces the photo picker.
Future<GoRouter> pumpProfile(
  WidgetTester tester,
  FakeProfileRepo repo, {
  User? user,
  Size size = portrait,
  double textScale = 1.0,
  Map<String, Object> prefs = const {},
  PickImage? picker,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: Routes.studentProfileEdit,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: Routes.studentProfilePassword,
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: Routes.studentProfileFaq,
        builder: (_, _) => const FaqScreen(),
      ),
      GoRoute(
        path: Routes.merchantProfileEdit,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: Routes.merchantProfilePassword,
        builder: (_, _) => const ChangePasswordScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await testPrefs(prefs)),
        sessionIs(SessionSignedIn(user ?? profileUser())),
        profileRepositoryProvider.overrideWithValue(repo),
        if (picker != null) imagePickerProvider.overrideWithValue(picker),
        ...overrides,
      ],
      child: _App(router, textScale),
    ),
  );
  await settle(tester);
  return router;
}

/// Pushes [path] on [router] and waits for the transition.
Future<void> openPage(WidgetTester tester, GoRouter router, String path) async {
  unawaited(router.push<void>(path));
  await pumpTransition(tester);
}

/// Runs a route / sheet / snackbar animation to its end.
Future<void> pumpTransition(WidgetTester tester) async {
  await settle(tester);
  await tester.pump(const Duration(milliseconds: 400));
}

/// Taps [target] and waits for what it starts.
Future<void> tapAndWait(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await pumpTransition(tester);
}

/// The text input of the [SfTextField] labelled [label].
Finder fieldOf(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is SfTextField && w.label == label),
  matching: find.byType(TextField),
);

/// Types [text] into the field labelled [label].
Future<void> typeIn(WidgetTester tester, String label, String text) async {
  await tester.enterText(fieldOf(label), text);
  await tester.pump();
}

/// The provider container of the pumped app.
ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// The signed-in user now.
User? sessionUser(WidgetTester tester) =>
    containerOf(tester).read(sessionProvider).user;
