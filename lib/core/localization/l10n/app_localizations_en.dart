// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Between Us';

  @override
  String get appSubtitle => 'A little world for two';

  @override
  String get activity_studying => 'Studying';

  @override
  String get activity_at_work => 'At Work';

  @override
  String get activity_working => 'Working on something';

  @override
  String get activity_break => 'Taking a Break';

  @override
  String get activity_sleeping => 'Sleeping';

  @override
  String get activity_relaxing => 'Relaxing';

  @override
  String get mood_normal => 'Normal';

  @override
  String get mood_happy => 'Happy';

  @override
  String get mood_calm => 'Calm';

  @override
  String get mood_sad => 'Sad';

  @override
  String get mood_upset => 'Upset';

  @override
  String get mood_missing_you => 'Missing You';

  @override
  String get availability_available => 'Available';

  @override
  String get availability_reply_later => 'Reply Later';

  @override
  String get availability_do_not_disturb => 'Do Not Disturb';

  @override
  String get preset_sleeping_label => 'Going to sleep';

  @override
  String get preset_studying_label => 'Studying';

  @override
  String get preset_work_label => 'At work';

  @override
  String get preset_free_label => 'Free for you';

  @override
  String get interaction_hug => 'Hug';

  @override
  String get interaction_kiss => 'Kiss';

  @override
  String get interaction_cheer_up => 'Cheer Up';

  @override
  String get interaction_im_here => 'I\'m Here';

  @override
  String get interaction_thinking_of_you => 'Thinking of You';

  @override
  String get interaction_good_night => 'Good Night';

  @override
  String get button_send => 'Send';

  @override
  String get button_reply => 'Reply';

  @override
  String get button_reply_back => 'Send Back';

  @override
  String get button_edit => 'Edit';

  @override
  String get button_delete => 'Delete';

  @override
  String get error_offline => 'You\'re offline right now';

  @override
  String get error_sync_failed => 'Couldn\'t sync just yet, will retry gently';

  @override
  String get time_now => 'Just now';

  @override
  String time_minutes_ago(int count) {
    return '${count}m ago';
  }

  @override
  String time_days_ago(int count) {
    return '${count}d ago';
  }

  @override
  String get time_stale_indicator => 'Updated a while ago';

  @override
  String get authLoginTitle => 'Welcome Back';

  @override
  String get authSignupTitle => 'Create Your Space';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authLoginButton => 'Sign In';

  @override
  String get authSignupButton => 'Create Account';

  @override
  String get authSwitchToSignup => 'New here? Create an account';

  @override
  String get authSwitchToLogin => 'Already have an account? Sign in';

  @override
  String get authEmailConfirmNotice =>
      'Check your email to confirm your account, then sign in.';

  @override
  String get onboardingNameTitle => 'What should your partner call you?';

  @override
  String get onboardingNameHint => 'Your display name';

  @override
  String get onboardingBirthDateLabel => 'Birth date (optional)';

  @override
  String get onboardingBirthDatePick => 'Choose date';

  @override
  String get onboardingBirthDateClear => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingCharacterTitle => 'Choose your character';

  @override
  String get characterBoyLabel => 'Mohamed (Boy)';

  @override
  String get characterGirlLabel => 'Tasbeeh (Girl)';

  @override
  String get pairingTitle => 'Connect Together';

  @override
  String get pairingCreateTab => 'Create Space';

  @override
  String get pairingJoinTab => 'Join Partner';

  @override
  String get pairingWelcomeHint =>
      'Optional welcome message for your partner...';

  @override
  String get pairingCreateButton => 'Create Couple & Get Code';

  @override
  String get pairingCodeLabel => 'Your Invite Code';

  @override
  String get pairingCodeHint => 'Single-use · Expires in 24 hours';

  @override
  String get pairingCopyCode => 'Copy Code';

  @override
  String get pairingCodeCopied => 'Invite code copied';

  @override
  String get pairingRegenerateCode => 'New Code';

  @override
  String get pairingWaitingPartner =>
      'Waiting for your partner to enter the code...';

  @override
  String get pairingRefreshStatus => 'Check if joined';

  @override
  String get pairingEnterCodeHint => 'Enter 8-character invite code';

  @override
  String get pairingJoinButton => 'Join Couple';

  @override
  String get homeDay1Title => 'Between Us 🤍';

  @override
  String homePairedWith(String name) {
    return 'With $name 🤍';
  }

  @override
  String get homeWaitingPartnerCard => 'Waiting for your partner to join';

  @override
  String get homeDay1Banner =>
      'Day 1 Foundation Ready · Live status & widgets arrive next';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsUnpair => 'Unpair Couple';

  @override
  String get settingsUnpairConfirm =>
      'Unpair from this couple? Both of you will be free to pair again.';

  @override
  String get settingsDeleteAccount => 'Delete Account';

  @override
  String get settingsDeleteConfirm =>
      'Delete your account and all data permanently?';

  @override
  String get settingsSignOut => 'Sign Out';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get statusMySectionTitle => 'Your Status';

  @override
  String get statusPartnerSectionTitle => 'Partner Status';

  @override
  String get statusQuickPresetsTitle => 'Quick Presets';

  @override
  String get statusActivityTitle => 'Activity';

  @override
  String get statusMoodTitle => 'Mood';

  @override
  String get statusAvailabilityTitle => 'Availability';

  @override
  String get statusOfflinePending =>
      'Saved offline · will sync when back online';

  @override
  String get statusPartnerEmpty => 'No status shared yet';

  @override
  String time_hours_ago(int count) {
    return '${count}h ago';
  }

  @override
  String get welcomeEnvelopeTitle => 'A Note Waiting For You';

  @override
  String get welcomeEnvelopeTapToOpen => 'Tap to open the envelope';

  @override
  String get welcomeEnvelopeEnterSpace => 'Enter Our Space';

  @override
  String get welcomeEnvelopeDefaultMessage =>
      'I built this little place so we always stay close, even on busy days 🤍';

  @override
  String get settingsReplayWelcome => 'Replay Welcome Envelope';

  @override
  String get notesSectionTitle => 'Little Notes';

  @override
  String get notesInputHint => 'Leave her a sweet note...';

  @override
  String get notesEmpty => 'No little notes yet. Send the first warm note.';

  @override
  String get notesQuickPick1 => 'Thinking of you 🤍';

  @override
  String get notesQuickPick2 => 'Hope your day is gentle';

  @override
  String get notesQuickPick3 => 'Drink some water 💧';

  @override
  String get notesQuickPick4 => 'Missing your smile';

  @override
  String get notesRateLimitError =>
      'Wait a few seconds before sending another note';

  @override
  String get interactionsSectionTitle => 'Send a Gesture';

  @override
  String interactionsIncomingTitle(String gesture) {
    return 'Sent you $gesture';
  }

  @override
  String get interactionRateLimitError =>
      'Wait a few seconds before sending the same gesture again';

  @override
  String get interactionDetailTitle => 'Shared Moment';

  @override
  String get settingsReduceMotion => 'Reduce Motion';

  @override
  String get settingsReduceMotionSubtitle =>
      'Pause breathing, sparkles, and overlay motion';

  @override
  String get ambienceMorningGreeting => 'Good morning ☀️';

  @override
  String get ambienceAfternoonGreeting => 'Gentle afternoon 🌤️';

  @override
  String get ambienceSunsetGreeting => 'Cozy sunset 🌇';

  @override
  String get ambienceNightGreeting => 'Starry night 🌙';

  @override
  String takeoverReceivedBanner(String name, String gesture) {
    return '$name sent you $gesture';
  }

  @override
  String get sweetJarTitle => 'Sweet Jar';

  @override
  String get sweetJarDrawButton => 'Draw a Note ✨';

  @override
  String get sweetJarDrawAgainButton => 'Draw Another';

  @override
  String get sweetJarAddButton => 'Add Note';

  @override
  String get sweetJarEditTitle => 'Edit Note';

  @override
  String get sweetJarInputHint =>
      'Leave a warm note for later (max 200 chars)...';

  @override
  String get sweetJarEmpty => 'Your Sweet Jar is waiting for the first note.';

  @override
  String get sweetJarEmptyCategory => 'No notes in this category yet.';

  @override
  String get sweetJarAllCategories => 'All';

  @override
  String get sweetJarCategoryGeneral => 'General 💛';

  @override
  String get sweetJarCategoryMissMe => 'Miss Me 🤍';

  @override
  String get sweetJarCategorySad => 'When Sad 🫂';

  @override
  String get sweetJarCategoryStudying => 'Studying 📚';

  @override
  String get sweetJarCategoryMorning => 'Morning ☀️';

  @override
  String get sweetJarDeleteConfirm => 'Delete this note from your Sweet Jar?';

  @override
  String get syncMagicLabel => 'In sync right now 🤍';

  @override
  String get settingsTogetherMode => 'Together Mode';

  @override
  String get settingsTogetherModeSubtitle =>
      'Combine your characters into a shared scene when doing the same activity';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsSubtitle =>
      'Choose which partner updates notify you';

  @override
  String get settingsHideActivity => 'Hide Activity Temporarily';

  @override
  String get settingsHideActivitySubtitle =>
      'Shows Relaxing to your partner while keeping Mood and Availability visible';

  @override
  String get notificationsIndependentHint =>
      'These toggles work independently of your Availability status.';

  @override
  String get notificationsNotesTitle => 'Little Notes';

  @override
  String get notificationsNotesSubtitle =>
      'Notify gently when your partner sends a new note (text stays private on lock screen)';

  @override
  String get notificationsInteractionsTitle => 'Interactions & Gestures';

  @override
  String get notificationsInteractionsSubtitle =>
      'Notify when your partner sends a hug, kiss, or gesture';

  @override
  String get notificationsStatusTitle => 'Status Changes';

  @override
  String get notificationsStatusSubtitle =>
      'Notify when your partner updates their activity or mood';

  @override
  String get notificationsChannelAndroid =>
      'Android push active via Firebase (FCM HTTP v1)';

  @override
  String get notificationsChannelIos =>
      'In-App & Local notifications active (iOS remote push deferred)';

  @override
  String bannerNewNote(String name) {
    return '$name sent a new little note 🤍';
  }

  @override
  String bannerStatusUpdated(String name) {
    return '$name updated their status ✨';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceSubtitle => 'Choose how your shared space looks';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceLight => 'Light';

  @override
  String get errorInvalidCredentials =>
      'That email or password doesn\'t look right, try again';

  @override
  String get errorEmailTaken =>
      'This email already has an account, try signing in';

  @override
  String get errorWeakPassword =>
      'That password is a little weak, try a longer one';

  @override
  String get errorInvalidEmail =>
      'That email doesn\'t look right, please check it';

  @override
  String get errorEmailNotConfirmed => 'Please confirm your email first';

  @override
  String get errorAlreadyPaired => 'You\'re already paired with a partner';

  @override
  String get errorInviteInvalid => 'That code isn\'t valid or was already used';

  @override
  String get errorInviteExpired => 'That code has expired, ask for a new one';

  @override
  String get errorInviteOwn =>
      'That\'s your own invite code, share it with your partner';

  @override
  String get errorCoupleFull => 'This space already has two people';

  @override
  String get errorProfileFirst => 'Finish your profile first, then try again';

  @override
  String get errorSessionExpired => 'Your session ended, please sign in again';

  @override
  String interactionRequestTitle(String gesture) {
    return 'Sent you a $gesture request 🤍';
  }

  @override
  String get button_accept_request => 'Accept';

  @override
  String get button_decline_request => 'Not right now';

  @override
  String interactionAcceptedBanner(String name) {
    return '$name accepted your request 🤍';
  }

  @override
  String interactionDeclinedBanner(String name) {
    return '$name: not right now, still close 🤍';
  }

  @override
  String get interactionRequestExpired => 'This request has expired';

  @override
  String get kissVariantCheek => 'On the cheek';

  @override
  String get kissVariantHead => 'On the head';

  @override
  String get activity_at_work_girl => 'At university';

  @override
  String get activity_working_girl => 'Busy at home';

  @override
  String get activity_relaxing_girl => 'Relaxing';

  @override
  String get activity_sleeping_girl => 'Sleeping';

  @override
  String get mood_happy_girl => 'Happy';

  @override
  String get mood_calm_girl => 'Calm';

  @override
  String get mood_sad_girl => 'Sad';

  @override
  String get mood_upset_girl => 'Upset';

  @override
  String get mood_missing_you_girl => 'Missing You';

  @override
  String get availability_available_girl => 'Available';

  @override
  String get availability_do_not_disturb_girl => 'A bit busy';

  @override
  String get statusAvailabilityTitle_girl => 'Can you reply?';

  @override
  String get preset_sleeping_label_girl => 'Going to sleep';

  @override
  String get preset_work_label_girl => 'At university';

  @override
  String get preset_free_label_girl => 'Free for you';

  @override
  String get ambienceMorningGreeting_girl => 'Good morning, lovely ☀️';

  @override
  String get ambienceAfternoonGreeting_girl =>
      'Hope your day is light and sweet 🌤️';

  @override
  String get ambienceSunsetGreeting_girl => 'Almost done with your day 🌇';

  @override
  String get ambienceNightGreeting_girl => 'Still up or heading to sleep? 🌙';

  @override
  String get interactionsSectionTitle_girl => 'Send him something';

  @override
  String get notesInputHint_girl => 'Leave him a sweet note...';

  @override
  String get notesQuickPick3_girl => 'Drink some water 💧';

  @override
  String get statusPartnerEmpty_girl => 'No status shared yet';

  @override
  String interactionAcceptedBanner_girl(String name) {
    return '$name accepted your request 🤍';
  }

  @override
  String interactionDeclinedBanner_girl(String name) {
    return '$name: not right now, still close 🤍';
  }

  @override
  String get statusActivityTitle_girl => 'Activity';

  @override
  String get notesEmpty_girl =>
      'No little notes yet. Leave him the first sweet note 🤍';

  @override
  String get notesQuickPick1_girl => 'Thinking of you 🤍';

  @override
  String get notesQuickPick4_girl => 'Missing your smile';

  @override
  String get notesRateLimitError_girl =>
      'Wait a few seconds before sending another note';

  @override
  String get interactionRateLimitError_girl =>
      'Wait a few seconds before sending the same gesture again';

  @override
  String get sweetJarInputHint_girl => 'Leave a sweet note for later...';

  @override
  String get settingsNotificationsSubtitle_girl =>
      'Choose which partner updates notify you';

  @override
  String get settingsAppearanceSubtitle_girl =>
      'Choose how your shared space looks';

  @override
  String get settingsUnpairConfirm_girl =>
      'Unpair from this couple? Both of you will be free to pair again.';

  @override
  String get settingsDeleteConfirm_girl =>
      'Delete your account and all data permanently?';

  @override
  String get welcomeEnvelopeTapToOpen_girl => 'Tap to open the envelope';

  @override
  String get welcomeEnvelopeEnterSpace_girl => 'Enter Our Space';
}
