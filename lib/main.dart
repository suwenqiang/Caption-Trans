import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'blocs/transcription/transcription_bloc.dart';
import 'blocs/project/project_event.dart';
import 'blocs/project/project_bloc.dart';
import 'blocs/translation/translation_bloc.dart';
import 'package:caption_trans/l10n/app_localizations.dart';
import 'services/settings_service.dart';
import 'services/app_logger.dart';
import 'ui/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLogger.instance.initialize();
  _installLoggingHooks();
  late final SettingsService settingsService;
  try {
    settingsService = await SettingsService.init();
  } catch (error, stackTrace) {
    AppLogger.instance.error(
      'Failed to initialize settings service.',
      error: error,
      stackTrace: stackTrace,
    );
    rethrow;
  }

  runZonedGuarded(
    () {
      AppLogger.instance.info('Starting Caption Trans.');
      runApp(CaptionTransApp(settingsService: settingsService));
    },
    (Object error, StackTrace stackTrace) {
      AppLogger.instance.error(
        'Unhandled zone error.',
        error: error,
        stackTrace: stackTrace,
      );
    },
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        AppLogger.instance.debug('[print] $line');
        parent.print(zone, line);
      },
    ),
  );
}

void _installLoggingHooks() {
  final DebugPrintCallback previousDebugPrint = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null && message.trim().isNotEmpty) {
      AppLogger.instance.debug(message);
    }
    previousDebugPrint(message, wrapWidth: wrapWidth);
  };

  final FlutterExceptionHandler? previousFlutterErrorHandler =
      FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.instance.error(
      'Flutter framework error: ${details.exceptionAsString()}',
      stackTrace: details.stack,
    );
    if (previousFlutterErrorHandler != null) {
      previousFlutterErrorHandler(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      'Unhandled platform error.',
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  };
}

class CaptionTransApp extends StatefulWidget {
  final SettingsService settingsService;

  const CaptionTransApp({super.key, required this.settingsService});

  @override
  State<CaptionTransApp> createState() => _CaptionTransAppState();
}

class _CaptionTransAppState extends State<CaptionTransApp> {
  Locale _locale = const Locale('zh');

  void _setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProjectBloc()..add(const LoadProjects())),
        BlocProvider(
          create: (_) =>
              TranscriptionBloc(settingsService: widget.settingsService),
        ),
        BlocProvider(create: (_) => TranslationBloc()),
      ],
      child: MaterialApp(
        title: 'Caption Trans',
        debugShowCheckedModeBanner: false,
        locale: _locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: _buildDarkTheme(),
        home: HomePage(
          onLocaleChanged: _setLocale,
          settingsService: widget.settingsService,
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C63FF),
      brightness: Brightness.dark,
      surface: const Color(0xFF1A1A2E),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0F0F1A),
      cardTheme: CardThemeData(
        color: const Color(0xFF1A1A2E),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary),
        ),
      ),
    );
  }
}
