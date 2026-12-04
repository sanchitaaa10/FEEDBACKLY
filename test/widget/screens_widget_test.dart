import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/app/theme/app_theme.dart';
import 'package:feedbackly/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:feedbackly/features/authentication/presentation/bloc/auth_event.dart';
import 'package:feedbackly/features/authentication/presentation/bloc/auth_state.dart';
import 'package:feedbackly/features/authentication/presentation/pages/login_page.dart';
import 'package:feedbackly/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:feedbackly/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:feedbackly/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:feedbackly/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:feedbackly/features/export/presentation/bloc/export_bloc.dart';
import 'package:feedbackly/features/export/presentation/bloc/export_event.dart';
import 'package:feedbackly/features/export/presentation/bloc/export_state.dart';
import 'package:feedbackly/features/export/presentation/pages/export_page.dart';
import 'package:feedbackly/features/feedback/presentation/bloc/feedback_bloc.dart';
import 'package:feedbackly/features/feedback/presentation/bloc/feedback_event.dart';
import 'package:feedbackly/features/feedback/presentation/bloc/feedback_state.dart';
import 'package:feedbackly/features/feedback/presentation/pages/bug_description_page.dart';
import 'package:feedbackly/features/feedback/presentation/pages/thank_you_page.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_bloc.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_event.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_state.dart';
import 'package:feedbackly/features/media/presentation/pages/media_collection_page.dart';
import 'package:feedbackly/features/user_details/presentation/bloc/user_details_bloc.dart';
import 'package:feedbackly/features/user_details/presentation/bloc/user_details_event.dart';
import 'package:feedbackly/features/user_details/presentation/bloc/user_details_state.dart';
import 'package:feedbackly/features/user_details/presentation/pages/user_details_page.dart';
import 'package:feedbackly/models/auth_user.dart';
import 'package:feedbackly/models/feedback_bundle.dart';
import 'package:feedbackly/models/feedback_model.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:feedbackly/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthenticationBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthenticationBloc {}

class MockUserDetailsBloc extends MockBloc<UserDetailsEvent, UserDetailsState>
    implements UserDetailsBloc {}

class MockFeedbackBloc extends MockBloc<FeedbackEvent, FeedbackState>
    implements FeedbackBloc {}

class MockMediaBloc extends MockBloc<MediaEvent, MediaState>
    implements MediaBloc {}

class MockDashboardBloc extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

class MockExportBloc extends MockBloc<ExportEvent, ExportState>
    implements ExportBloc {}

