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
  String get appSubtitle => 'Our little world for just the two of us 🤍';

  @override
  String get activity_studying => 'Studying';

  @override
  String get activity_at_work => 'At work';

  @override
  String get activity_working => 'Working on something';

  @override
  String get activity_coding => 'Coding';

  @override
  String get activity_homework => 'Writing Notes';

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
  String get availability_can_call => 'Call anytime';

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
  String get preset_free_label => 'Available';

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
  String get button_skip => 'Skip';

  @override
  String get error_offline => 'No internet connection right now';

  @override
  String get error_sync_failed => 'Not synced yet, will retry gently';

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
  String get authLoginTitle => 'Welcome Back 🤍';

  @override
  String get authSignupTitle => 'Our Private Space 🤍';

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
      'Confirmation link sent by email — confirm to sign in.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authResetPasswordTitle => 'Reset Password';

  @override
  String get authResetPasswordHint =>
      'Enter your email and we\'ll send a reset link 🤍';

  @override
  String get authResetPasswordSend => 'Send Reset Link';

  @override
  String get authResetPasswordSent =>
      'Password reset link sent to your email 🤍';

  @override
  String get onboardingNameTitle => 'What name should we show here?';

  @override
  String get onboardingNameHint => 'Display name';

  @override
  String get onboardingBirthDateLabel => 'Birth date (optional)';

  @override
  String get onboardingBirthDatePick => 'Choose date';

  @override
  String get onboardingBirthDateClear => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingCharacterTitle => 'Who is signing in?';

  @override
  String get characterBoyLabel => 'Mohamed';

  @override
  String get characterGirlLabel => 'Tasbeeh';

  @override
  String get pairingTitle => 'Link Our Accounts 🤍';

  @override
  String get pairingCreateTab => 'Create Our Space';

  @override
  String get pairingJoinTab => 'Join With Code';

  @override
  String get pairingWelcomeHint => 'Leave a warm welcome note for us...';

  @override
  String get pairingCreateButton => 'Create Invite Code';

  @override
  String get pairingCodeLabel => 'Invite Code';

  @override
  String get pairingCodeHint => 'Single-use · Expires in 24 hours';

  @override
  String get pairingCopyCode => 'Copy Code';

  @override
  String get pairingCodeCopied => 'Invite code copied';

  @override
  String get pairingRegenerateCode => 'New Code';

  @override
  String get pairingWaitingPartner => 'Waiting for you to enter our code...';

  @override
  String get pairingRefreshStatus => 'Check Status';

  @override
  String get pairingEnterCodeHint => '8-character invite code';

  @override
  String get pairingJoinButton => 'Join';

  @override
  String get homeDay1Title => 'Between Us 🤍';

  @override
  String homePairedWith(String name) {
    return 'With $name 🤍';
  }

  @override
  String get homeWaitingPartnerCard => 'Waiting for you to join me here 🤍';

  @override
  String get homeDay1Banner => 'Our space is ready 🤍';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsUnpair => 'Unpair';

  @override
  String get settingsUnpairConfirm =>
      'Unpair right now? We can always pair back anytime.';

  @override
  String get settingsDeleteAccount => 'Delete Account';

  @override
  String get settingsDeleteConfirm =>
      'Delete this account and all data permanently?';

  @override
  String get settingsSignOut => 'Sign Out';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get statusMySectionTitle => 'My Status Right Now';

  @override
  String get statusPartnerSectionTitle => 'Her Status';

  @override
  String get statusQuickPresetsTitle => 'Quick Presets';

  @override
  String get statusActivityTitle => 'What I\'m Doing';

  @override
  String get statusMoodTitle => 'Mood';

  @override
  String get statusAvailabilityTitle => 'Can You Reply?';

  @override
  String get statusOfflinePending => 'Saved here · will sync once online';

  @override
  String get statusPartnerEmpty => 'No status shared yet';

  @override
  String time_hours_ago(int count) {
    return '${count}h ago';
  }

  @override
  String get welcomeEnvelopeTitle => 'A Note Waiting For Me 🤍';

  @override
  String get welcomeEnvelopeTapToOpen => 'Tap to open the envelope';

  @override
  String get welcomeEnvelopeEnterSpace => 'Enter Our Space 🤍';

  @override
  String get welcomeEnvelopeDefaultMessage =>
      'I built this little place for us so we stay close even on busy days 🤍';

  @override
  String get settingsReplayWelcome => 'Replay Welcome Envelope';

  @override
  String get notesSectionTitle => 'Little Notes';

  @override
  String get notesInputHint => 'Leave her a sweet note...';

  @override
  String get notesEmpty => 'No little notes yet 🤍';

  @override
  String get notesQuickPick1 => 'Missing you 🤍';

  @override
  String get notesQuickPick2 => 'May your day be gentle';

  @override
  String get notesQuickPick3 => 'Drink some water 💧';

  @override
  String get notesQuickPick4 => 'So glad you\'re in my life';

  @override
  String get notesRateLimitError =>
      'Wait a few seconds before sending another note';

  @override
  String get interactionsSectionTitle => 'Send Her Something';

  @override
  String interactionsIncomingTitle(String gesture) {
    return 'Sent you $gesture';
  }

  @override
  String get interactionRateLimitError =>
      'Wait a few seconds before sending again';

  @override
  String get interactionDetailTitle => 'A Moment Between Us 🤍';

  @override
  String get settingsReduceMotion => 'Reduce Motion';

  @override
  String get settingsReduceMotionSubtitle => 'Pause ambient & moment motion';

  @override
  String get ambienceMorningGreeting => 'Good morning';

  @override
  String get ambienceAfternoonGreeting => 'Hope your day goes gently';

  @override
  String get ambienceSunsetGreeting => 'Cozy sunset';

  @override
  String get ambienceNightGreeting => 'Up late or heading to bed?';

  @override
  String takeoverReceivedBanner(String name, String gesture) {
    return '$name sent you $gesture';
  }

  @override
  String takeoverReceivedBanner_girl(String name, String gesture) {
    return '$name sent you $gesture';
  }

  @override
  String get sweetJarTitle => 'Sweet Jar';

  @override
  String get sweetJarDrawButton => 'Draw a Note';

  @override
  String get sweetJarDrawAgainButton => 'Draw Another';

  @override
  String get sweetJarAddButton => 'Add Note';

  @override
  String get sweetJarEditTitle => 'Edit Note';

  @override
  String get sweetJarInputHint => 'Leave her a warm note for us later...';

  @override
  String get sweetJarEmpty => 'Our Sweet Jar is waiting for our first note 🤍';

  @override
  String get sweetJarEmptyCategory => 'No notes in this category yet.';

  @override
  String get sweetJarAllCategories => 'All';

  @override
  String get sweetJarCategoryGeneral => 'General';

  @override
  String get sweetJarCategoryMissMe => 'Miss Me';

  @override
  String get sweetJarCategorySad => 'When Sad';

  @override
  String get sweetJarCategoryStudying => 'Studying';

  @override
  String get sweetJarCategoryMorning => 'Morning';

  @override
  String get sweetJarDeleteConfirm => 'Delete this note from our Sweet Jar?';

  @override
  String get syncMagicLabel => 'Feeling the same right now 🤍';

  @override
  String get settingsTogetherMode => 'Together mode';

  @override
  String get settingsTogetherModeSubtitle =>
      'One shared scene for same activity';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsSubtitle => 'Choose which updates reach you';

  @override
  String get settingsHideActivity => 'Hide Activity Temporarily';

  @override
  String get settingsHideActivitySubtitle => 'Show relaxing; keep mood visible';

  @override
  String get notificationsIndependentHint =>
      'These settings work independently of availability.';

  @override
  String get notificationsIndependentHint_girl =>
      'These settings work independently of availability.';

  @override
  String get notificationsNotesTitle => 'Little Notes';

  @override
  String get notificationsNotesSubtitle =>
      'Notify when you leave me a sweet note (text stays hidden on lock screen)';

  @override
  String get notificationsInteractionsTitle => 'Interactions & Gestures';

  @override
  String get notificationsInteractionsSubtitle =>
      'Notify when you send me a hug, kiss, or gesture';

  @override
  String get notificationsStatusTitle => 'Status Changes';

  @override
  String get notificationsStatusSubtitle =>
      'Notify when she updates her activity or mood';

  @override
  String get notificationsChannelAndroid =>
      'Notifications are active on your phone 🤍';

  @override
  String get notificationsChannelIos =>
      'In-App & Local notifications active (iOS remote push deferred)';

  @override
  String bannerNewNote(String name) {
    return '$name left you a sweet note 💌';
  }

  @override
  String bannerStatusUpdated(String name) {
    return '$name updated his status ✨';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceSubtitle => 'Choose how our space looks';

  @override
  String get appearanceSectionDark => 'Night Themes';

  @override
  String get appearanceSectionLight => 'Daylight Themes';

  @override
  String get appearanceDark => 'Starry Us';

  @override
  String get appearanceLight => 'Lavender Cloud';

  @override
  String get appearanceModernTwilight => 'Twilight Glow';

  @override
  String get appearanceRoyalNavy => 'Royal Navy';

  @override
  String get appearanceOceanNight => 'Ocean Night';

  @override
  String get appearanceVelvetRose => 'Velvet Rose';

  @override
  String get appearanceMochaNight => 'Midnight Mocha';

  @override
  String get appearanceAzureBreeze => 'Azure Breeze';

  @override
  String get appearanceWarmIvory => 'Warm Silk';

  @override
  String get appearanceSageMorning => 'Morning Mint';

  @override
  String get appearancePeachGlow => 'Peach Glow';

  @override
  String get appearanceDarkSubtitle => 'Cozy starry night';

  @override
  String get appearanceLightSubtitle => 'Soft lavender daylight';

  @override
  String get appearanceModernTwilightSubtitle =>
      'Deep indigo with soft violet glass';

  @override
  String get appearanceRoyalNavySubtitle =>
      'Deep midnight navy with champagne gold';

  @override
  String get appearanceOceanNightSubtitle =>
      'Sapphire navy with soft sky-blue glow';

  @override
  String get appearanceVelvetRoseSubtitle =>
      'Warm candlelit plum with silk rose';

  @override
  String get appearanceMochaNightSubtitle =>
      'Roasted espresso with warm honey caramel';

  @override
  String get appearanceAzureBreezeSubtitle =>
      'Airy sky blue with classic navy ink';

  @override
  String get appearanceWarmIvorySubtitle =>
      'Editorial cream linen with deep rose';

  @override
  String get appearanceSageMorningSubtitle => 'Calm botanical daylight';

  @override
  String get appearancePeachGlowSubtitle => 'Sunlit peach with warm terracotta';

  @override
  String get settingsWidget => 'Widget Appearance';

  @override
  String get settingsWidgetSubtitle =>
      'Customize your home-screen widget look & details';

  @override
  String get widgetSettingsTitle => 'Widget Appearance';

  @override
  String get widgetPreviewDisclaimer =>
      'Design preview — final native widget renders on your home screen';

  @override
  String get widgetSizeMedium => 'Medium';

  @override
  String get widgetSizeSmall => 'Small';

  @override
  String get widgetFollowAppTheme => 'Follow App Theme';

  @override
  String get widgetFollowAppThemeSubtitle =>
      'Updates automatically whenever the app theme changes';

  @override
  String get widgetCustomThemeLabel => 'Custom Widget Theme';

  @override
  String get widgetContentSection => 'Display Details';

  @override
  String get widgetShowNote => 'Show latest note bubble';

  @override
  String get widgetShowAvailability => 'Show availability badge';

  @override
  String get widgetShowLabels => 'Show activity & mood';

  @override
  String get widgetShowSync => 'Show sync time & countdown';

  @override
  String get widgetAnimEnabled => 'Hug & kiss animation';

  @override
  String get widgetAnimEnabledSubtitle =>
      'Smooth 4-frame motion inside the widget when accepted';

  @override
  String get widgetPinButton => 'Pin Widget to Home Screen';

  @override
  String get widgetPinRequested => 'Widget pin prompt sent';

  @override
  String get widgetPinUnsupported =>
      'Direct pinning is unsupported — add the widget from your launcher';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get interactionSendBack => 'Send back 🤍';

  @override
  String get outfitColorsTitle => 'Outfit Colors';

  @override
  String get outfitColorsSubtitle => 'Customize hoodie & pants colors anytime';

  @override
  String get outfitCustomHexLabel => 'Color HEX Code';

  @override
  String get outfitHexHint => '#1F6F5B';

  @override
  String get outfitInvalidHex => 'Enter a valid HEX color like #1F6F5B';

  @override
  String get outfitResetDefault => 'Reset to Default';

  @override
  String get outfitPieceBoyHoodie => 'Hoodie';

  @override
  String get outfitPieceBoyPants => 'Pants';

  @override
  String get outfitPieceGirlHijab => 'Hijab';

  @override
  String get outfitPieceGirlTop => 'Sweater';

  @override
  String get outfitPieceGirlSkirt => 'Skirt';

  @override
  String get errorInvalidCredentials =>
      'Email or password doesn\'t match, try again';

  @override
  String get errorEmailTaken => 'This email already has an account — sign in';

  @override
  String get errorWeakPassword => 'That password needs to be a bit longer';

  @override
  String get errorInvalidEmail => 'That email doesn\'t look right';

  @override
  String get errorEmailNotConfirmed =>
      'Please confirm your account from email first';

  @override
  String get errorAlreadyPaired => 'We\'re already linked together 🤍';

  @override
  String get errorInviteInvalid => 'That code isn\'t valid or was already used';

  @override
  String get errorInviteExpired => 'That code expired — generate a new one';

  @override
  String get errorInviteOwn =>
      'That\'s our invite code — send it to her to link up';

  @override
  String get errorCoupleFull => 'Our space already has the two of us 🤍';

  @override
  String get errorProfileFirst => 'Please finish setting up the profile first';

  @override
  String get errorSessionExpired => 'Session ended — please sign in again';

  @override
  String interactionRequestTitle(String gesture) {
    return 'Asking you for a $gesture 🤍';
  }

  @override
  String get button_accept_request => 'Accept';

  @override
  String get button_decline_request => 'Not right now';

  @override
  String interactionAcceptedBanner(String name) {
    return '$name accepted 🤍';
  }

  @override
  String interactionDeclinedBanner(String name) {
    return '$name is busy right now, will come back to you 🤍';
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
  String get activity_working_girl => 'Cleaning at home';

  @override
  String get activity_coding_girl => 'Coding';

  @override
  String get activity_homework_girl => 'Doing Homework';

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
  String get availability_can_call_girl => 'Call anytime';

  @override
  String get availability_do_not_disturb_girl => 'A bit busy';

  @override
  String get statusAvailabilityTitle_girl => 'Can you reply?';

  @override
  String get preset_sleeping_label_girl => 'Going to sleep';

  @override
  String get preset_work_label_girl => 'At university';

  @override
  String get preset_free_label_girl => 'Available';

  @override
  String get ambienceMorningGreeting_girl => 'Good morning, lovely';

  @override
  String get ambienceAfternoonGreeting_girl =>
      'Hope your day is light and sweet';

  @override
  String get ambienceSunsetGreeting_girl => 'Almost done with your day';

  @override
  String get ambienceNightGreeting_girl => 'Still up or heading to sleep?';

  @override
  String get interactionsSectionTitle_girl => 'Send me something';

  @override
  String get notesInputHint_girl => 'Leave me a sweet note...';

  @override
  String get notesQuickPick3_girl => 'Drink some water 💧';

  @override
  String get statusPartnerEmpty_girl => 'No status shared yet';

  @override
  String get pairingWaitingPartner_girl =>
      'Waiting for him to enter the code...';

  @override
  String get homeWaitingPartnerCard_girl =>
      'Waiting for him to join us here 🤍';

  @override
  String get welcomeEnvelopeTitle_girl => 'A Note From Me To You 🤍';

  @override
  String get welcomeEnvelopeTapToOpen_girl => 'Tap to open the envelope';

  @override
  String get outfitColorsSubtitle_girl =>
      'Customize hijab, sweater & skirt colors anytime';

  @override
  String bannerNewNote_girl(String name) {
    return '$name left you a sweet note 💌';
  }

  @override
  String bannerStatusUpdated_girl(String name) {
    return '$name updated her status ✨';
  }

  @override
  String get settingsHideActivitySubtitle_girl =>
      'Show relaxing; keep mood visible';

  @override
  String get notificationsNotesSubtitle_girl =>
      'Notify when I leave you a sweet note (text stays hidden on lock screen)';

  @override
  String get notificationsInteractionsSubtitle_girl =>
      'Notify when I send you a hug, kiss, or gesture';

  @override
  String get notificationsStatusSubtitle_girl =>
      'Notify when I update my activity or mood';

  @override
  String get errorInviteOwn_girl =>
      'That\'s our invite code — send it to me to link up';

  @override
  String interactionRequestTitle_girl(String gesture) {
    return 'Asking you for a $gesture 🤍';
  }

  @override
  String interactionAcceptedBanner_girl(String name) {
    return '$name accepted 🤍';
  }

  @override
  String interactionDeclinedBanner_girl(String name) {
    return '$name is busy right now, will come back to you 🤍';
  }

  @override
  String get statusActivityTitle_girl => 'What Are You Doing';

  @override
  String get notesQuickPick1_girl => 'Missing you 🤍';

  @override
  String get notesQuickPick4_girl => 'So glad you\'re in my life';

  @override
  String get notesRateLimitError_girl =>
      'Wait a few seconds before sending another note';

  @override
  String get interactionRateLimitError_girl =>
      'Wait a few seconds before sending again';

  @override
  String get sweetJarInputHint_girl => 'Leave me a sweet note for us later...';

  @override
  String get settingsNotificationsSubtitle_girl =>
      'Choose which updates reach you';

  @override
  String get settingsAppearanceSubtitle_girl => 'Choose how our space looks';

  @override
  String get interaction_cheer_up_girl => 'Cheer Up';

  @override
  String get interaction_thinking_of_you_girl => 'Thinking of You';

  @override
  String get interaction_good_night_girl => 'Good Night';

  @override
  String interactionsIncomingTitle_girl(String gesture) {
    return 'Sent you $gesture';
  }

  @override
  String get sweetJarCategoryMissMe_girl => 'Miss Me';

  @override
  String get kissVariantSheetTitle => 'Choose a kiss';

  @override
  String get kissVariantSheetTitle_girl => 'Choose a kiss';

  @override
  String get outfitSliderHue => 'Color';

  @override
  String get outfitSliderSaturation => 'Vividness';

  @override
  String get outfitSliderLightness => 'Light / Dark';

  @override
  String get outfitResetShort => 'Default';

  @override
  String get interactionActionHug => 'Hug her back 🤍';

  @override
  String get interactionActionHug_girl => 'Hug him back 🤍';

  @override
  String get interactionActionKissCheek => 'Kiss her 🤍';

  @override
  String get interactionActionKissCheek_girl => 'Kiss him 🤍';

  @override
  String get interactionActionKissHead => 'Kiss her forehead 🤍';

  @override
  String get interactionActionKissHead_girl => 'Kiss his forehead 🤍';

  @override
  String get interactionActionCheerUp => 'Cheer her up 🤍';

  @override
  String get interactionActionCheerUp_girl => 'Cheer him up 🤍';

  @override
  String get interactionActionImHere => 'I\'m right here 🤍';

  @override
  String get interactionActionThinkingOfYou => 'Thinking of you 🤍';

  @override
  String get interactionActionThinkingOfYou_girl => 'Thinking of you 🤍';

  @override
  String get interactionActionGoodNight => 'Good night 🤍';

  @override
  String get interactionActionGoodNight_girl => 'Good night 🤍';

  @override
  String get interactionActionSent => 'Sent 🤍';

  @override
  String get quickNotesManageTitle => 'Quick notes';

  @override
  String get quickNotesAddHint => 'New quick note...';

  @override
  String get quickNotesAddButton => 'Add';

  @override
  String get quickNotesEditTitle => 'Edit quick note';

  @override
  String get quickNotesSaveButton => 'Save';

  @override
  String get quickNotesResetButton => 'Reset to defaults';

  @override
  String get quickNotesManageTooltip => 'Add or edit quick notes';

  @override
  String get giftIntroFromTo => 'From Mohamed to Tasbeeh 🤍';

  @override
  String get giftIntroPage1Title => 'I made a little place just for us';

  @override
  String get giftIntroPage1Body =>
      'A quiet space with nobody else.. so even when we\'re busy or apart, we still feel close all day.';

  @override
  String get giftIntroPage1Cta => 'Continue 🤍';

  @override
  String get giftIntroPage2Title => 'Little things.. that mean a lot';

  @override
  String get giftIntroPage2Line1 =>
      'See what I\'m doing and how I feel without even asking';

  @override
  String get giftIntroPage2Line2 =>
      'A hug, a kiss, or a sweet note right on your home screen';

  @override
  String get giftIntroPage2Line3 =>
      'A jar of sweet notes.. open one whenever you need a smile';

  @override
  String get giftIntroPage2Cta => 'And one more thing..';

  @override
  String get giftIntroPage3Title => 'Your gift is ready, Tasbeeh';

  @override
  String get giftIntroPage3Body =>
      'This is our private space.. open it and let\'s step in together 🤍';

  @override
  String get giftIntroPage3Cta => 'Open your gift 🤍';

  @override
  String get giftIntroSkip => 'Skip';

  @override
  String get welcomeEnvelopeSignature => '— Between Us 🤍';

  @override
  String get welcomeEnvelopeSignature_girl => '— From me to you 🤍';

  @override
  String get settingsReplayIntro => 'Replay Gift Intro';

  @override
  String get authNewPasswordTitle => 'New Password';

  @override
  String get authNewPasswordHint => 'New password (at least 6 characters)';

  @override
  String get authNewPasswordConfirmHint => 'Confirm new password';

  @override
  String get authNewPasswordMismatch => 'Passwords do not match';

  @override
  String get authNewPasswordSaved => 'Password updated successfully 🤍';
}
