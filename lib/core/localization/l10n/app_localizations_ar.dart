// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'بينّا';

  @override
  String get appSubtitle => 'عالمنا الصغير إحنا الاتنين 🤍';

  @override
  String get activity_studying => 'بذاكر';

  @override
  String get activity_at_work => 'في الشغل';

  @override
  String get activity_working => 'شغال على حاجة';

  @override
  String get activity_coding => 'ببرمج';

  @override
  String get activity_homework => 'بكتب ملاحظات';

  @override
  String get activity_break => 'باخد بريك';

  @override
  String get activity_sleeping => 'نايم';

  @override
  String get activity_relaxing => 'رايق';

  @override
  String get mood_normal => 'عادي';

  @override
  String get mood_happy => 'مبسوط';

  @override
  String get mood_calm => 'هادي';

  @override
  String get mood_sad => 'حزين';

  @override
  String get mood_upset => 'متضايق';

  @override
  String get mood_missing_you => 'وحشتيني';

  @override
  String get availability_available => 'فاضي';

  @override
  String get availability_can_call => 'تقدري ترني عليّ';

  @override
  String get availability_reply_later => 'هرد بعدين';

  @override
  String get availability_do_not_disturb => 'مشغول شوية';

  @override
  String get preset_sleeping_label => 'داخل أنام';

  @override
  String get preset_studying_label => 'بذاكر';

  @override
  String get preset_work_label => 'في الشغل';

  @override
  String get preset_free_label => 'فاضي';

  @override
  String get interaction_hug => 'حضن';

  @override
  String get interaction_kiss => 'بوسة';

  @override
  String get interaction_cheer_up => 'فرفشي';

  @override
  String get interaction_im_here => 'أنا هنا جنبك';

  @override
  String get interaction_thinking_of_you => 'بفكر فيكي';

  @override
  String get interaction_good_night => 'تصبحي على خير';

  @override
  String get button_send => 'إرسال';

  @override
  String get button_reply => 'رد';

  @override
  String get button_reply_back => 'بالمثل';

  @override
  String get button_edit => 'تعديل';

  @override
  String get button_delete => 'حذف';

  @override
  String get button_skip => 'تخطي';

  @override
  String get error_offline => 'مفيش نت عندي دلوقتي';

  @override
  String get error_sync_failed => 'لسه التحديث متبعتش، هنجرب تاني بهدوء';

  @override
  String get time_now => 'لسه دلوقتي';

  @override
  String time_minutes_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $count دقيقة',
      many: 'من $count دقيقة',
      few: 'من $count دقايق',
      two: 'من دقيقتين',
      one: 'من دقيقة',
    );
    return '$_temp0';
  }

  @override
  String time_days_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $count يوم',
      many: 'من $count يوم',
      few: 'من $count أيام',
      two: 'من يومين',
      one: 'من يوم',
    );
    return '$_temp0';
  }

  @override
  String get time_stale_indicator => 'متحدّث من شوية';

  @override
  String get authLoginTitle => 'أهلاً تاني 🤍';

  @override
  String get authSignupTitle => 'مساحتنا الخاصة 🤍';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authLoginButton => 'تسجيل الدخول';

  @override
  String get authSignupButton => 'إنشاء حساب';

  @override
  String get authSwitchToSignup => 'أول مرة هنا؟ إنشاء حساب';

  @override
  String get authSwitchToLogin => 'في حساب بالفعل؟ تسجيل الدخول';

  @override
  String get authEmailConfirmNotice =>
      'رسالة التأكيد وصلت على الإيميل — بعد تأكيد الحساب الدخول شغال على طول 🤍';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authResetPasswordTitle => 'استعادة كلمة المرور';

  @override
  String get authResetPasswordHint =>
      'البريد الإلكتروني المسجّل — هيتبعت عليه رابط لتغيير كلمة المرور 🤍';

  @override
  String get authResetPasswordSend => 'إرسال الرابط';

  @override
  String get authResetPasswordSent =>
      'بعتنا رابط تغيير كلمة المرور على الإيميل 🤍';

  @override
  String get onboardingNameTitle => 'نكتب الاسم إيه هنا؟';

  @override
  String get onboardingNameHint => 'الاسم الظاهر';

  @override
  String get onboardingBirthDateLabel => 'تاريخ الميلاد (اختياري)';

  @override
  String get onboardingBirthDatePick => 'اختيار التاريخ';

  @override
  String get onboardingBirthDateClear => 'تخطي';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingCharacterTitle => 'مين فينا دلوقتي؟';

  @override
  String get characterBoyLabel => 'محمد';

  @override
  String get characterGirlLabel => 'تسبيح';

  @override
  String get pairingTitle => 'نربط حساباتنا 🤍';

  @override
  String get pairingCreateTab => 'إنشاء مساحتنا';

  @override
  String get pairingJoinTab => 'انضمام بالكود';

  @override
  String get pairingWelcomeHint => 'رسالة ترحيب نبدأ بيها مساحتنا...';

  @override
  String get pairingCreateButton => 'إنشاء كود الدعوة';

  @override
  String get pairingCodeLabel => 'كود الدعوة';

  @override
  String get pairingCodeHint => 'يُستخدم مرة واحدة · صالح لمدة 24 ساعة';

  @override
  String get pairingCopyCode => 'نسخ الكود';

  @override
  String get pairingCodeCopied => 'تم نسخ كود الدعوة';

  @override
  String get pairingRegenerateCode => 'كود جديد';

  @override
  String get pairingWaitingPartner => 'مستنيك تدخلي الكود...';

  @override
  String get pairingRefreshStatus => 'تحديث الحالة';

  @override
  String get pairingEnterCodeHint => 'كود الدعوة (8 حروف)';

  @override
  String get pairingJoinButton => 'انضمام';

  @override
  String get homeDay1Title => 'بينّا 🤍';

  @override
  String homePairedWith(String name) {
    return 'مع $name 🤍';
  }

  @override
  String get homeWaitingPartnerCard => 'مستنيك تنضمي ليا هنا 🤍';

  @override
  String get homeDay1Banner => 'مساحتنا جاهزة 🤍';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsProfile => 'الملف الشخصي';

  @override
  String get settingsUnpair => 'فك الربط';

  @override
  String get settingsUnpairConfirm =>
      'نفك الربط دلوقتي؟ نقدر نربط تاني في أي وقت.';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteConfirm => 'حذف الحساب وكل البيانات نهائياً؟';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get statusMySectionTitle => 'حالتي دلوقتي';

  @override
  String get statusPartnerSectionTitle => 'حالتها دلوقتي';

  @override
  String get statusQuickPresetsTitle => 'اختصارات سريعة';

  @override
  String get statusActivityTitle => 'بعمل إيه';

  @override
  String get statusMoodTitle => 'المود';

  @override
  String get statusAvailabilityTitle => 'أقدر أرد؟';

  @override
  String get statusOfflinePending => 'محفوظ هنا · هيتبعت أول ما النت يرجع';

  @override
  String get statusPartnerEmpty => 'لسه محطش حالة';

  @override
  String time_hours_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $count ساعة',
      many: 'من $count ساعة',
      few: 'من $count ساعات',
      two: 'من ساعتين',
      one: 'من ساعة',
    );
    return '$_temp0';
  }

  @override
  String get welcomeEnvelopeTitle => 'رسالة مستنياني 🤍';

  @override
  String get welcomeEnvelopeTapToOpen => 'اضغط لفتح الظرف';

  @override
  String get welcomeEnvelopeEnterSpace => 'يلا على مساحتنا 🤍';

  @override
  String get welcomeEnvelopeDefaultMessage =>
      'عملتلك المكان ده عشان نفضل قريبين حتى لو مشغولين 🤍';

  @override
  String get settingsReplayWelcome => 'إعادة عرض ظرف الترحيب';

  @override
  String get notesSectionTitle => 'رسايل صغيرة';

  @override
  String get notesInputHint => 'سيبلها كلمة حلوة...';

  @override
  String get notesEmpty => 'مفيش رسايل صغيرة لسه 🤍';

  @override
  String get notesQuickPick1 => 'وحشتيني 🤍';

  @override
  String get notesQuickPick2 => 'ربنا يهون يومك';

  @override
  String get notesQuickPick3 => 'اشربي مية 💧';

  @override
  String get notesQuickPick4 => 'مبسوط إنك في حياتي';

  @override
  String get notesRateLimitError => 'استنى كام ثانية قبل ما تبعت رسالة تانية';

  @override
  String get interactionsSectionTitle => 'ابعتلها حاجة';

  @override
  String interactionsIncomingTitle(String gesture) {
    return 'بعتلك $gesture';
  }

  @override
  String get interactionRateLimitError => 'استنى كام ثانية قبل ما تبعت تاني';

  @override
  String get interactionDetailTitle => 'لحظة بينّا 🤍';

  @override
  String get settingsReduceMotion => 'تقليل الحركة';

  @override
  String get settingsReduceMotionSubtitle => 'إيقاف الحركات والنجوم المتحركة';

  @override
  String get ambienceMorningGreeting => 'صباح الفل';

  @override
  String get ambienceAfternoonGreeting => 'يومك يعدي على خير';

  @override
  String get ambienceSunsetGreeting => 'قربت تخلص يومك';

  @override
  String get ambienceNightGreeting => 'سهران ولا داخل تنام؟';

  @override
  String takeoverReceivedBanner(String name, String gesture) {
    return '$name بعتلك $gesture';
  }

  @override
  String takeoverReceivedBanner_girl(String name, String gesture) {
    return '$name بعتتلك $gesture';
  }

  @override
  String get sweetJarTitle => 'برطمان الكلام الحلو';

  @override
  String get sweetJarDrawButton => 'سحب رسالة';

  @override
  String get sweetJarDrawAgainButton => 'سحب رسالة تانية';

  @override
  String get sweetJarAddButton => 'إضافة رسالة';

  @override
  String get sweetJarEditTitle => 'تعديل الرسالة';

  @override
  String get sweetJarInputHint => 'سيبلها كلمة حلوة نفتحها بعدين...';

  @override
  String get sweetJarEmpty => 'برطمان كلامنا الحلو مستني أول رسالة مننا 🤍';

  @override
  String get sweetJarEmptyCategory => 'مفيش رسايل في التصنيف ده لسه.';

  @override
  String get sweetJarAllCategories => 'الكل';

  @override
  String get sweetJarCategoryGeneral => 'عام';

  @override
  String get sweetJarCategoryMissMe => 'لما توحشيني';

  @override
  String get sweetJarCategorySad => 'وقت الزعل';

  @override
  String get sweetJarCategoryStudying => 'للمذاكرة';

  @override
  String get sweetJarCategoryMorning => 'الصباح';

  @override
  String get sweetJarDeleteConfirm => 'حذف الرسالة دي من برطمان الكلام الحلو؟';

  @override
  String get syncMagicLabel => 'نفس الإحساس دلوقتي 🤍';

  @override
  String get settingsTogetherMode => 'وضع مع بعض';

  @override
  String get settingsTogetherModeSubtitle => 'مشهد واحد لما نعمل نفس الحاجة';

  @override
  String get settingsNotificationsTitle => 'الإشعارات';

  @override
  String get settingsNotificationsSubtitle => 'اختار الإشعارات اللي تحب توصلك';

  @override
  String get settingsHideActivity => 'إخفاء النشاط مؤقتًا';

  @override
  String get settingsHideActivitySubtitle => 'يبان إني رايق مع إظهار المود';

  @override
  String get notificationsIndependentHint =>
      'التفضيلات دي مستقلة تمامًا عن حالتك (فاضي / هرد بعدين / مشغول).';

  @override
  String get notificationsIndependentHint_girl =>
      'التفضيلات دي مستقلة تمامًا عن حالتك (فاضية / هرد بعدين / مشغولة).';

  @override
  String get notificationsNotesTitle => 'الرسايل الصغيرة';

  @override
  String get notificationsNotesSubtitle =>
      'إشعار لما تسيبلي كلمة حلوة (من غير ما الكلام يبان على القفل)';

  @override
  String get notificationsInteractionsTitle => 'التفاعلات والمشاعر';

  @override
  String get notificationsInteractionsSubtitle =>
      'إشعار لما تبعتلي حضن أو بوسة أو لمسة اهتمام';

  @override
  String get notificationsStatusTitle => 'تحديثات الحالة';

  @override
  String get notificationsStatusSubtitle => 'إشعار لما تغيّر حالتها أو مودها';

  @override
  String get notificationsChannelAndroid => 'الإشعارات شغّالة على موبايلك 🤍';

  @override
  String get notificationsChannelIos =>
      'إشعارات داخل التطبيق ومحلية (إشعارات iOS عن بُعد مؤجلة)';

  @override
  String bannerNewNote(String name) {
    return '$name سابلك كلمة حلوة 💌';
  }

  @override
  String bannerStatusUpdated(String name) {
    return '$name حدّث حالته دلوقتي ✨';
  }

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsAppearanceSubtitle => 'نختار شكل مساحتنا';

  @override
  String get appearanceSectionDark => 'ثيمات ليلية';

  @override
  String get appearanceSectionLight => 'ثيمات نهارية';

  @override
  String get appearanceDark => 'ليل بينّا';

  @override
  String get appearanceLight => 'غيمة لافندر';

  @override
  String get appearanceModernTwilight => 'سحر الشفق';

  @override
  String get appearanceRoyalNavy => 'كحلي ملكي';

  @override
  String get appearanceOceanNight => 'بحر الليل';

  @override
  String get appearanceVelvetRose => 'ورد المخمل';

  @override
  String get appearanceMochaNight => 'قهوة بالليل';

  @override
  String get appearanceAzureBreeze => 'نسيم السما';

  @override
  String get appearanceWarmIvory => 'حرير وكريم';

  @override
  String get appearanceSageMorning => 'نعناع الصبح';

  @override
  String get appearancePeachGlow => 'دفا الغروب';

  @override
  String get appearanceDarkSubtitle => 'ليل هادي ونجوم دافية';

  @override
  String get appearanceLightSubtitle => 'صباحي ناعم بلمسة بنفسجي هادية';

  @override
  String get appearanceModernTwilightSubtitle => 'نيلي عميق بلمسة بنفسجي ناعمة';

  @override
  String get appearanceRoyalNavySubtitle => 'كحلي عميق بلمسة دهبي هادية';

  @override
  String get appearanceOceanNightSubtitle => 'كحلي أزرق بلمسة سماوي ناعمة';

  @override
  String get appearanceVelvetRoseSubtitle => 'دافي ورومانسي بلمسة وردي ناعمة';

  @override
  String get appearanceMochaNightSubtitle => 'بني دافي بلمسة كراميل رايقة';

  @override
  String get appearanceAzureBreezeSubtitle => 'أزرق سماوي صافي وتفاصيل كحلي';

  @override
  String get appearanceWarmIvorySubtitle => 'فاتح كريمي راقي ومريح للعين';

  @override
  String get appearanceSageMorningSubtitle => 'هدوء طبيعي ناعم ومريح للعين';

  @override
  String get appearancePeachGlowSubtitle => 'خوخي ناعم بلمسة غروب دافية';

  @override
  String get settingsWidget => 'مظهر الودجت';

  @override
  String get settingsWidgetSubtitle => 'شكل وتفاصيل الودجت على الشاشة الرئيسية';

  @override
  String get widgetSettingsTitle => 'مظهر الودجت';

  @override
  String get widgetPreviewDisclaimer =>
      'معاينة تصميم — الشكل الحقيقي بيظهر على شاشتك الرئيسية';

  @override
  String get widgetSizeMedium => 'متوسط';

  @override
  String get widgetSizeSmall => 'صغير';

  @override
  String get widgetFollowAppTheme => 'يتبع ثيم التطبيق';

  @override
  String get widgetFollowAppThemeSubtitle => 'يتغيّر تلقائيًا مع مظهر التطبيق';

  @override
  String get widgetCustomThemeLabel => 'ثيم الودجت المخصص';

  @override
  String get widgetContentSection => 'تفاصيل العرض';

  @override
  String get widgetShowNote => 'إظهار فقاعة آخر رسالة';

  @override
  String get widgetShowAvailability => 'إظهار شارة التوفر';

  @override
  String get widgetShowLabels => 'إظهار النشاط والمزاج';

  @override
  String get widgetShowSync => 'إظهار وقت التحديث والعدّاد';

  @override
  String get widgetAnimEnabled => 'أنيميشن الحضن والبوسة';

  @override
  String get widgetAnimEnabledSubtitle =>
      'حركة ناعمة جوه الودجت عند قبول التفاعل';

  @override
  String get widgetPinButton => 'تثبيت الودجت على الشاشة الرئيسية';

  @override
  String get widgetPinRequested => 'تم إرسال طلب تثبيت الودجت';

  @override
  String get widgetPinUnsupported =>
      'التثبيت المباشر غير مدعوم — يمكن إضافة الودجت من قائمة الودجت في الشاشة الرئيسية';

  @override
  String get settingsAccountSection => 'الحساب';

  @override
  String get interactionSendBack => 'رد بالمثل 🤍';

  @override
  String get outfitColorsTitle => 'ألوان اللبس';

  @override
  String get outfitColorsSubtitle => 'غيّر لون الهودي والبنطلون في أي وقت';

  @override
  String get outfitCustomHexLabel => 'كود اللون (HEX)';

  @override
  String get outfitHexHint => '#1F6F5B';

  @override
  String get outfitInvalidHex => 'اكتب كود لون صحيح زي #1F6F5B';

  @override
  String get outfitResetDefault => 'الرجوع للون الافتراضي';

  @override
  String get outfitPieceBoyHoodie => 'الهودي';

  @override
  String get outfitPieceBoyPants => 'البنطلون';

  @override
  String get outfitPieceGirlHijab => 'الطرحة';

  @override
  String get outfitPieceGirlTop => 'البلوفر';

  @override
  String get outfitPieceGirlSkirt => 'الجيبة';

  @override
  String get errorInvalidCredentials => 'الإيميل أو كلمة المرور مش مظبوطين';

  @override
  String get errorEmailTaken =>
      'الإيميل ده عليه حساب بالفعل — تسجيل الدخول من هنا';

  @override
  String get errorWeakPassword => 'كلمة المرور ضعيفة شوية، محتاجة تكون أطول';

  @override
  String get errorInvalidEmail => 'الإيميل ده شكله مش مظبوط';

  @override
  String get errorEmailNotConfirmed => 'لازم تأكيد الحساب من الإيميل الأول';

  @override
  String get errorAlreadyPaired => 'إحنا مربوطين ببعض بالفعل 🤍';

  @override
  String get errorInviteInvalid => 'الكود ده مش صالح أو اتستخدم قبل كده';

  @override
  String get errorInviteExpired => 'الكود ده انتهت صلاحيته، لازم كود جديد';

  @override
  String get errorInviteOwn => 'ده كودنا — ابعتهولها عشان نربط';

  @override
  String get errorCoupleFull => 'مساحتنا مربوطة بينّا بالفعل 🤍';

  @override
  String get errorProfileFirst => 'لازم استكمال الملف الشخصي الأول';

  @override
  String get errorSessionExpired => 'الجلسة خلصت، مطلوب تسجيل الدخول تاني';

  @override
  String interactionRequestTitle(String gesture) {
    return 'طالب منك $gesture 🤍';
  }

  @override
  String get button_accept_request => 'قبول';

  @override
  String get button_decline_request => 'مش دلوقتي';

  @override
  String interactionAcceptedBanner(String name) {
    return '$name قبل 🤍';
  }

  @override
  String interactionDeclinedBanner(String name) {
    return '$name مشغول شوية دلوقتي، بس هيجيلك 🤍';
  }

  @override
  String get interactionRequestExpired => 'الطلب ده انتهى وقته';

  @override
  String get kissVariantCheek => 'على الخد';

  @override
  String get kissVariantHead => 'على الرأس';

  @override
  String get activity_at_work_girl => 'في الجامعة';

  @override
  String get activity_working_girl => 'بنضّف البيت';

  @override
  String get activity_coding_girl => 'ببرمج';

  @override
  String get activity_homework_girl => 'بكتب واجبات';

  @override
  String get activity_relaxing_girl => 'رايقة';

  @override
  String get activity_sleeping_girl => 'نايمة';

  @override
  String get mood_happy_girl => 'مبسوطة';

  @override
  String get mood_calm_girl => 'هادية';

  @override
  String get mood_sad_girl => 'حزينة';

  @override
  String get mood_upset_girl => 'متضايقة';

  @override
  String get mood_missing_you_girl => 'وحشتني';

  @override
  String get availability_available_girl => 'فاضية';

  @override
  String get availability_can_call_girl => 'تقدر ترن عليّ';

  @override
  String get availability_do_not_disturb_girl => 'مشغولة شوية';

  @override
  String get statusAvailabilityTitle_girl => 'تقدري تردي؟';

  @override
  String get preset_sleeping_label_girl => 'داخلة أنام';

  @override
  String get preset_work_label_girl => 'في الجامعة';

  @override
  String get preset_free_label_girl => 'فاضية';

  @override
  String get ambienceMorningGreeting_girl => 'صباح الفل يا جميلة';

  @override
  String get ambienceAfternoonGreeting_girl => 'يا رب يومك يبقى خفيف وحلو';

  @override
  String get ambienceSunsetGreeting_girl => 'قربتي تخلصي يومك';

  @override
  String get ambienceNightGreeting_girl => 'سهرانة ولا داخلة تنامي؟';

  @override
  String get interactionsSectionTitle_girl => 'ابعتيلي حاجة';

  @override
  String get notesInputHint_girl => 'سيبيلي كلمة حلوة...';

  @override
  String get notesQuickPick3_girl => 'اشرب مية 💧';

  @override
  String get statusPartnerEmpty_girl => 'لسه محطتش حالة';

  @override
  String get pairingWaitingPartner_girl => 'مستنياه يدخل الكود...';

  @override
  String get homeWaitingPartnerCard_girl => 'مستنياه ينضم لينا هنا 🤍';

  @override
  String get welcomeEnvelopeTitle_girl => 'رسالة مني ليكي 🤍';

  @override
  String get welcomeEnvelopeTapToOpen_girl => 'اضغطي لفتح الظرف';

  @override
  String get outfitColorsSubtitle_girl =>
      'غيّري ألوان الطرحة والبلوفر والجيبة في أي وقت';

  @override
  String bannerNewNote_girl(String name) {
    return '$name سابتلك كلمة حلوة 💌';
  }

  @override
  String bannerStatusUpdated_girl(String name) {
    return '$name حدّثت حالتها دلوقتي ✨';
  }

  @override
  String get settingsHideActivitySubtitle_girl =>
      'يبان إني رايقة مع إظهار المود';

  @override
  String get notificationsNotesSubtitle_girl =>
      'إشعار لما أسيبلك كلمة حلوة (من غير ما الكلام يبان على القفل)';

  @override
  String get notificationsInteractionsSubtitle_girl =>
      'إشعار لما أبعتلك حضن أو بوسة أو لمسة اهتمام';

  @override
  String get notificationsStatusSubtitle_girl =>
      'إشعار لما أغيّر حالتي أو مودي';

  @override
  String get errorInviteOwn_girl => 'ده كودنا — ابعتيهولي عشان نربط';

  @override
  String interactionRequestTitle_girl(String gesture) {
    return 'طالبة منك $gesture 🤍';
  }

  @override
  String interactionAcceptedBanner_girl(String name) {
    return '$name قبلت 🤍';
  }

  @override
  String interactionDeclinedBanner_girl(String name) {
    return '$name مشغولة شوية دلوقتي، بس هتجيلك 🤍';
  }

  @override
  String get statusActivityTitle_girl => 'بتعملي إيه';

  @override
  String get notesQuickPick1_girl => 'وحشتني 🤍';

  @override
  String get notesQuickPick4_girl => 'مبسوطة إنك في حياتي';

  @override
  String get notesRateLimitError_girl =>
      'استني كام ثانية قبل ما تبعتي رسالة تانية';

  @override
  String get interactionRateLimitError_girl =>
      'استني كام ثانية قبل ما تبعتي تاني';

  @override
  String get sweetJarInputHint_girl => 'سيبيلي كلمة حلوة نفتحها بعدين...';

  @override
  String get settingsNotificationsSubtitle_girl =>
      'اختاري الإشعارات اللي تحبي توصلك';

  @override
  String get settingsAppearanceSubtitle_girl => 'اختاري شكل مساحتنا';

  @override
  String get interaction_cheer_up_girl => 'فرفش';

  @override
  String get interaction_thinking_of_you_girl => 'بفكر فيك';

  @override
  String get interaction_good_night_girl => 'تصبح على خير';

  @override
  String interactionsIncomingTitle_girl(String gesture) {
    return 'بعتتلك $gesture';
  }

  @override
  String get sweetJarCategoryMissMe_girl => 'لما توحشني';

  @override
  String get kissVariantSheetTitle => 'تختار بوسة فين؟';

  @override
  String get kissVariantSheetTitle_girl => 'تختاري بوسة فين؟';

  @override
  String get outfitSliderHue => 'اللون';

  @override
  String get outfitSliderSaturation => 'قوة اللون';

  @override
  String get outfitSliderLightness => 'فاتح / غامق';

  @override
  String get outfitResetShort => 'الافتراضي';

  @override
  String get interactionActionHug => 'احضنها 🤍';

  @override
  String get interactionActionHug_girl => 'احضنيه 🤍';

  @override
  String get interactionActionKissCheek => 'بوسها 🤍';

  @override
  String get interactionActionKissCheek_girl => 'بوسيه 🤍';

  @override
  String get interactionActionKissHead => 'بوس راسها 🤍';

  @override
  String get interactionActionKissHead_girl => 'بوسي راسه 🤍';

  @override
  String get interactionActionCheerUp => 'فرفشها 🤍';

  @override
  String get interactionActionCheerUp_girl => 'فرفشيه 🤍';

  @override
  String get interactionActionImHere => 'أنا هنا جنبك 🤍';

  @override
  String get interactionActionThinkingOfYou => 'بفكر فيكي 🤍';

  @override
  String get interactionActionThinkingOfYou_girl => 'بفكر فيك 🤍';

  @override
  String get interactionActionGoodNight => 'تصبحي على خير 🤍';

  @override
  String get interactionActionGoodNight_girl => 'تصبح على خير 🤍';

  @override
  String get interactionActionSent => 'تم الإرسال 🤍';

  @override
  String get quickNotesManageTitle => 'الرسايل السريعة';

  @override
  String get quickNotesAddHint => 'رسالة سريعة جديدة...';

  @override
  String get quickNotesAddButton => 'إضافة';

  @override
  String get quickNotesEditTitle => 'تعديل الرسالة السريعة';

  @override
  String get quickNotesSaveButton => 'حفظ';

  @override
  String get quickNotesResetButton => 'استعادة الافتراضي';

  @override
  String get quickNotesManageTooltip => 'إضافة أو تعديل الرسايل السريعة';

  @override
  String get giftIntroFromTo => 'من محمد لـ تسبيح 🤍';

  @override
  String get giftIntroPage1Title => 'عملتلك مكان صغير لينا إحنا وبس';

  @override
  String get giftIntroPage1Body =>
      'مكان هادي مفيش فيه غيرنا.. عشان حتى لو مشغولين أو بعيد عن بعض، نفضل حاسين ببعض طول اليوم.';

  @override
  String get giftIntroPage1Cta => 'كمّلي 🤍';

  @override
  String get giftIntroPage2Title => 'حاجات صغيرة.. بس تفرق';

  @override
  String get giftIntroPage2Line1 =>
      'تشوفي أنا بعمل إيه ومودي إيه من غير ما تسألي';

  @override
  String get giftIntroPage2Line2 =>
      'حضن أو بوسة أو كلمة حلوة توصلك على طول على شاشتك';

  @override
  String get giftIntroPage2Line3 =>
      'برطمان كلام حلو.. تفتحي منه وقت ما تحتاجي تبتسمي';

  @override
  String get giftIntroPage2Cta => 'وفيه كمان..';

  @override
  String get giftIntroPage3Title => 'هديتك جاهزة يا تسبيح';

  @override
  String get giftIntroPage3Body => 'ده مكانّا الخاص.. افتحيه وندخل فيه سوا 🤍';

  @override
  String get giftIntroPage3Cta => 'افتحي هديتك 🤍';

  @override
  String get giftIntroSkip => 'تخطي';

  @override
  String get welcomeEnvelopeSignature => '— بينّا 🤍';

  @override
  String get welcomeEnvelopeSignature_girl => '— منّي ليكي 🤍';

  @override
  String get settingsReplayIntro => 'إعادة عرض مقدمة الهدية';

  @override
  String get authNewPasswordTitle => 'كلمة مرور جديدة';

  @override
  String get authNewPasswordHint => 'كلمة المرور الجديدة (6 أحرف على الأقل)';

  @override
  String get authNewPasswordConfirmHint => 'تأكيد كلمة المرور الجديدة';

  @override
  String get authNewPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authNewPasswordSaved => 'تم تحديث كلمة المرور بنجاح 🤍';
}
