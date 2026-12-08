import 'package:go_router/go_router.dart';

import 'data/data.dart';
import 'pages/invoice_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/splash_page.dart';
import 'services/auth_service.dart';

/// Decides where an address should go, based on whether you are signed in.
String? _guard(_, GoRouterState state) {
  final path = state.matchedLocation;

  switch (auth.status) {
    case AuthStatus.unknown:
      auth.restore(); // checks the cookie once; this guard runs again when it finishes
      return path == '/splash' ? null : '/splash';
    case AuthStatus.signedOut:
      return path == '/login' || path == '/register' ? null : '/login';
    case AuthStatus.signedIn:
      if (path == '/login' || path == '/register' || path == '/splash')
        return '/';
      return null;
  }
}

GoRouter buildRouter(InvoiceRepository repo) => GoRouter(
      refreshListenable: auth,
      redirect: _guard,
      routes: [
        GoRoute(
            path: '/splash',
            builder: (_, __) => const SplashPage()), // only seen briefly
        GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
        GoRoute(path: '/', builder: (_, __) => InvoicePage(repo: repo)),
      ],
    );
