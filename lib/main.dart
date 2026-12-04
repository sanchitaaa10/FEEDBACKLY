import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'core/utils/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();

  try {
    await Firebase.initializeApp();
    AppLogger.info('Main', 'Firebase initialized successfully');
  } catch (e) {
    // App can still boot cleanly to LoginPage and surface Firebase setup guidance
    // when google-services.json / GoogleService-Info.plist has not been added yet.
    AppLogger.error('Main', 'Firebase initialization skipped/unconfigured', e);
  }

  await configureDependencies();
  runApp(const FeedbacklyApp());
}
