import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Between Us'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A little world for two'**
  String get appSubtitle;

  /// No description provided for @activity_studying.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get activity_studying;

  /// No description provided for @activity_at_work.
  ///
  /// In en, this message translates to:
  /// **'At Work'**
  String get activity_at_work;

  /// No description provided for @activity_working.
  ///
  /// In en, this message translates to:
  /// **'Working on something'**
  String get activity_working;

  /// No description provided for @activity_break.
  ///
  /// In en, this message translates to:
  /// **'Taking a Break'**
  String get activity_break;

  /// No description provided for @activity_sleeping.
  ///
  /// In en, this message translates to:
  /// **'Sleeping'**
  String get activity_sleeping;

  /// No description provided for @activity_relaxing.
  ///
  /// In en, this message translates to:
  /// **'Relaxing'**
  String get activity_relaxing;

  /// No description provided for @mood_normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get mood_normal;

  /// No description provided for @mood_happy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get mood_happy;

  /// No description provided for @mood_calm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get mood_calm;

  /// No description provided for @mood_sad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get mood_sad;

  /// No description provided for @mood_upset.
  ///
  /// In en, this message translates to:
  /// **'Upset'**
  String get mood_upset;

  /// No description provided for @mood_missing_you.
  ///
  /// In en, this message translates to:
  /// **'Missing You'**
  String get mood_missing_you;

  /// No description provided for @availability_available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availability_available;

  /// No description provided for @availability_reply_later.
  ///
  /// In en, this message translates to:
  /// **'Reply Later'**
  String get availability_reply_later;

  /// No description provided for @availability_do_not_disturb.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb'**
  String get availability_do_not_disturb;

  /// No description provided for @preset_sleeping_label.
  ///
  /// In en, this message translates to:
  /// **'Going to sleep'**
  String get preset_sleeping_label;

  /// No description provided for @preset_studying_label.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get preset_studying_label;

  /// No description provided for @preset_work_label.
  ///
  /// In en, this message translates to:
  /// **'At work'**
  String get preset_work_label;

  /// No description provided for @preset_free_label.
  ///
  /// In en, this message translates to:
  /// **'Free for you'**
  String get preset_free_label;

  /// No description provided for @interaction_hug.
  ///
  /// In en, this message translates to:
  /// **'Hug'**
  String get interaction_hug;

  /// No description provided for @interaction_kiss.
  ///
  /// In en, this message translates to:
  /// **'Kiss'**
  String get interaction_kiss;

  /// No description provided for @interaction_cheer_up.
  ///
  /// In en, this message translates to:
  /// **'Cheer Up'**
  String get interaction_cheer_up;

  /// No description provided for @interaction_im_here.
  ///
  /// In en, this message translates to:
  /// **'I\'m Here'**
  String get interaction_im_here;

  /// No description provided for @interaction_thinking_of_you.
  ///
  /// In en, this message translates to:
  /// **'Thinking of You'**
  String get interaction_thinking_of_you;

  /// No description provided for @interaction_good_night.
  ///
  /// In en, this message translates to:
  /// **'Good Night'**
  String get interaction_good_night;

  /// No description provided for @button_send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get button_send;

  /// No description provided for @button_reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get button_reply;

  /// No description provided for @button_reply_back.
  ///
  /// In en, this message translates to:
  /// **'Send Back'**
  String get button_reply_back;

  /// No description provided for @button_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get button_edit;

  /// No description provided for @button_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get button_delete;

  /// No description provided for @error_offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline right now'**
  String get error_offline;

  /// No description provided for @error_sync_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync just yet, will retry gently'**
  String get error_sync_failed;

  /// No description provided for @time_now.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get time_now;

  /// No description provided for @time_minutes_ago.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String time_minutes_ago(int count);

  /// No description provided for @time_days_ago.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String time_days_ago(int count);

  /// No description provided for @time_stale_indicator.
  ///
  /// In en, this message translates to:
  /// **'Updated a while ago'**
  String get time_stale_indicator;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authLoginTitle;

  /// No description provided for @authSignupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Space'**
  String get authSignupTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authLoginButton;

  /// No description provided for @authSignupButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authSignupButton;

  /// No description provided for @authSwitchToSignup.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authSwitchToSignup;

  /// No description provided for @authSwitchToLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authSwitchToLogin;

  /// No description provided for @authEmailConfirmNotice.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get authEmailConfirmNotice;

  /// No description provided for @onboardingNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should your partner call you?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your display name'**
  String get onboardingNameHint;

  /// No description provided for @onboardingBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Birth date (optional)'**
  String get onboardingBirthDateLabel;

  /// No description provided for @onboardingBirthDatePick.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get onboardingBirthDatePick;

  /// No description provided for @onboardingBirthDateClear.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingBirthDateClear;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your character'**
  String get onboardingCharacterTitle;

  /// No description provided for @characterBoyLabel.
  ///
  /// In en, this message translates to:
  /// **'Mohamed (Boy)'**
  String get characterBoyLabel;

  /// No description provided for @characterGirlLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh (Girl)'**
  String get characterGirlLabel;

  /// No description provided for @pairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Together'**
  String get pairingTitle;

  /// No description provided for @pairingCreateTab.
  ///
  /// In en, this message translates to:
  /// **'Create Space'**
  String get pairingCreateTab;

  /// No description provided for @pairingJoinTab.
  ///
  /// In en, this message translates to:
  /// **'Join Partner'**
  String get pairingJoinTab;

  /// No description provided for @pairingWelcomeHint.
  ///
  /// In en, this message translates to:
  /// **'Optional welcome message for your partner...'**
  String get pairingWelcomeHint;

  /// No description provided for @pairingCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create Couple & Get Code'**
  String get pairingCreateButton;

  /// No description provided for @pairingCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Invite Code'**
  String get pairingCodeLabel;

  /// No description provided for @pairingCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Single-use · Expires in 24 hours'**
  String get pairingCodeHint;

  /// No description provided for @pairingCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get pairingCopyCode;

  /// No description provided for @pairingCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get pairingCodeCopied;

  /// No description provided for @pairingRegenerateCode.
  ///
  /// In en, this message translates to:
  /// **'New Code'**
  String get pairingRegenerateCode;

  /// No description provided for @pairingWaitingPartner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to enter the code...'**
  String get pairingWaitingPartner;

  /// No description provided for @pairingRefreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Check if joined'**
  String get pairingRefreshStatus;

  /// No description provided for @pairingEnterCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 8-character invite code'**
  String get pairingEnterCodeHint;

  /// No description provided for @pairingJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join Couple'**
  String get pairingJoinButton;

  /// No description provided for @homeDay1Title.
  ///
  /// In en, this message translates to:
  /// **'Between Us 🤍'**
  String get homeDay1Title;

  /// No description provided for @homePairedWith.
  ///
  /// In en, this message translates to:
  /// **'With {name} 🤍'**
  String homePairedWith(String name);

  /// No description provided for @homeWaitingPartnerCard.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to join'**
  String get homeWaitingPartnerCard;

  /// No description provided for @homeDay1Banner.
  ///
  /// In en, this message translates to:
  /// **'Day 1 Foundation Ready · Live status & widgets arrive next'**
  String get homeDay1Banner;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsUnpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair Couple'**
  String get settingsUnpair;

  /// No description provided for @settingsUnpairConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unpair from this couple? Both of you will be free to pair again.'**
  String get settingsUnpairConfirm;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your account and all data permanently?'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsSignOut;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @statusMySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Status'**
  String get statusMySectionTitle;

  /// No description provided for @statusPartnerSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner Status'**
  String get statusPartnerSectionTitle;

  /// No description provided for @statusQuickPresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Presets'**
  String get statusQuickPresetsTitle;

  /// No description provided for @statusActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get statusActivityTitle;

  /// No description provided for @statusMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get statusMoodTitle;

  /// No description provided for @statusAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get statusAvailabilityTitle;

  /// No description provided for @statusOfflinePending.
  ///
  /// In en, this message translates to:
  /// **'Saved offline · will sync when back online'**
  String get statusOfflinePending;

  /// No description provided for @statusPartnerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No status shared yet'**
  String get statusPartnerEmpty;

  /// No description provided for @time_hours_ago.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String time_hours_ago(int count);

  /// No description provided for @welcomeEnvelopeTitle.
  ///
  /// In en, this message translates to:
  /// **'A Note Waiting For You'**
  String get welcomeEnvelopeTitle;

  /// No description provided for @welcomeEnvelopeTapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the envelope'**
  String get welcomeEnvelopeTapToOpen;

  /// No description provided for @welcomeEnvelopeEnterSpace.
  ///
  /// In en, this message translates to:
  /// **'Enter Our Space'**
  String get welcomeEnvelopeEnterSpace;

  /// No description provided for @welcomeEnvelopeDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'I built this little place so we always stay close, even on busy days 🤍'**
  String get welcomeEnvelopeDefaultMessage;

  /// No description provided for @settingsReplayWelcome.
  ///
  /// In en, this message translates to:
  /// **'Replay Welcome Envelope'**
  String get settingsReplayWelcome;

  /// No description provided for @notesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Little Notes'**
  String get notesSectionTitle;

  /// No description provided for @notesInputHint.
  ///
  /// In en, this message translates to:
  /// **'Leave her a sweet note...'**
  String get notesInputHint;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No little notes yet. Send the first warm note.'**
  String get notesEmpty;

  /// No description provided for @notesQuickPick1.
  ///
  /// In en, this message translates to:
  /// **'Thinking of you 🤍'**
  String get notesQuickPick1;

  /// No description provided for @notesQuickPick2.
  ///
  /// In en, this message translates to:
  /// **'Hope your day is gentle'**
  String get notesQuickPick2;

  /// No description provided for @notesQuickPick3.
  ///
  /// In en, this message translates to:
  /// **'Drink some water 💧'**
  String get notesQuickPick3;

  /// No description provided for @notesQuickPick4.
  ///
  /// In en, this message translates to:
  /// **'Missing your smile'**
  String get notesQuickPick4;

  /// No description provided for @notesRateLimitError.
  ///
  /// In en, this message translates to:
  /// **'Wait a few seconds before sending another note'**
  String get notesRateLimitError;

  /// No description provided for @interactionsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a Gesture'**
  String get interactionsSectionTitle;

  /// No description provided for @interactionsIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent you {gesture}'**
  String interactionsIncomingTitle(String gesture);

  /// No description provided for @interactionRateLimitError.
  ///
  /// In en, this message translates to:
  /// **'Wait a few seconds before sending the same gesture again'**
  String get interactionRateLimitError;

  /// No description provided for @interactionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared Moment'**
  String get interactionDetailTitle;

  /// No description provided for @settingsReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce Motion'**
  String get settingsReduceMotion;

  /// No description provided for @settingsReduceMotionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pause breathing, sparkles, and overlay motion'**
  String get settingsReduceMotionSubtitle;

  /// No description provided for @ambienceMorningGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good morning ☀️'**
  String get ambienceMorningGreeting;

  /// No description provided for @ambienceAfternoonGreeting.
  ///
  /// In en, this message translates to:
  /// **'Gentle afternoon 🌤️'**
  String get ambienceAfternoonGreeting;

  /// No description provided for @ambienceSunsetGreeting.
  ///
  /// In en, this message translates to:
  /// **'Cozy sunset 🌇'**
  String get ambienceSunsetGreeting;

  /// No description provided for @ambienceNightGreeting.
  ///
  /// In en, this message translates to:
  /// **'Starry night 🌙'**
  String get ambienceNightGreeting;

  /// No description provided for @takeoverReceivedBanner.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you {gesture}'**
  String takeoverReceivedBanner(String name, String gesture);

  /// No description provided for @sweetJarTitle.
  ///
  /// In en, this message translates to:
  /// **'Sweet Jar'**
  String get sweetJarTitle;

  /// No description provided for @sweetJarDrawButton.
  ///
  /// In en, this message translates to:
  /// **'Draw a Note ✨'**
  String get sweetJarDrawButton;

  /// No description provided for @sweetJarDrawAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Draw Another'**
  String get sweetJarDrawAgainButton;

  /// No description provided for @sweetJarAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get sweetJarAddButton;

  /// No description provided for @sweetJarEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Note'**
  String get sweetJarEditTitle;

  /// No description provided for @sweetJarInputHint.
  ///
  /// In en, this message translates to:
  /// **'Leave a warm note for later (max 200 chars)...'**
  String get sweetJarInputHint;

  /// No description provided for @sweetJarEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your Sweet Jar is waiting for the first note.'**
  String get sweetJarEmpty;

  /// No description provided for @sweetJarEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No notes in this category yet.'**
  String get sweetJarEmptyCategory;

  /// No description provided for @sweetJarAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sweetJarAllCategories;

  /// No description provided for @sweetJarCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General 💛'**
  String get sweetJarCategoryGeneral;

  /// No description provided for @sweetJarCategoryMissMe.
  ///
  /// In en, this message translates to:
  /// **'Miss Me 🤍'**
  String get sweetJarCategoryMissMe;

  /// No description provided for @sweetJarCategorySad.
  ///
  /// In en, this message translates to:
  /// **'When Sad 🫂'**
  String get sweetJarCategorySad;

  /// No description provided for @sweetJarCategoryStudying.
  ///
  /// In en, this message translates to:
  /// **'Studying 📚'**
  String get sweetJarCategoryStudying;

  /// No description provided for @sweetJarCategoryMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning ☀️'**
  String get sweetJarCategoryMorning;

  /// No description provided for @sweetJarDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this note from your Sweet Jar?'**
  String get sweetJarDeleteConfirm;

  /// No description provided for @syncMagicLabel.
  ///
  /// In en, this message translates to:
  /// **'In sync right now 🤍'**
  String get syncMagicLabel;

  /// No description provided for @settingsTogetherMode.
  ///
  /// In en, this message translates to:
  /// **'Together Mode'**
  String get settingsTogetherMode;

  /// No description provided for @settingsTogetherModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Combine your characters into a shared scene when doing the same activity'**
  String get settingsTogetherModeSubtitle;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which partner updates notify you'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsHideActivity.
  ///
  /// In en, this message translates to:
  /// **'Hide Activity Temporarily'**
  String get settingsHideActivity;

  /// No description provided for @settingsHideActivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows Relaxing to your partner while keeping Mood and Availability visible'**
  String get settingsHideActivitySubtitle;

  /// No description provided for @notificationsIndependentHint.
  ///
  /// In en, this message translates to:
  /// **'These toggles work independently of your Availability status.'**
  String get notificationsIndependentHint;

  /// No description provided for @notificationsNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Little Notes'**
  String get notificationsNotesTitle;

  /// No description provided for @notificationsNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify gently when your partner sends a new note (text stays private on lock screen)'**
  String get notificationsNotesSubtitle;

  /// No description provided for @notificationsInteractionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactions & Gestures'**
  String get notificationsInteractionsTitle;

  /// No description provided for @notificationsInteractionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify when your partner sends a hug, kiss, or gesture'**
  String get notificationsInteractionsSubtitle;

  /// No description provided for @notificationsStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Status Changes'**
  String get notificationsStatusTitle;

  /// No description provided for @notificationsStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify when your partner updates their activity or mood'**
  String get notificationsStatusSubtitle;

  /// No description provided for @notificationsChannelAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android push active via Firebase (FCM HTTP v1)'**
  String get notificationsChannelAndroid;

  /// No description provided for @notificationsChannelIos.
  ///
  /// In en, this message translates to:
  /// **'In-App & Local notifications active (iOS remote push deferred)'**
  String get notificationsChannelIos;

  /// No description provided for @bannerNewNote.
  ///
  /// In en, this message translates to:
  /// **'{name} sent a new little note 🤍'**
  String bannerNewNote(String name);

  /// No description provided for @bannerStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} updated their status ✨'**
  String bannerStatusUpdated(String name);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how your shared space looks'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email or password doesn\'t look right, try again'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account, try signing in'**
  String get errorEmailTaken;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is a little weak, try a longer one'**
  String get errorWeakPassword;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email doesn\'t look right, please check it'**
  String get errorInvalidEmail;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your email first'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorAlreadyPaired.
  ///
  /// In en, this message translates to:
  /// **'You\'re already paired with a partner'**
  String get errorAlreadyPaired;

  /// No description provided for @errorInviteInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t valid or was already used'**
  String get errorInviteInvalid;

  /// No description provided for @errorInviteExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired, ask for a new one'**
  String get errorInviteExpired;

  /// No description provided for @errorInviteOwn.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own invite code, share it with your partner'**
  String get errorInviteOwn;

  /// No description provided for @errorCoupleFull.
  ///
  /// In en, this message translates to:
  /// **'This space already has two people'**
  String get errorCoupleFull;

  /// No description provided for @errorProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish your profile first, then try again'**
  String get errorProfileFirst;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended, please sign in again'**
  String get errorSessionExpired;

  /// No description provided for @interactionRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent you a {gesture} request 🤍'**
  String interactionRequestTitle(String gesture);

  /// No description provided for @button_accept_request.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get button_accept_request;

  /// No description provided for @button_decline_request.
  ///
  /// In en, this message translates to:
  /// **'Not right now'**
  String get button_decline_request;

  /// No description provided for @interactionAcceptedBanner.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your request 🤍'**
  String interactionAcceptedBanner(String name);

  /// No description provided for @interactionDeclinedBanner.
  ///
  /// In en, this message translates to:
  /// **'{name}: not right now, still close 🤍'**
  String interactionDeclinedBanner(String name);

  /// No description provided for @interactionRequestExpired.
  ///
  /// In en, this message translates to:
  /// **'This request has expired'**
  String get interactionRequestExpired;

  /// No description provided for @kissVariantCheek.
  ///
  /// In en, this message translates to:
  /// **'On the cheek'**
  String get kissVariantCheek;

  /// No description provided for @kissVariantHead.
  ///
  /// In en, this message translates to:
  /// **'On the head'**
  String get kissVariantHead;

  /// No description provided for @activity_at_work_girl.
  ///
  /// In en, this message translates to:
  /// **'At university'**
  String get activity_at_work_girl;

  /// No description provided for @activity_working_girl.
  ///
  /// In en, this message translates to:
  /// **'Busy at home'**
  String get activity_working_girl;

  /// No description provided for @activity_relaxing_girl.
  ///
  /// In en, this message translates to:
  /// **'Relaxing'**
  String get activity_relaxing_girl;

  /// No description provided for @activity_sleeping_girl.
  ///
  /// In en, this message translates to:
  /// **'Sleeping'**
  String get activity_sleeping_girl;

  /// No description provided for @mood_happy_girl.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get mood_happy_girl;

  /// No description provided for @mood_calm_girl.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get mood_calm_girl;

  /// No description provided for @mood_sad_girl.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get mood_sad_girl;

  /// No description provided for @mood_upset_girl.
  ///
  /// In en, this message translates to:
  /// **'Upset'**
  String get mood_upset_girl;

  /// No description provided for @mood_missing_you_girl.
  ///
  /// In en, this message translates to:
  /// **'Missing You'**
  String get mood_missing_you_girl;

  /// No description provided for @availability_available_girl.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availability_available_girl;

  /// No description provided for @availability_do_not_disturb_girl.
  ///
  /// In en, this message translates to:
  /// **'A bit busy'**
  String get availability_do_not_disturb_girl;

  /// No description provided for @statusAvailabilityTitle_girl.
  ///
  /// In en, this message translates to:
  /// **'Can you reply?'**
  String get statusAvailabilityTitle_girl;

  /// No description provided for @preset_sleeping_label_girl.
  ///
  /// In en, this message translates to:
  /// **'Going to sleep'**
  String get preset_sleeping_label_girl;

  /// No description provided for @preset_work_label_girl.
  ///
  /// In en, this message translates to:
  /// **'At university'**
  String get preset_work_label_girl;

  /// No description provided for @preset_free_label_girl.
  ///
  /// In en, this message translates to:
  /// **'Free for you'**
  String get preset_free_label_girl;

  /// No description provided for @ambienceMorningGreeting_girl.
  ///
  /// In en, this message translates to:
  /// **'Good morning, lovely ☀️'**
  String get ambienceMorningGreeting_girl;

  /// No description provided for @ambienceAfternoonGreeting_girl.
  ///
  /// In en, this message translates to:
  /// **'Hope your day is light and sweet 🌤️'**
  String get ambienceAfternoonGreeting_girl;

  /// No description provided for @ambienceSunsetGreeting_girl.
  ///
  /// In en, this message translates to:
  /// **'Almost done with your day 🌇'**
  String get ambienceSunsetGreeting_girl;

  /// No description provided for @ambienceNightGreeting_girl.
  ///
  /// In en, this message translates to:
  /// **'Still up or heading to sleep? 🌙'**
  String get ambienceNightGreeting_girl;

  /// No description provided for @interactionsSectionTitle_girl.
  ///
  /// In en, this message translates to:
  /// **'Send him something'**
  String get interactionsSectionTitle_girl;

  /// No description provided for @notesInputHint_girl.
  ///
  /// In en, this message translates to:
  /// **'Leave him a sweet note...'**
  String get notesInputHint_girl;

  /// No description provided for @notesQuickPick3_girl.
  ///
  /// In en, this message translates to:
  /// **'Drink some water 💧'**
  String get notesQuickPick3_girl;

  /// No description provided for @statusPartnerEmpty_girl.
  ///
  /// In en, this message translates to:
  /// **'No status shared yet'**
  String get statusPartnerEmpty_girl;

  /// No description provided for @interactionAcceptedBanner_girl.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your request 🤍'**
  String interactionAcceptedBanner_girl(String name);

  /// No description provided for @interactionDeclinedBanner_girl.
  ///
  /// In en, this message translates to:
  /// **'{name}: not right now, still close 🤍'**
  String interactionDeclinedBanner_girl(String name);

  /// No description provided for @statusActivityTitle_girl.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get statusActivityTitle_girl;

  /// No description provided for @notesEmpty_girl.
  ///
  /// In en, this message translates to:
  /// **'No little notes yet. Leave him the first sweet note 🤍'**
  String get notesEmpty_girl;

  /// No description provided for @notesQuickPick1_girl.
  ///
  /// In en, this message translates to:
  /// **'Thinking of you 🤍'**
  String get notesQuickPick1_girl;

  /// No description provided for @notesQuickPick4_girl.
  ///
  /// In en, this message translates to:
  /// **'Missing your smile'**
  String get notesQuickPick4_girl;

  /// No description provided for @notesRateLimitError_girl.
  ///
  /// In en, this message translates to:
  /// **'Wait a few seconds before sending another note'**
  String get notesRateLimitError_girl;

  /// No description provided for @interactionRateLimitError_girl.
  ///
  /// In en, this message translates to:
  /// **'Wait a few seconds before sending the same gesture again'**
  String get interactionRateLimitError_girl;

  /// No description provided for @sweetJarInputHint_girl.
  ///
  /// In en, this message translates to:
  /// **'Leave a sweet note for later...'**
  String get sweetJarInputHint_girl;

  /// No description provided for @settingsNotificationsSubtitle_girl.
  ///
  /// In en, this message translates to:
  /// **'Choose which partner updates notify you'**
  String get settingsNotificationsSubtitle_girl;

  /// No description provided for @settingsAppearanceSubtitle_girl.
  ///
  /// In en, this message translates to:
  /// **'Choose how your shared space looks'**
  String get settingsAppearanceSubtitle_girl;

  /// No description provided for @settingsUnpairConfirm_girl.
  ///
  /// In en, this message translates to:
  /// **'Unpair from this couple? Both of you will be free to pair again.'**
  String get settingsUnpairConfirm_girl;

  /// No description provided for @settingsDeleteConfirm_girl.
  ///
  /// In en, this message translates to:
  /// **'Delete your account and all data permanently?'**
  String get settingsDeleteConfirm_girl;

  /// No description provided for @welcomeEnvelopeTapToOpen_girl.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the envelope'**
  String get welcomeEnvelopeTapToOpen_girl;

  /// No description provided for @welcomeEnvelopeEnterSpace_girl.
  ///
  /// In en, this message translates to:
  /// **'Enter Our Space'**
  String get welcomeEnvelopeEnterSpace_girl;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
