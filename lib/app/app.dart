import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/bloc/auth_bloc.dart';
import '../features/authentication/presentation/bloc/auth_event.dart';
import '../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../features/export/presentation/bloc/export_bloc.dart';
import '../features/feedback/presentation/bloc/feedback_bloc.dart';
import '../features/media/presentation/bloc/media_bloc.dart';
import '../features/user_details/presentation/bloc/user_details_bloc.dart';
import 'di/injection.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget providing all feature BLoCs, Material 3 theme, and GoRouter.
class FeedbacklyApp extends StatefulWidget {
  const FeedbacklyApp({super.key});

  @override
  State<FeedbacklyApp> createState() => _FeedbacklyAppState();
}

class _FeedbacklyAppState extends State<FeedbacklyApp> {
  late final AuthenticationBloc _authBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthenticationBloc>()..add(const AuthCheckRequested());
    _router = createAppRouter(_authBloc);
  }

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthenticationBloc>.value(value: _authBloc),
        BlocProvider<UserDetailsBloc>(
          create: (_) => getIt<UserDetailsBloc>(),
        ),
        BlocProvider<FeedbackBloc>(
          create: (_) => getIt<FeedbackBloc>(),
        ),
        BlocProvider<MediaBloc>(
          create: (_) => getIt<MediaBloc>(),
        ),
        BlocProvider<DashboardBloc>(
          create: (_) => getIt<DashboardBloc>(),
        ),
        BlocProvider<ExportBloc>(
          create: (_) => getIt<ExportBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'FEEDBACKLY',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
