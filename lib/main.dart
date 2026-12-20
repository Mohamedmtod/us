import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/diagnostics/app_diagnostics.dart';
import 'env_config.dart';
import 'features/widget_sync/data/widget_background_handler.dart';
import 'providers/diagnostics_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'providers/widget_settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // One diagnostics instance shared by the global hooks and the provider tree.
  final diagnostics = AppDiagnostics(
    sink: const LazySupabaseDiagnosticsSink(),
    store: PrefsDiagnosticsStore(),
    canSend: LazySupabaseDiagnosticsSink.hasSession,
  );
  final previousFlutterOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (previousFlutterOnError != null) {
      previousFlutterOnError(details);
    } else {
      FlutterError.presentError(details);
    }
    unawaited(diagnostics.recordFlutterError(details));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(diagnostics.recordPlatformError(error, stack));
    return false; // keep the default handling (console / crash behaviour)
  };

  try {
    EnvConfig.assertConfigured();
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
    );
  } catch (error, stack) {
    await diagnostics.record(
      severity: DiagSeverity.fatal,
      source: DiagSource.bootstrap,
      operation: 'bootstrap.supabase_init',
      error: error,
      stack: stack,
    );
    rethrow;
  }

  final initialThemeMode = await ThemeModeNotifier.load();
  final initialThemePreset = await ThemePresetNotifier.load();
  final initialWidgetSettings = await WidgetSettingsNotifier.load();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      FirebaseMessaging.onMessage.listen((message) {
        unawaited(applyFcmDataToWidget(message.data));
      });
    } catch (_) {
      // Non-blocking if Firebase initialization is unavailable in test/offline envs.
    }
    try {
      await HomeWidget.registerInteractivityCallback(widgetInteractivityCallback);
    } catch (_) {}
  }

  runApp(
    ProviderScope(
      overrides: [
        appDiagnosticsProvider.overrideWithValue(diagnostics),
        themeModeProvider.overrideWith(
          (ref) => ThemeModeNotifier(initialThemeMode),
        ),
        themePresetProvider.overrideWith(
          (ref) => ThemePresetNotifier(initialThemePreset),
        ),
        widgetSettingsProvider.overrideWith(
          (ref) => WidgetSettingsNotifier(initialWidgetSettings),
        ),
      ],
      child: const BetweenUsApp(),
    ),
  );
}
