import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/diagnostics/app_diagnostics.dart';
export '../core/diagnostics/app_diagnostics.dart'
    show DiagSeverity, DiagSource, ErrorReporter;
import 'supabase_provider.dart';

/// Shared diagnostics service. `main()` overrides it with the instance that
/// the global error hooks already use, so there is exactly one queue.
final appDiagnosticsProvider = Provider<AppDiagnostics>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AppDiagnostics(
    sink: SupabaseDiagnosticsSink(client),
    store: PrefsDiagnosticsStore(),
    canSend: () => client.auth.currentSession != null,
  );
});

void _report(
  AppDiagnostics Function() read,
  String operation,
  Object error, {
  StackTrace? stack,
  DiagSource source = DiagSource.ui,
  DiagSeverity severity = DiagSeverity.error,
  String? errorCode,
  Map<String, Object?>? context,
}) {
  try {
    read().record(
      severity: severity,
      source: source,
      operation: operation,
      error: error,
      stack: stack,
      errorCode: errorCode ?? diagnosticsErrorCode(error),
      context: context,
    );
  } catch (_) {
    // Never let diagnostics change the user-facing flow.
  }
}

/// Best-effort short error code (no user data).
String? diagnosticsErrorCode(Object error) {
  try {
    final dynamic e = error;
    if (error.runtimeType.toString().contains('Timeout')) return 'timeout';
    if (error.runtimeType.toString().contains('Socket')) return 'socket';
    final code = e.code;
    if (code is String && code.isNotEmpty) return code;
    final status = e.statusCode;
    if (status != null) return status.toString();
  } catch (_) {}
  return null;
}

extension DiagnosticsWidgetRef on WidgetRef {
  /// Records a failure. Safe: never throws, never blocks.
  void reportError(
    String operation,
    Object error, {
    StackTrace? stack,
    DiagSource source = DiagSource.ui,
    DiagSeverity severity = DiagSeverity.error,
    Map<String, Object?>? context,
  }) =>
      _report(
        () => read(appDiagnosticsProvider),
        operation,
        error,
        stack: stack,
        source: source,
        severity: severity,
        context: context,
      );
}

extension DiagnosticsRef on Ref {
  void reportError(
    String operation,
    Object error, {
    StackTrace? stack,
    DiagSource source = DiagSource.repository,
    DiagSeverity severity = DiagSeverity.error,
    Map<String, Object?>? context,
  }) =>
      _report(
        () => read(appDiagnosticsProvider),
        operation,
        error,
        stack: stack,
        source: source,
        severity: severity,
        context: context,
      );
}
