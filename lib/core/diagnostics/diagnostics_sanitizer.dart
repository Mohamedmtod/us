/// Removes secrets and personal data from diagnostic text before it is stored
/// locally or sent to Supabase (ADR-ENV-14). Deliberately conservative: when in
/// doubt a value is replaced by a placeholder.
class DiagnosticsSanitizer {
  DiagnosticsSanitizer._();

  static const int maxMessage = 500;
  static const int maxStack = 4000;
  static const int maxStackLines = 40;

  /// Context keys the server also allowlists. Values must be short scalars.
  static const Set<String> allowedContextKeys = {
    'attempt',
    'http_status',
    'queue_size',
    'connectivity',
    'retry',
    'feature',
    'event_type',
    'duration_ms',
    'status',
    'phase',
    'count',
  };

  static final List<(RegExp, String)> _rules = [
    // First: a URL query may hold credentials; drop it before other rules.
    // URL query strings can carry tokens: keep host/path, drop the query.
    (RegExp(r'(https?://[^\s?#]+)\?[^\s#]*'), r'$1?<query>'),
    // Authorization-ish headers / credentials, before generic token rules.
    (
      RegExp(r'(bearer|authorization|apikey|api[-_]key)\s*[:=]?\s*[^\s,;]+',
          caseSensitive: false),
      r'$1 <redacted>'
    ),
    (
      RegExp(
          r'\b(password|passwd|pwd|secret|token|access[-_]?token|refresh[-_]?token|'
          r'private[-_]?key|service[-_]?role)\b\s*[:=]\s*[^\s,;&]+',
          caseSensitive: false),
      r'$1=<redacted>'
    ),
    (RegExp(r'eyJ[\w-]+\.[\w-]+\.[\w-]+'), '<jwt>'),
    (RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+'), '<email>'),
    (
      RegExp(
          r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b'),
      '<uuid>'
    ),
    // Values echoed by Postgres/PostgREST, e.g. "Key (invite_code)=(ABC...)".
    (RegExp(r'=\(([^)]{1,300})\)'), '=(<value>)'),
    // FCM registration tokens, API keys and similar long opaque strings.
    (RegExp(r'[A-Za-z0-9_\-:.]{28,}'), '<token>'),
    // Invite codes: 8 chars from the generator alphabet (no 0/O/1/I).
    (RegExp(r'\b[A-HJ-NP-Z2-9]{8}\b'), '<code>'),
    // Long digit runs (phone numbers, ids).
    (RegExp(r'\d{7,}'), '<num>'),
  ];

  /// Sanitizes a single line/paragraph of text and truncates it.
  static String sanitize(String? input, {int maxLength = maxMessage}) {
    var text = (input ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    for (final (pattern, replacement) in _rules) {
      text = text.replaceAllMapped(pattern, (m) {
        var out = replacement;
        for (var g = 1; g <= m.groupCount; g++) {
          out = out.replaceAll('\$$g', m.group(g) ?? '');
        }
        return out;
      });
    }
    return truncate(text, maxLength);
  }

  /// Operation names and routes are developer-controlled identifiers
  /// (`push.register_token.getToken`, `/pairing/create`), not free text:
  /// keep them readable, strip anything outside a safe character set, drop
  /// UUID-looking path segments, and bound the length.
  static String identifier(String? input, {int maxLength = 80}) {
    var text = (input ?? '').trim();
    text = text.replaceAll(
      RegExp(
          r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'),
      ':id',
    );
    text = text.replaceAll(RegExp(r'[^A-Za-z0-9._:/\-]'), '_');
    return truncate(text, maxLength);
  }

  /// Sanitizes a stack trace line by line and bounds its size.
  static String? sanitizeStack(StackTrace? stack) {
    if (stack == null) return null;
    final lines = stack
        .toString()
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .take(maxStackLines)
        .map((l) => sanitize(l, maxLength: 200))
        .toList();
    if (lines.isEmpty) return null;
    return truncate(lines.join('\n'), maxStack);
  }

  static String truncate(String text, int max) {
    if (text.length <= max) return text;
    return '${text.substring(0, max - 1)}…';
  }

  /// Keeps only allowlisted keys with short scalar values.
  static Map<String, Object> allowlistContext(Map<String, Object?>? context) {
    final out = <String, Object>{};
    if (context == null) return out;
    for (final entry in context.entries) {
      final value = entry.value;
      if (!allowedContextKeys.contains(entry.key)) continue;
      if (value is bool || value is int || value is double) {
        out[entry.key] = value!;
      } else if (value is String) {
        final clean = sanitize(value, maxLength: 100);
        if (clean.isNotEmpty) out[entry.key] = clean;
      }
    }
    return out;
  }
}
