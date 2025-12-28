import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'core/error/error_reporter.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/ai_studio_provider.dart';
import 'core/providers/video_chat_provider.dart';
import 'core/providers/profile_provider.dart';
import 'core/localization/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/navigation/app_router.dart';
import 'package:go_router/go_router.dart';
import 'core/providers/translation_provider.dart';

import 'core/providers/chat_provider.dart';
import 'core/providers/local_ai_provider.dart';
import 'core/services/ai/local_ai_service.dart';
import 'core/services/model_manager_service.dart';
import 'core/theme/lumo_design_system.dart';
import 'core/providers/feed_provider.dart';

import 'core/bootstrap/app_bootstrap.dart';

void main() async {
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    final bootstrap = await AppBootstrap.init();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: bootstrap.settingsProvider),
          ChangeNotifierProvider.value(value: bootstrap.authProvider),
          ChangeNotifierProvider(create: (_) => ChatProvider()),
          ChangeNotifierProvider(create: (_) => AIStudioProvider()),
          ChangeNotifierProvider(create: (_) => VideoChatProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => TranslationProvider()),
          ChangeNotifierProvider(create: (_) => FeedProvider()),
          ChangeNotifierProvider.value(value: bootstrap.networkStatusService),
          // AI Services
          Provider.value(value: bootstrap.devicePerformanceService),
          ChangeNotifierProvider(create: (_) => LocalAIProvider()),
          Provider.value(value: LocalAIService()),
          Provider.value(value: ModelManagerService()),
        ],
        child: const LumoCoreApp(),
      ),
    );
  }, (Object error, StackTrace stack) => ErrorReporter.report(error, stack));
}

class LumoCoreApp extends StatefulWidget {
  const LumoCoreApp({super.key});

  @override
  State<LumoCoreApp> createState() => _LumoCoreAppState();
}

class _LumoCoreAppState extends State<LumoCoreApp> {
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.router(context);
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return MaterialApp.router(
      title: 'LUMO',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      locale: settings.locale,
      routerConfig: _router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('tr'),
        Locale('es'),
        Locale('fr'),
        Locale('de'),
        Locale('it'),
        Locale('pt'),
        Locale('ru'),
        Locale('ja'),
        Locale('zh'),
        Locale('ar'),
      ],

      theme: LumoDesign.lightTheme,
      darkTheme: LumoDesign.darkTheme,
    );
  }
}
