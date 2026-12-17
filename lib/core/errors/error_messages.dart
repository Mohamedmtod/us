import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../localization/l10n/app_localizations.dart';
import 'exceptions.dart';

/// Maps any thrown error to a gentle, localized message. Raw exception text
/// (English backend messages, stack-ish strings) is never shown to the user.
///
/// [rateLimitMessage] lets callers supply a more specific rate-limit copy
/// (notes vs. interactions).
String localizedErrorMessage(
  AppLocalizations l10n,
  Object error, {
  String? rateLimitMessage,
  bool isGirl = false,
}) {
  if (error is TimeoutException || error is SocketException) {
    return l10n.error_offline;
  }

  final String raw;
  if (error is CoupleException) {
    raw = error.message;
  } else if (error is AuthFailureException) {
    raw = error.message;
  } else if (error is RLSException) {
    raw = error.message;
  } else if (error is AuthException) {
    raw = error.message;
  } else if (error is PostgrestException) {
    raw = error.message;
  } else {
    raw = error.toString();
  }
  final m = raw.toLowerCase();

  bool has(String s) => m.contains(s);

  if (has('rate limit')) return rateLimitMessage ?? l10n.error_sync_failed;
  if (has('request expired')) return l10n.interactionRequestExpired;
  if (has('invalid login credentials')) return l10n.errorInvalidCredentials;
  if (has('email not confirmed')) return l10n.errorEmailNotConfirmed;
  if (has('already registered') || has('already been registered')) {
    return l10n.errorEmailTaken;
  }
  if (has('weak password') ||
      (has('password') && (has('at least') || has('characters')))) {
    return l10n.errorWeakPassword;
  }
  if (has('unable to validate email') ||
      (has('email') && has('invalid'))) {
    return l10n.errorInvalidEmail;
  }
  if (has('already part of an active couple') ||
      has('only belong to one active couple')) {
    return l10n.errorAlreadyPaired;
  }
  if (has('invite code has expired')) return l10n.errorInviteExpired;
  if (has('cannot redeem your own')) {
    return isGirl ? l10n.errorInviteOwn_girl : l10n.errorInviteOwn;
  }
  if (has('invalid or already used invite code') ||
      has('invite code is required')) {
    return l10n.errorInviteInvalid;
  }
  if (has('already has two members')) return l10n.errorCoupleFull;
  if (has('profile must be created')) return l10n.errorProfileFirst;
  if (has('unauthorized') ||
      has('not signed in') ||
      has('no active user session') ||
      has('jwt')) {
    return l10n.errorSessionExpired;
  }
  if (has('socketexception') ||
      has('clientexception') ||
      has('failed host lookup') ||
      has('timeoutexception') ||
      has('connection') ||
      has('network') ||
      has('handshake')) {
    return l10n.error_offline;
  }
  return l10n.error_sync_failed;
}