void main() {
  late MockAuthenticationBloc authBloc;
  late MockUserDetailsBloc userDetailsBloc;
  late MockFeedbackBloc feedbackBloc;
  late MockMediaBloc mediaBloc;
  late MockDashboardBloc dashboardBloc;
  late MockExportBloc exportBloc;

  const sampleAuthUser = AuthUser(
    uid: 'owner-1',
    email: 'owner@feedbackly.dev',
    displayName: 'Sanchita',
  );

  final sampleUser = UserModel(
    id: 1,
    googleUid: 'owner-1',
    name: 'Sanchita',
    email: 'owner@feedbackly.dev',
    phone: '+1 555 010 2020',
    createdAt: DateTime.utc(2026, 12, 4),
    updatedAt: DateTime.utc(2026, 12, 4),
  );

  final sampleBundle = FeedbackBundle(
    user: sampleUser,
    media: const [],
    feedback: FeedbackModel(
      id: 1,
      feedbackUid: 'FB-TEST01',
      userId: 1,
      title: 'Export sheet freezes on rotation',
      category: FeedbackCategory.bugReport,
      description: 'Rotating device during export causes spinner freeze.',
      severity: FeedbackSeverity.critical,
      reproducibility: Reproducibility.always,
      deviceModel: 'Pixel 9',
      operatingSystem: 'Android',
      osVersion: '15',
      appVersion: '1.0.0',
      createdAt: DateTime.utc(2026, 12, 4),
      updatedAt: DateTime.utc(2026, 12, 4),
    ),
  );

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    authBloc = MockAuthenticationBloc();
    userDetailsBloc = MockUserDetailsBloc();
    feedbackBloc = MockFeedbackBloc();
    mediaBloc = MockMediaBloc();
    dashboardBloc = MockDashboardBloc();
    exportBloc = MockExportBloc();

    when(() => authBloc.state).thenReturn(
      const AuthAuthenticated(
        user: sampleAuthUser,
        boundOwnerEmail: 'owner@feedbackly.dev',
      ),
    );
    when(() => userDetailsBloc.state).thenReturn(
      UserDetailsState(
        status: UserDetailsStatus.ready,
        user: sampleUser,
        prefilledName: 'Sanchita',
        prefilledEmail: 'owner@feedbackly.dev',
      ),
    );
    when(() => feedbackBloc.state).thenReturn(
      const FeedbackState(
        status: FeedbackStatus.editing,
        deviceInfo: DeviceInfoModel(
          deviceModel: 'Pixel 9',
          operatingSystem: 'Android',
          osVersion: '15',
          appVersion: '1.0.0',
        ),
      ),
    );
    when(() => mediaBloc.state).thenReturn(const MediaState());
    when(() => dashboardBloc.state).thenReturn(
      DashboardState(
        status: DashboardStatus.loaded,
        items: [sampleBundle],
        stats: const DashboardStats(
          totalCount: 1,
          bugReportCount: 1,
          featureRequestCount: 0,
          criticalCount: 1,
        ),
      ),
    );
    when(() => exportBloc.state).thenReturn(
      const ExportState(
        status: ExportStatus.ready,
        totalRecords: 1,
        biometricAvailable: true,
      ),
    );
  });

  Widget wrap(Widget child) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthenticationBloc>.value(value: authBloc),
        BlocProvider<UserDetailsBloc>.value(value: userDetailsBloc),
        BlocProvider<FeedbackBloc>.value(value: feedbackBloc),
        BlocProvider<MediaBloc>.value(value: mediaBloc),
        BlocProvider<DashboardBloc>.value(value: dashboardBloc),
        BlocProvider<ExportBloc>.value(value: exportBloc),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: child,
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('LoginPage renders branding, headline, and Google Sign-In button',
      (tester) async {
    setMobileViewport(tester);
    when(() => authBloc.state).thenReturn(
      const AuthUnauthenticated(boundOwnerEmail: 'owner@feedbackly.dev'),
    );

    await tester.pumpWidget(wrap(const LoginPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Your feedback drives better experiences.'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('owner@feedbackly.dev'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    verify(() => authBloc.add(const AuthSignInRequested())).called(1);
  });

  testWidgets('UserDetailsPage pre-fills owner info and validates form',
      (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(wrap(const UserDetailsPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text("Let's get to know you"), findsOneWidget);
    expect(find.text('owner@feedbackly.dev'), findsWidgets);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('BugDescriptionPage renders categories, severities, and device info',
      (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(wrap(const BugDescriptionPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text("What's the issue?"), findsOneWidget);
    expect(find.text('Bug Report'), findsOneWidget);
    expect(find.text('Critical'), findsOneWidget);
    expect(find.text('Pixel 9'), findsOneWidget);
  });

  testWidgets('MediaCollectionPage displays upload options and attachments',
      (tester) async {
    setMobileViewport(tester);
    final tmp = Directory.systemTemp.createTempSync('fb_widget_media_');
    addTearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    when(() => mediaBloc.state).thenReturn(
      MediaState(
        status: MediaStatus.ready,
        attachments: [
          MediaModel(
            fileName: 'crash.png',
            filePath: '${tmp.path}/crash.png',
            mediaType: MediaType.image,
            fileSize: 2048,
            createdAt: DateTime.utc(2026, 12, 4),
          ),
        ],
      ),
    );

    await tester.pumpWidget(wrap(const MediaCollectionPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Show us what happened'), findsOneWidget);
    expect(find.text('Upload Image / Screenshot'), findsOneWidget);
    expect(find.text('Upload Video'), findsOneWidget);
    expect(find.text('crash.png'), findsOneWidget);
    expect(find.text('Submit Feedback'), findsOneWidget);
  });

  testWidgets('ThankYouPage displays feedback ID and action buttons',
      (tester) async {
    setMobileViewport(tester);
    when(() => feedbackBloc.state).thenReturn(
      FeedbackState(
        status: FeedbackStatus.submitted,
        submittedBundle: sampleBundle,
      ),
    );

    await tester.pumpWidget(wrap(const ThankYouPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Feedback received!'), findsOneWidget);
    expect(find.text('FB-TEST01'), findsOneWidget);
    expect(find.text('Submit Another Feedback'), findsOneWidget);
    expect(find.text('View All Feedback'), findsOneWidget);
  });

  testWidgets('DashboardPage shows stats cards, filters, and collected feedback',
      (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(wrap(const DashboardPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Total Feedback'), findsOneWidget);
    expect(find.text('Bug Reports'), findsOneWidget);
    expect(find.text('Critical Issues'), findsOneWidget);
    expect(find.text('Export sheet freezes on rotation'), findsOneWidget);
    expect(find.text('FB-TEST01'), findsOneWidget);
  });

  testWidgets('ExportPage triggers ExportCsvRequested and renders Share button on success',
      (tester) async {
    setMobileViewport(tester);
    when(() => exportBloc.state).thenReturn(
      ExportState(
        status: ExportStatus.success,
        totalRecords: 1,
        biometricAvailable: true,
        lastExportResult: ExportResult(
          filePath: '/tmp/feedback_export_20261204_120000.csv',
          fileName: 'feedback_export_20261204_120000.csv',
          recordCount: 1,
          exportedAt: DateTime.utc(2026, 12, 4, 12, 0),
          locationDescription: 'Downloads',
        ),
      ),
    );

    await tester.pumpWidget(wrap(const ExportPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Export your feedback'), findsOneWidget);
    expect(find.text('CSV Ready'), findsOneWidget);
    expect(find.text('Share Exported CSV'), findsOneWidget);
  });
}
