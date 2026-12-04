import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/authentication/presentation/bloc/auth_state.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dashboard/presentation/pages/feedback_details_page.dart';
import '../../features/export/presentation/pages/export_page.dart';
import '../../features/feedback/presentation/pages/bug_description_page.dart';
import '../../features/feedback/presentation/pages/thank_you_page.dart';
import '../../features/media/presentation/pages/media_collection_page.dart';
import '../../features/user_details/presentation/pages/user_details_page.dart';
import '../../models/feedback_bundle.dart';

/// Route path constants for declarative navigation.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String userDetails = '/user-details';
  static const String bugDescription = '/bug-description';
  static const String mediaCollection = '/media-collection';
  static const String thankYou = '/thank-you';
  static const String dashboard = '/dashboard';
  static const String export = '/export';
}

/// Bridges a BLoC stream to [ChangeNotifier] for [GoRouter.refreshListenable].
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

CustomTransitionPage<void> _slideFadePage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offset = Tween<Offset>(
        begin: const Offset(0.03, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(position: offset, child: child),
      );
    },
  );
}

/// Builds the authentication-protected declarative [GoRouter] instance.
GoRouter createAppRouter(AuthenticationBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthenticated = authState is AuthAuthenticated;
      final isAtLogin = state.matchedLocation == AppRoutes.login;

      if (!isAuthenticated && !isAtLogin) {
        return AppRoutes.login;
      }
      if (isAuthenticated && isAtLogin) {
        return AppRoutes.userDetails;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.userDetails,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const UserDetailsPage()),
      ),
      GoRoute(
        path: AppRoutes.bugDescription,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const BugDescriptionPage()),
      ),
      GoRoute(
        path: AppRoutes.mediaCollection,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const MediaCollectionPage()),
      ),
      GoRoute(
        path: AppRoutes.thankYou,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const ThankYouPage()),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const DashboardPage()),
        routes: [
          GoRoute(
            path: 'details/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              final extra = state.extra;
              return _slideFadePage(
                state,
                FeedbackDetailsPage(
                  feedbackId: id,
                  initialBundle: extra is FeedbackBundle ? extra : null,
                ),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.export,
        pageBuilder: (context, state) =>
            _slideFadePage(state, const ExportPage()),
      ),
    ],
  );
}
