import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/features/home/presentation/home_screen.dart';
import 'package:window_manager/window_manager.dart';
import 'core/theme/app_theme.dart';
import 'core/database/database_service.dart';
import 'features/spiritual/data/spiritual_seeder.dart';
import 'core/services/notification_service.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'dart:ui';
import 'core/services/logger_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Setup window for desktop platforms
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: Size(800, 600),
      minimumSize: Size(400, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
      title: 'Spirit Journal',
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  try {
    final databaseService = await DatabaseService.init();
    debugPrint('✅ Database initialized successfully');

    await NotificationService().init();
    debugPrint('✅ Notification service initialized');

    // Seed initial data
    final seeder = SpiritualSeeder(databaseService.db);
    await seeder.seedInitialData();

    // Set up crashlytics / error handling
    FlutterError.onError = (details) {
      talker.handle(details.exception, details.stack);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      talker.handle(error, stack);
      return true;
    };

    runApp(
      ProviderScope(
        overrides: [databaseServiceProvider.overrideWithValue(databaseService)],
        child: const SpiritJournalApp(),
      ),
    );
  } catch (e, stack) {
    talker.error('Database init failed', e, stack);
    runApp(const ProviderScope(child: SpiritJournalApp()));
  }
}

class SpiritJournalApp extends ConsumerWidget {
  const SpiritJournalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final themeConfig = appThemes[currentTheme]!;

    return MaterialApp(
      title: 'SpiritJournal',
      debugShowCheckedModeBanner: false,
      theme: themeConfig.toThemeData(),
      navigatorObservers: [TalkerRouteObserver(talker)],
      home: const HomeScreen(),
    );
  }
}
