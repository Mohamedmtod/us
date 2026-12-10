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
  String get appSubtitle => 'عالم صغير ليكم انتو الاتنين';

  @override
  String get activity_studying => 'بذاكر';

  @override
  String get activity_at_work => 'في الشغل';

  @override
  String get activity_working => 'شغال على حاجة';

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
  String get preset_free_label => 'فاضيلك';

  @override
  String get interaction_hug => 'حضن';

  @override
  String get interaction_kiss => 'بوسة';

  @override
  String get interaction_cheer_up => 'فرفش';

  @override
  String get interaction_im_here => 'أنا هنا جنبك';

  @override
  String get interaction_thinking_of_you => 'بفكر فيك';

  @override
  String get interaction_good_night => 'تصبح على خير';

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
  String get error_offline => 'مفيش اتصال بالإنترنت دلوقتي';

  @override
  String get error_sync_failed => 'التحديث متزامنش لسه، هنجرب تاني بهدوء';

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
  String get authSignupTitle => 'مساحتكم الخاصة 🤍';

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
      'رسالة التأكيد وصلت على الإيميل — بعد تأكيد الحساب يمكن تسجيل الدخول.';

  @override
  String get onboardingNameTitle => 'الاسم اللي يظهر لشريكك إيه؟';

  @override
  String get onboardingNameHint => 'اسمك الظاهر';

  @override
  String get onboardingBirthDateLabel => 'تاريخ الميلاد (اختياري)';

  @override
  String get onboardingBirthDatePick => 'اختيار التاريخ';

  @override
  String get onboardingBirthDateClear => 'تخطي';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingCharacterTitle => 'مين فيكم؟';

  @override
  String get characterBoyLabel => 'محمد (شاب)';

  @override
  String get characterGirlLabel => 'تسبيح (بنت)';

  @override
  String get pairingTitle => 'اربطوا حساباتكم';

  @override
  String get pairingCreateTab => 'إنشاء مساحة';

  @override
  String get pairingJoinTab => 'انضمام بكود';

  @override
  String get pairingWelcomeHint => 'رسالة ترحيب اختيارية لشريكك...';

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
  String get pairingWaitingPartner => 'في انتظار شريكك يدخل الكود...';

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
  String get homeWaitingPartnerCard => 'في انتظار انضمام شريكك';

  @override
  String get homeDay1Banner =>
      'أساس اليوم 1 جاهز · الحالات المباشرة والودجت جايين في الأيام الجاية';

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
      'متأكد إنك عايز تفك الربط؟ تقدروا تربطوا تاني بعدين.';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteConfirm =>
      'متأكد إنك عايز تحذف حسابك وبياناتك نهائياً؟';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get statusMySectionTitle => 'حالتك دلوقتي';

  @override
  String get statusPartnerSectionTitle => 'حالة شريكك';

  @override
  String get statusQuickPresetsTitle => 'اختصارات سريعة';

  @override
  String get statusActivityTitle => 'بتعمل إيه';

  @override
  String get statusMoodTitle => 'المود';

  @override
  String get statusAvailabilityTitle => 'تقدر ترد؟';

  @override
  String get statusOfflinePending => 'محفوظ محلياً · هيتزامن أول ما النت يرجع';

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
  String get welcomeEnvelopeTitle => 'رسالة مستنياك';

  @override
  String get welcomeEnvelopeTapToOpen => 'اضغط لفتح الظرف';

  @override
  String get welcomeEnvelopeEnterSpace => 'ادخل مساحتكم';

  @override
  String get welcomeEnvelopeDefaultMessage =>
      'عملتلك المكان ده عشان نفضل قريبين حتى لو مشغولين 🤍';

  @override
  String get settingsReplayWelcome => 'إعادة عرض ظرف الترحيب';

  @override
  String get notesSectionTitle => 'رسايل صغيرة';

  @override
  String get notesInputHint => 'سيب لها كلمة حلوة...';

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
  String get interactionDetailTitle => 'لحظة بينكم';

  @override
  String get settingsReduceMotion => 'تقليل الحركة';

  @override
  String get settingsReduceMotionSubtitle =>
      'إيقاف حركات التنفس والنجوم والمؤثرات المتحركة';

  @override
  String get ambienceMorningGreeting => 'صباح الفل ☀️';

  @override
  String get ambienceAfternoonGreeting => 'يومك يعدي على خير 🌤️';

  @override
  String get ambienceSunsetGreeting => 'قربت تخلص يومك 🌇';

  @override
  String get ambienceNightGreeting => 'سهران ولا داخل تنام؟ 🌙';

  @override
  String takeoverReceivedBanner(String name, String gesture) {
    return '$name بعتلك $gesture';
  }

  @override
  String get sweetJarTitle => 'برطمان الكلام الحلو';

  @override
  String get sweetJarDrawButton => 'سحب رسالة ✨';

  @override
  String get sweetJarDrawAgainButton => 'سحب رسالة تانية';

  @override
  String get sweetJarAddButton => 'إضافة رسالة';

  @override
  String get sweetJarEditTitle => 'تعديل الرسالة';

  @override
  String get sweetJarInputHint => 'سيب كلمة حلوة تفتحوها بعدين...';

  @override
  String get sweetJarEmpty => 'برطمان السعادة مستني أول رسالة حلوة منكم.';

  @override
  String get sweetJarEmptyCategory => 'مفيش رسايل في التصنيف ده لسه.';

  @override
  String get sweetJarAllCategories => 'الكل';

  @override
  String get sweetJarCategoryGeneral => 'عام 💛';

  @override
  String get sweetJarCategoryMissMe => 'لما توحشني 🤍';

  @override
  String get sweetJarCategorySad => 'وقت الزعل 🫂';

  @override
  String get sweetJarCategoryStudying => 'للمذاكرة 📚';

  @override
  String get sweetJarCategoryMorning => 'الصباح ☀️';

  @override
  String get sweetJarDeleteConfirm => 'تحذف الرسالة دي من برطمان الكلام الحلو؟';

  @override
  String get syncMagicLabel => 'نفس الإحساس دلوقتي 🤍';

  @override
  String get settingsTogetherMode => 'وضع مع بعض (Together)';

  @override
  String get settingsTogetherModeSubtitle =>
      'دمج الشخصيتين في مشهد واحد لما تعملوا نفس النشاط';

  @override
  String get settingsNotificationsTitle => 'الإشعارات';

  @override
  String get settingsNotificationsSubtitle => 'اختار التحديثات اللي حابب توصلك';

  @override
  String get settingsHideActivity => 'إخفاء النشاط مؤقتًا';

  @override
  String get settingsHideActivitySubtitle =>
      'يظهر لشريكك إنك مسترخي مع إبقاء المود والاستعداد ظاهرين';

  @override
  String get notificationsIndependentHint =>
      'التفضيلات دي مستقلة تمامًا عن حالتك (متاح / رد لاحقًا / عدم إزعاج).';

  @override
  String get notificationsNotesTitle => 'الرسايل الصغيرة';

  @override
  String get notificationsNotesSubtitle =>
      'إشعار لطيف عند وصول رسالة جديدة (بدون عرض نص الرسالة على شاشة القفل)';

  @override
  String get notificationsInteractionsTitle => 'التفاعلات والمشاعر';

  @override
  String get notificationsInteractionsSubtitle =>
      'إشعار عند إرسال حضن أو لمسة اهتمام';

  @override
  String get notificationsStatusTitle => 'تحديثات الحالة';

  @override
  String get notificationsStatusSubtitle =>
      'إشعار لما شريكك يغيّر نشاطه أو موده';

  @override
  String get notificationsChannelAndroid =>
      'إشعارات أندرويد مفعّلة عبر Firebase (FCM)';

  @override
  String get notificationsChannelIos =>
      'إشعارات داخل التطبيق ومحلية (إشعارات iOS عن بُعد مؤجلة)';

  @override
  String bannerNewNote(String name) {
    return '$name بعتلك رسالة صغيرة 🤍';
  }

  @override
  String bannerStatusUpdated(String name) {
    return '$name حدّث حالته دلوقتي ✨';
  }

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsAppearanceSubtitle => 'اختار مظهر مساحة بينكم';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get appearanceLight => 'فاتح';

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
  String get errorEmailNotConfirmed => 'محتاج تأكيد الحساب من الإيميل الأول';

  @override
  String get errorAlreadyPaired => 'تم الربط بالفعل مع شريك';

  @override
  String get errorInviteInvalid => 'الكود ده مش صالح أو اتستخدم قبل كده';

  @override
  String get errorInviteExpired => 'الكود ده انتهت صلاحيته، محتاج كود جديد';

  @override
  String get errorInviteOwn => 'ده كود الدعوة الخاص بيكم — للمشاركة مع الشريك';

  @override
  String get errorCoupleFull => 'المساحة دي فيها شخصين بالفعل';

  @override
  String get errorProfileFirst => 'محتاج استكمال الملف الشخصي الأول';

  @override
  String get errorSessionExpired => 'الجلسة خلصت، مطلوب تسجيل الدخول تاني';

  @override
  String interactionRequestTitle(String gesture) {
    return 'طلب منك $gesture 🤍';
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
  String get activity_working_girl => 'مشغولة في البيت';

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
  String get availability_do_not_disturb_girl => 'مشغولة شوية';

  @override
  String get statusAvailabilityTitle_girl => 'تقدري تردي؟';

  @override
  String get preset_sleeping_label_girl => 'داخلة أنام';

  @override
  String get preset_work_label_girl => 'في الجامعة';

  @override
  String get preset_free_label_girl => 'فاضيالك';

  @override
  String get ambienceMorningGreeting_girl => 'صباح الفل يا جميلة ☀️';

  @override
  String get ambienceAfternoonGreeting_girl => 'يا رب يومك يبقى خفيف وحلو 🌤️';

  @override
  String get ambienceSunsetGreeting_girl => 'قربت تخلصي يومك 🌇';

  @override
  String get ambienceNightGreeting_girl => 'سهرانة ولا داخلة تنامي؟ 🌙';

  @override
  String get interactionsSectionTitle_girl => 'ابعتيله حاجة';

  @override
  String get notesInputHint_girl => 'سيبي له كلمة حلوة...';

  @override
  String get notesQuickPick3_girl => 'اشرب مية 💧';

  @override
  String get statusPartnerEmpty_girl => 'لسه محطتش حالة';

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
  String get sweetJarDeleteConfirm_girl =>
      'تحذفي الرسالة دي من برطمان الكلام الحلو؟';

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
  String get sweetJarInputHint_girl => 'سيبي كلمة حلوة تفتحوها بعدين...';

  @override
  String get settingsNotificationsSubtitle_girl =>
      'اختاري التحديثات اللي حابة توصلك';

  @override
  String get settingsAppearanceSubtitle_girl => 'اختاري مظهر مساحة بينكم';

  @override
  String get settingsUnpairConfirm_girl =>
      'متأكدة إنك عايزة تفكي الربط؟ تقدروا تربطوا تاني بعدين.';

  @override
  String get settingsDeleteConfirm_girl =>
      'متأكدة إنك عايزة تحذفي حسابك وبياناتك نهائياً؟';

  @override
  String get welcomeEnvelopeTapToOpen_girl => 'اضغطي لفتح الظرف';

  @override
  String get welcomeEnvelopeEnterSpace_girl => 'ادخلي مساحتكم';
}
