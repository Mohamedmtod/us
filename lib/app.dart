import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/localization/l10n/app_localizations.dart';
import 'core/routing/routes.dart';
import 'core/theme/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/diagnostics_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'providers/widget_payload_provider.dart';
import 'shared/lifecycle/resume_refresh.dart';

class BetweenUsApp extends ConsumerStatefulWidget {
  const BetweenUsApp({super.key});

  @override
  ConsumerState<BetweenUsApp> createState() => _BetweenUsAppState();
}

class _BetweenUsAppState extends ConsumerState<BetweenUsApp> {
  StreamSubscription<Uri?>? _widgetClickSub;
  StreamSubscription<String>? _tokenRefreshSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initWidgetDeepLinks();
      _initPushTokenRefresh();
    });
  }

  void _initPushTokenRefresh() {
    try {
      final service = ref.read(pushMessagingServiceProvider);
      if (!service.isAndroidRemotePushSupported) return;
      _tokenRefreshSub = service.onTokenRefresh.listen((token) {
        final userId = ref.read(currentUserIdProvider);
        if (userId != null) {
          ref
              .read(notificationsRepositoryProvider)
              .upsertDeviceToken(
                userId: userId,
                platform: 'android',
                token: token,
              )
              .catchError((_) {});
        }
      });
    } catch (_) {}
  }

  Future<void> _initWidgetDeepLinks() async {
    try {
      final service = ref.read(homeWidgetServiceProvider);
      await service.ensureInitialized();
      final initialUri = await service.initiallyLaunchedFromApp();
      if (initialUri != null) {
        _handleWidgetUri(initialUri);
      }
      _widgetClickSub = service.widgetClicked.listen((uri) {
        if (uri != null) {
          _handleWidgetUri(uri);
        }
      });
    } catch (_) {}
  }

  void _handleWidgetUri(Uri uri) {
    if (!mounted) return;
    final user = ref.read(authProvider);
    final target = user == null ? '/splash' : '/home';
    ref.read(routerProvider).go(target);
  }

  @override
  void dispose() {
    _widgetClickSub?.cancel();
    _tokenRefreshSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final themePreset = ref.watch(themePresetProvider);
    ref.watch(deviceTokenProvider);

    final effectiveThemeMode =
        themePreset.isLight ? ThemeMode.light : ThemeMode.dark;
    final fontFamily = AppTheme.fontFamilyFor(locale);
    final activeTheme = AppTheme.forPreset(themePreset, fontFamily: fontFamily);

    // Diagnostics context (never user content) + flush after sign-in.
    try {
      final diagnostics = ref.read(appDiagnosticsProvider);
      diagnostics.localeCode = locale.languageCode;
      diagnostics.themeName = themePreset.diagnosticsCode;
      diagnostics.routeGetter =
          () => router.routerDelegate.currentConfiguration.uri.path;
    } catch (_) {}
    ref.listen(authProvider, (previous, next) {
      if (next != null) {
        try {
          ref.read(appDiagnosticsProvider).flush();
        } catch (_) {}
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'Between Us',
      theme: activeTheme,
      darkTheme: activeTheme,
      themeMode: effectiveThemeMode,
      locale: locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlayStyleFor(Theme.of(context).brightness),
        child: ResumeRefresh(child: child ?? const SizedBox.shrink()),
      ),
      routerConfig: router,
    );
  }
}
