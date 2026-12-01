import 'package:go_router/go_router.dart';
import 'package:myanime_1/pages/fav_page.dart';
import 'package:myanime_1/pages/home_page.dart';
import 'package:myanime_1/pages/login_page.dart';
import 'package:myanime_1/services/auth_service.dart';

/// Home and Favourites are plain GoRoutes (no ShellRoute), so Part C's tests work.
final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  // When the login state changes, GoRouter runs the redirect again.
  refreshListenable: AuthService.instance,
  redirect: (context, state) {
    final loggedIn = AuthService.instance.isLoggedIn;
    final onLogin = state.matchedLocation == '/login';

    if (!loggedIn && !onLogin) return '/login';
    if (loggedIn && onLogin) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/fav', builder: (context, state) => const FavPage()),
  ],
);
