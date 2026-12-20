import 'package:flutter/widgets.dart';

/// Unified modern icon registry backed by `phosphoricons_flutter` (ADR-ENV-26).
///
/// Design rules:
/// - Plain [IconData] only (Regular + Fill weights — zero Duotone).
/// - All entries are compile-time constants inside a `@staticIconProvider`
///   class so Flutter's `--tree-shake-icons` works cleanly in release builds.
/// - `matchTextDirection: true` is set **explicitly** ONLY on directional
///   icons (`arrowBack`, `chevron`, `send`, `skipNext`, `signOut`). Every
///   other icon explicitly sets `matchTextDirection: false` so symmetric and
///   asymmetric icons (e.g. `person`, `settings`, `sparkles`, `delete`, `edit`)
///   do not mirror unexpectedly under Arabic RTL.
@staticIconProvider
abstract final class AppIcons {
  static const String _regular = 'PhosphorRegular';
  static const String _fill = 'PhosphorFill';
  static const String _pkg = 'phosphoricons_flutter';

  // ── Directional (matchTextDirection: true) ────────────────────────────────
  static const IconData arrowBack = IconData(
    0xe058, // arrowLeft
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: true,
  );
  static const IconData chevron = IconData(
    0xe13a, // caretRight
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: true,
  );
  static const IconData send = IconData(
    0xe398, // paperPlaneTilt (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: true,
  );
  static const IconData skipNext = IconData(
    0xe5a6, // skipForward
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: true,
  );
  static const IconData signOut = IconData(
    0xe42a, // signOut
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: true,
  );

  // ── Navigation & chrome ───────────────────────────────────────────────────
  static const IconData close = IconData(
    0xe4f6, // x
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData add = IconData(
    0xe3d4, // plus
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData refresh = IconData(
    0xe036, // arrowClockwise
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData settings = IconData(
    0xe270, // gear
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData language = IconData(
    0xe288, // globe
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData info = IconData(
    0xe2ce, // info
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );

  // ── Auth, account & security ──────────────────────────────────────────────
  static const IconData email = IconData(
    0xe218, // envelopeSimple
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData lock = IconData(
    0xe2fa, // lock
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData key = IconData(
    0xe2d6, // key
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData visibility = IconData(
    0xe220, // eye
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData visibilityOff = IconData(
    0xe224, // eyeSlash
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData linkOff = IconData(
    0xe2e4, // linkBreak
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData person = IconData(
    0xe4c2, // user
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData people = IconData(
    0xe4d6, // users
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData markEmailRead = IconData(
    0xe21a, // envelopeSimpleOpen
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData markEmailUnread = IconData(
    0xe214, // envelope
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData drafts = IconData(
    0xe216, // envelopeOpen
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );

  // ── Actions & editing ─────────────────────────────────────────────────────
  static const IconData edit = IconData(
    0xe3b4, // pencilSimple
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData editNote = IconData(
    0xe34c, // notePencil
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData delete = IconData(
    0xe4a6, // trash
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData deleteForever = IconData(
    0xe4a6, // trash
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData copy = IconData(
    0xe1ca, // copy
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData check = IconData(
    0xe182, // check
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData checkCircle = IconData(
    0xe184, // checkCircle (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData call = IconData(
    0xe3b8, // phone
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );

  // ── Love, sparkle & emotional ─────────────────────────────────────────────
  static const IconData heart = IconData(
    0xe2a8, // heart
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData heartFill = IconData(
    0xe2a8, // heart (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData careHeart = IconData(
    0xe810, // handHeart
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData careHeartFill = IconData(
    0xe810, // handHeart (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData sparkles = IconData(
    0xe6a2, // sparkle
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData sparklesFill = IconData(
    0xe6a2, // sparkle (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData sweetJar = IconData(
    0xe7e1, // jarLabel (mason jar with note label)
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData handshake = IconData(
    0xe582, // handshake
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData cake = IconData(
    0xe780, // cake
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );

  // ── Themes, sky & status ──────────────────────────────────────────────────
  static const IconData sun = IconData(
    0xe472, // sun
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData sunFill = IconData(
    0xe472, // sun (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData twilight = IconData(
    0xe5b6, // sunHorizon
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData moon = IconData(
    0xe330, // moon
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData moonFill = IconData(
    0xe58e, // moonStars (Fill)
    fontFamily: _fill,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData bedtime = IconData(
    0xe58e, // moonStars
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData brightness = IconData(
    0xe18c, // circleHalf
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData cloud = IconData(
    0xe1aa, // cloud
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData cloudOff = IconData(
    0xe1b6, // cloudSlash
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData motionPause = IconData(
    0xe3a0, // pauseCircle
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );

  // ── Notifications ─────────────────────────────────────────────────────────
  static const IconData notifications = IconData(
    0xe0ce, // bell
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData notificationsActive = IconData(
    0xe5e8, // bellRinging
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData notificationsOff = IconData(
    0xe0d4, // bellSlash
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );

  // ── Activities & wardrobe ─────────────────────────────────────────────────
  static const IconData wardrobe = IconData(
    0xe670, // tShirt
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData book = IconData(
    0xe0e6, // bookOpen
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData school = IconData(
    0xe62c, // graduationCap
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData storefront = IconData(
    0xe470, // storefront
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData widget = IconData(
    0xe464, // squaresFour
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
  static const IconData pin = IconData(
    0xe3e2, // pushPin
    fontFamily: _regular,
    fontPackage: _pkg,
    matchTextDirection: false,
  );
}
