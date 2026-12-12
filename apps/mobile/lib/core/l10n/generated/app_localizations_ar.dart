// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'AcciTrack';

  @override
  String get protoRibbon => 'تجريبي';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonDone => 'تم';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonLoading => 'جاري التحميل...';

  @override
  String get roleDriver => 'السائق';

  @override
  String get roleAdjuster => 'المحقق';

  @override
  String get roleTowDriver => 'سائق القطر';

  @override
  String get roleAdmin => 'المشرف';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabClaims => 'التصريحات';

  @override
  String get tabEmergency => 'الطوارئ';

  @override
  String get tabStorage => 'الوسائط';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get tabQueue => 'قائمة الانتظار';

  @override
  String get tabInbox => 'الرسائل';

  @override
  String get tabJobs => 'المهام';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabStats => 'الإحصائيات';

  @override
  String get tabCases => 'الملفات';

  @override
  String get galleryTitle => 'معرض عناصر التصميم';

  @override
  String get galleryButtons => 'الأزرار';

  @override
  String get galleryChips => 'شارات الحالة';

  @override
  String get galleryPlates => 'لوحات الترقيم';

  @override
  String get galleryFields => 'حقول الإدخال';

  @override
  String get gallerySkeletons => 'الهياكل التحميلية';

  @override
  String get galleryStates => 'الحالات التفاعلية والفارغة';

  @override
  String get galleryTimeline => 'مخطط الخطوات';

  @override
  String get offlineBannerMessage =>
      'أنت غير متصل بالإنترنت حالياً. ستتم مزامنة الإجراءات عند إعادة الاتصال.';

  @override
  String get emptyStateDefaultTitle => 'لا توجد عناصر حتى الآن';

  @override
  String get emptyStateDefaultSubtitle =>
      'عند توفر البيانات، ستظهر هنا مباشرة.';

  @override
  String get errorStateDefaultTitle => 'حدث خطأ غير متوقع';

  @override
  String get errorStateDefaultSubtitle =>
      'تعذر إتمام طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String get errorNetwork => 'خطأ في الاتصال بالشبكة. يرجى التحقق من اتصالك.';

  @override
  String get errorTimeout => 'انتهت مهلة الانتظار. يرجى المحاولة مرة أخرى.';

  @override
  String get errorUnauthenticated => 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorPermissionDenied => 'ليس لديك الصلاحية لتنفيذ هذا الإجراء.';

  @override
  String get errorNotFound => 'العنصر المطلوب غير موجود.';

  @override
  String get errorConflict => 'حدث تعارض مع الحالة الحالية.';

  @override
  String get errorRateLimited => 'طلبات كثيرة جداً. يرجى الانتظار قليلاً.';

  @override
  String get errorEntitlementRequired =>
      'هذه الميزة تتطلب اشتراكاً ساري المفعول.';

  @override
  String get errorValidation =>
      'يرجى التحقق من المعلومات المدخلة وتصحيح الأخطاء.';

  @override
  String get errorSchemaOutdated =>
      'تم تحديث نموذج التصريح. يرجى إعادة التحميل.';

  @override
  String get errorEvidenceHashMismatch => 'فشل التحقق من سلامة صورة الإثبات.';

  @override
  String get errorEvidenceTooLarge =>
      'حجم الصورة يتجاوز الحد المسموح به (2 ميجابايت).';

  @override
  String get errorLocationUnavailable => 'تعذر تحديد الموقع الجغرافي GPS.';

  @override
  String get errorClaimClosed => 'هذا التصريح مغلق ولا يمكن تعديله.';

  @override
  String get errorIllegalTransition => 'هذا التغيير في الحالة غير مسموح به.';

  @override
  String get errorTenantMismatch => 'محظور الوصول إلى بيانات شركة تأمين أخرى.';

  @override
  String get errorOfferTaken =>
      'تم قبول طلب القطر هذا بالفعل من قِبل مشغل آخر.';

  @override
  String get errorOfferExpired => 'انتهت صلاحية عرض القطر.';

  @override
  String get errorMaintenance => 'تطبيق AcciTrack يخضع لصيانة دورية حالياً.';

  @override
  String get errorUpdateRequired => 'يتطلب التطبيق تحديثاً للمتابعة.';

  @override
  String get errorAppCheckFailed => 'فشل التحقق من أمان الجهاز.';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';

  @override
  String get ac01SplashTitle => 'AcciTrack';

  @override
  String get ac01SplashSubtitle => 'مساعدك الرقمي في الحوادث المرورية والتأمين';

  @override
  String get ac01SplashLoading => 'جاري تهيئة التطبيق...';

  @override
  String get ac01SplashError =>
      'تعذر بدء تشغيل التطبيق. يرجى التحقق من الاتصال.';

  @override
  String get ac01SplashRetry => 'إعادة المحاولة';

  @override
  String get ac02LanguageTitle => 'اختر لغتك المفضلة';

  @override
  String get ac02LanguageSubtitle =>
      'Choisissez votre langue • Select your language';

  @override
  String get ac02LanguageArabic => 'العربية';

  @override
  String get ac02LanguageFrench => 'Français (الفرنسية)';

  @override
  String get ac02LanguageEnglish => 'English (الإنجليزية)';

  @override
  String get ac02Feature1Title => 'تصريح فوري ومباشر';

  @override
  String get ac02Feature1Subtitle =>
      'املأ المعاينة الودية خطوة بخطوة مع إرشادات مبسطة.';

  @override
  String get ac02Feature2Title => 'إثباتات وصور موثقة';

  @override
  String get ac02Feature2Subtitle =>
      'التقط صور الحادث مع الختم الزمني وموقع GPS بدقة.';

  @override
  String get ac02Feature3Title => 'متابعة لحظية للملف';

  @override
  String get ac02Feature3Subtitle =>
      'تابع كل مرحلة من مراحل ملف التأمين حتى الموافقة والتعويض.';

  @override
  String get ac02Continue => 'متابعة';

  @override
  String get ac03LoginTitle => 'مرحباً بك في AcciTrack';

  @override
  String get ac03LoginSubtitle =>
      'اختر الطريقة المناسبة لتسجيل الدخول إلى حسابك';

  @override
  String get ac03PhoneLoginTitle => 'دخول السائق برقم الهاتف';

  @override
  String get ac03PhoneLoginSubtitle =>
      'تسجيل دخول سريع برقم هاتفك الجزائري (+213)';

  @override
  String get ac03CompanyLoginTitle => 'دخول بمعرف الشركة';

  @override
  String get ac03CompanyLoginSubtitle =>
      'لمحققي التأمين، أساطيل المركبات والشركاء';

  @override
  String get ac03EmergencyNotice =>
      'في حالة طوارئ؟ احصل على مساعدة فورية على الطريق دون تسجيل الدخول.';

  @override
  String get ac03EmergencyAction => 'المساعدة في حالات الطوارئ';

  @override
  String get ac03ProtoBypass => 'تجربة تجريبية: الدخول كالسائق كريم';

  @override
  String get ac11UpdateTitle => 'تحديث التطبيق مطلوب';

  @override
  String get ac11UpdateSubtitle =>
      'يتوفر إصدار جديد من AcciTrack مطلوب لمتابعة الاستخدام.';

  @override
  String get ac11MaintenanceTitle => 'أعمال صيانة دورية';

  @override
  String get ac11MaintenanceSubtitle =>
      'يخضع AcciTrack حالياً لصيانة مبرمجة. يرجى المحاولة لاحقاً.';

  @override
  String get ac11ActionUpdate => 'تحديث التطبيق الآن';

  @override
  String get ac11ActionContact => 'الاتصال بالدعم الفني';

  @override
  String get ac11VersionLabel => 'الإصدار الحالي: 1.0.0';

  @override
  String get dr01Greeting => 'صباح الخير';

  @override
  String get dr01UserName => 'أمين';

  @override
  String get dr01HeroTitle => 'تعرضتُ لحادث';

  @override
  String get dr01HeroSubtitle =>
      'احصل على المساعدة، التقط صوراً، وابدأ تصريحك.';

  @override
  String get dr01QuickSceneTitle => 'صور الحادث';

  @override
  String get dr01QuickSceneSubtitle => 'دون كتابة';

  @override
  String get dr01QuickTowTitle => 'شاحنة سحب';

  @override
  String get dr01QuickTowSubtitle => 'البحث عن خدمة سحب';

  @override
  String get dr01ContinueClaimHeader => 'متابعة تصريحك';

  @override
  String dr01DaysLeftToDeclare(int days) {
    return 'متبقٍ $days أيام للتصريح';
  }

  @override
  String dr01StepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get dr01DraftTitle => 'اصطدام بمركبة';

  @override
  String dr01SavedAt(String time) {
    return 'حُفظ في هذا الجهاز الساعة $time';
  }

  @override
  String get dr01ContinueClaimButton => 'متابعة التصريح';

  @override
  String get dr01EmergencyPrompt =>
      'هل تحتاج مساعدة فورية على الطريق أو في الحادث؟';

  @override
  String get dr01EmergencyButton => 'طوارئ ونجدة';

  @override
  String get dr01PrimaryVehicleTitle => 'مركبتي الرئيسية';

  @override
  String get dr01PolicyVerified => 'التأمين موثق';

  @override
  String get dr01SubscriptionInfo => 'AcciTrack Plus · حتى 30 جوان 2027';

  @override
  String get dr01SubscriptionActive => 'نشط';

  @override
  String get dr01NoVehicleTitle => 'لا توجد مركبة مسجلة';

  @override
  String get dr01NoVehicleSubtitle =>
      'أضف مركبتك لتسريع وتسهيل تقديم التصريحات بنقرة واحدة.';

  @override
  String get dr01AddVehicleButton => 'إضافة مركبة';

  @override
  String get dr01ActiveClaimTitle => 'التصريح النشط';

  @override
  String get dr01NoActiveClaimTitle => 'لا توجد تصريحات نشطة حالياً';

  @override
  String get dr01NoActiveClaimSubtitle =>
      'ليس لديك أي ملفات قيد المراجعة أو بانتظار معلومات.';

  @override
  String get dr01NewClaimButton => 'تصريح عن حادث جديد';

  @override
  String get dr01SceneCaptureButton => 'التقاط صور الحادث';

  @override
  String get dr01ViewAllClaims => 'عرض جميع التصريحات';

  @override
  String get dr02Title => 'المساعدة في حالات الطوارئ';

  @override
  String get dr02DangerAlert =>
      'إذا كنت في خطر، انتقل إلى مكان آمن واتصل بالإسعاف والطوارئ أولاً.';

  @override
  String get dr02Police => 'الشرطة';

  @override
  String get dr02Gendarmerie => 'الدرك الوطني';

  @override
  String get dr02CivilProtection => 'الحماية المدنية';

  @override
  String get dr02Ambulance => 'الإسعاف';

  @override
  String get dr02WhatToDoTitle => 'ما يجب فعله الآن';

  @override
  String get dr02ChecklistStep1 => 'شغّل أضواء الخطر وضع مثلث التحذير.';

  @override
  String get dr02ChecklistStep2 =>
      'اطمئن على سلامة الجميع. لا تحرك شخصاً مصاباً.';

  @override
  String get dr02ChecklistStep3 => 'التقط صوراً لمكان الحادث عبر التطبيق.';

  @override
  String get dr02ChecklistStep4 =>
      'تبادل المعلومات واملأ المعاينة الودية معاً.';

  @override
  String get dr02ChecklistStep5 => 'لا تعترف بالمسؤولية. صف الوقائع فقط.';

  @override
  String get dr02CallPolice => 'الشرطة - نجدة (17)';

  @override
  String get dr02CallGendarmerie => 'الدرك الوطني (1055)';

  @override
  String get dr02CallProtection => 'الحماية المدنية (14)';

  @override
  String get dr02CallAmbulance => 'الإسعاف SAMU (115)';

  @override
  String get dr02ChecklistTitle => 'ما يجب فعله فور وقوع الحادث';

  @override
  String get dr02Step1 => '1. شغّل أضواء الخطر وتأكد من سلامة جميع الركاب.';

  @override
  String get dr02Step2 =>
      '2. ارتدِ السترة العاكسة وضع مثلث التحذير على مسافة مناسبة.';

  @override
  String get dr02Step3 =>
      '3. في حالة وجود إصابات، اتصل فوراً بالرقم 14 أو 115.';

  @override
  String get dr02Step4 =>
      '4. التقط صوراً واضحة للسيارات ولوحات الترقيم والمكان كاملاً.';

  @override
  String get dr02Step5 => '5. املأ المعاينة الودية المشتركة مع الطرف الآخر.';

  @override
  String get dr02ActionScene => 'التقاط صور لموقع الحادث';

  @override
  String get dr02ActionTow => 'طلب شاحنة سحب (ديباناج)';

  @override
  String get dr02OfflineCallDirect =>
      'أرقام الطوارئ تعمل بدون اتصال بالإنترنت ومجاناً.';

  @override
  String get pp08Title => 'تنبيه العمل دون اتصال';

  @override
  String get pp08NoConnectionTitle => 'لا يوجد اتصال';

  @override
  String get pp08NoConnectionMessage =>
      'يمكنك مواصلة التقاط الصور وملء تصريحك، وسيتم إرسال كل شيء فور عودة الاتصال. يتطلب طلب السحب اتصالاً، لذا اتصل للمساعدة الآن:';

  @override
  String get pp08CivilProt => 'الحماية المدنية';

  @override
  String get pp08OkButton => 'موافق';

  @override
  String get pp08Subtitle =>
      'أنت تعمل حالياً بدون اتصال بالإنترنت. ستتم مزامنة جميع عملياتك تلقائياً عند عودة الشبكة.';

  @override
  String get pp08DirectNumbersTitle => 'أرقام الطوارئ المباشرة';

  @override
  String get pp08Close => 'إغلاق';

  @override
  String get dr11Title => 'مساحة الصور الخاصة بي';

  @override
  String dr11PhotoCountSubtitle(int count) {
    return '$count صور · محفوظة في هذا الجهاز';
  }

  @override
  String get dr11StorageNotice =>
      'يتم حفظ الصور الملتقطة داخل تطبيق AcciTrack فقط. لا يمكن استيرادها أو تعديلها.';

  @override
  String get dr11FilterAll => 'الكل';

  @override
  String get dr11FilterScene => 'الموقع';

  @override
  String get dr11FilterPlate => 'اللوحة';

  @override
  String get dr11FilterDamage => 'الأضرار';

  @override
  String get dr11FilterConstat => 'المعاينة';

  @override
  String get dr11FilterOther => 'أخرى';

  @override
  String get dr11FilterOtherParty => 'الطرف الآخر';

  @override
  String get dr11FilterDocument => 'وثيقة';

  @override
  String get dr11RetentionWarning =>
      'يتم الاحتفاظ بالصور لمدة 30 يوماً ما لم يتم ربطها بملف حادث تم إرساله.';

  @override
  String get dr11BadgeUsed => 'مستخدمة';

  @override
  String dr11DaysLeft(int days) {
    return 'متبقي $days يوم';
  }

  @override
  String dr11ExpiringWarning(int count, int days) {
    return 'سيتم حذف $count صور خلال $days أيام إذا لم تُستخدم.';
  }

  @override
  String get dr11EmptyTitle => 'لا توجد صور محفوظة';

  @override
  String get dr11EmptySubtitle =>
      'الصور التي تلتقطها داخل التطبيق ستظهر هنا لمدة 30 يوماً.';

  @override
  String get dr11AddPhotoButton => 'التقاط صورة جديدة';

  @override
  String get dr11TakeAPhotoButton => 'التقاط صورة';

  @override
  String get dr12Title => 'تفاصيل الصورة';

  @override
  String get dr12ScenePhoto => 'صورة موقع الحادث';

  @override
  String get dr12FieldType => 'النوع';

  @override
  String get dr12FieldVehicle => 'المركبة';

  @override
  String get dr12FieldPlate => 'اللوحة';

  @override
  String get dr12FieldPlace => 'الموقع';

  @override
  String get dr12FieldStatus => 'الحالة';

  @override
  String get dr12StatusNotUsed => 'غير مستخدمة في أي تصريح';

  @override
  String get dr12StatusUsed => 'مستخدمة في تصريح';

  @override
  String get dr12IntegrityNote =>
      'صورة أصلية. تم تسجيل الوقت والمكان بدقة عبر التطبيق ولا يمكن تعديلهما.';

  @override
  String get dr12MetadataTitle => 'بيانات التوثيق والختم الرقمي';

  @override
  String dr12CapturedAt(String date) {
    return 'تاريخ الالتقاط: $date';
  }

  @override
  String dr12Location(String lat, String lng) {
    return 'إحداثيات GPS: $lat, $lng';
  }

  @override
  String dr12Vehicle(String vehicle) {
    return 'المركبة: $vehicle';
  }

  @override
  String dr12Hash(String hash) {
    return 'بصمة التشفير الأصلية SHA-256: $hash';
  }

  @override
  String get dr12ActionAttach => 'إرفاق بتصريح';

  @override
  String get dr12ActionDelete => 'حذف الصورة';

  @override
  String get pp03Title => 'اختيار من الصور المحفوظة';

  @override
  String get pp03ChooseTitle => 'اختيار من مساحة الصور';

  @override
  String pp03ForSlot(String slot) {
    return 'المطلوب: $slot';
  }

  @override
  String pp03SelectedNote(int count) {
    return 'تم تحديد $count · يتم عرض الصور الملتقطة في AcciTrack فقط';
  }

  @override
  String pp03AttachCount(int count) {
    return 'إرفاق $count صور';
  }

  @override
  String get pp03TakeNewPhoto => 'التقاط صورة جديدة';

  @override
  String get pp03Subtitle => 'اختر صورة محفوظة مسبقاً لإرفاقها في هذه الخانة';

  @override
  String get pp03SelectAction => 'اختيار هذه الصورة';

  @override
  String get pp03NoMatchingPhotos =>
      'لا توجد صور مطابقة في مساحة التخزين الخاصة بك.';

  @override
  String get pp11Title => 'تأكيد حذف الصورة';

  @override
  String get pp11DeleteTitle => 'حذف هذه الصورة؟';

  @override
  String get pp11DeleteSubtitle =>
      'سيتم حذفها نهائياً من مساحة الصور. هذه الصورة غير مستخدمة في أي تصريح.';

  @override
  String get pp11DeletePhoto => 'حذف الصورة';

  @override
  String get pp11KeepIt => 'الاحتفاظ بها';

  @override
  String get pp11Message =>
      'هل أنت متأكد من رغبتك في حذف هذه الصورة نهائياً؟ إذا كانت الصورة مرتبطة بتصريح نشط فلا يمكن حذفها.';

  @override
  String get pp11ConfirmButton => 'نعم، حذف';

  @override
  String get pp11CancelButton => 'إبقاء الصورة';

  @override
  String get dr13ModePlate => 'اللوحة';

  @override
  String get dr13ModeScene => 'الموقع';

  @override
  String get dr13ModeDocument => 'وثيقة';

  @override
  String get dr13ModeOther => 'أخرى';

  @override
  String get dr13PlateGuideText => 'ضع كامل لوحة الترقيم داخل الإطار';

  @override
  String get dr13DocGuideText => 'حاذِ أطراف الوثيقة داخل خطوط الإرشاد';

  @override
  String dr13GpsAccuracy(String meters) {
    return 'دقة GPS: ±$metersم';
  }

  @override
  String get dr13ShutterTooltip => 'التقاط الصورة';

  @override
  String get dr13PermissionButton => 'منح إذن استخدام الكاميرا';

  @override
  String get pp04Title => 'التحقق من جودة الصورة';

  @override
  String get pp04RetakeButton => 'إعادة الالتقاط';

  @override
  String get pp04UsePhotoButton => 'اعتماد الصورة';

  @override
  String get pp04QualityCheckPass => 'نجح فحص الجودة: الإضاءة والوضوح ممتازان.';

  @override
  String get pp04QualityCheckFail =>
      'تنبيه الجودة: الصورة قد تكون غير واضحة أو مظلمة.';

  @override
  String get pp06Title => 'إذن الكاميرا وتحديد الموقع';

  @override
  String get pp06Message =>
      'يلتقط AcciTrack الصور حصرياً بكاميرا التطبيق مع ختم زمني وجغرافي غير قابل للتعديل لضمان قبولها لدى شركات التأمين.';

  @override
  String get pp06GrantButton => 'تفعيل الكاميرا و GPS';

  @override
  String get pp06NotNowButton => 'ليس الآن';

  @override
  String get dr13TitlePlate => 'لقطة مقربة للوحة';

  @override
  String get dr13TitleScene => 'معاينة موقع الحادث';

  @override
  String get dr13TitleDocument => 'صورة وثيقة';

  @override
  String get dr13TitleOther => 'صورة أخرى';

  @override
  String get dr13PhotoRequired => 'مطلوب صورة واحدة';

  @override
  String dr13PhotosCaptured(int count) {
    return 'تم التقاط $count صور';
  }

  @override
  String get dr13ExpectedPlate => 'المتوقعة';

  @override
  String dr13UseCount(int count) {
    return 'استخدام $count';
  }

  @override
  String get dr13FooterNotice =>
      'لا يمكن التقاط الصور إلا هنا. تتم إضافة الوقت والمكان تلقائياً ولا يمكن تعديلهما.';

  @override
  String get pp04PlateReadable => 'هل لوحة الترقيم واضحة ومقروءة؟';

  @override
  String get pp04PhotoClear => 'هل الصورة واضحة؟';

  @override
  String pp04Subtitle(String type, int current, int total) {
    return '$type · صورة $current من $total';
  }

  @override
  String get pp04Retake => 'إعادة الالتقاط';

  @override
  String get pp04UsePhoto => 'اعتماد الصورة';

  @override
  String get pp06AllowCameraAccess => 'السماح بالوصول إلى الكاميرا';

  @override
  String get pp06CameraExplanation =>
      'يحتاج AcciTrack إلى الكاميرا لالتقاط صور الأدلة. لن يتم التقاط أي شيء إلا عند الضغط على زر التصوير.';

  @override
  String get pp06AllowButton => 'السماح بالكاميرا';

  @override
  String get dr03Title => 'مركباتي';

  @override
  String get dr03Subtitle => 'تُستخدم للتحقق من صورك';

  @override
  String get dr03AddVehicle => 'إضافة مركبة';

  @override
  String get dr03Primary => 'الرئيسية';

  @override
  String get dr03Insurer => 'المؤمّن';

  @override
  String get dr03Policy => 'وثيقة التأمين';

  @override
  String get dr03PolicyVerified => 'وثيقة مؤكدة';

  @override
  String get dr03ToBeVerified => 'قيد التحقق';

  @override
  String dr03ExpiresInDays(int days) {
    return 'تنتهي خلال $days يوم';
  }

  @override
  String dr03ExpiresInMonths(int months) {
    return 'تنتهي خلال $months شهر';
  }

  @override
  String get dr03Expired => 'منتهية الصلاحية';

  @override
  String get dr03FooterNotice =>
      'تُستخدم هذه التفاصيل فقط لمقارنة صور الحادث برقم لوحتك. تقوم شركة التأمين بالتحقق من الوثيقة.';

  @override
  String get dr03EmptyTitle => 'لا توجد مركبات بعد';

  @override
  String get dr03EmptySubtitle =>
      'أضف مركبتك لبدء تقديم البلاغات ومتابعة تأمينك.';

  @override
  String get dr03SetPrimary => 'تعيين كمركبة رئيسية';

  @override
  String get dr03Edit => 'تعديل المركبة';

  @override
  String get dr03Delete => 'حذف المركبة';

  @override
  String get dr04TitleAdd => 'إضافة مركبة';

  @override
  String get dr04TitleEdit => 'تعديل المركبة';

  @override
  String get dr04PlateNumber => 'رقم اللوحة';

  @override
  String get dr04PlateHint => '12345 116 16';

  @override
  String get dr04Make => 'النوع';

  @override
  String get dr04MakeHint => 'رينو';

  @override
  String get dr04Model => 'الطراز';

  @override
  String get dr04ModelHint => 'كليو';

  @override
  String get dr04Year => 'سنة الصنع';

  @override
  String get dr04YearHint => '2021';

  @override
  String get dr04TechInspection => 'المراقبة التقنية (اختياري)';

  @override
  String get dr04TechInspectionHint => 'يوم/شهر/سنة';

  @override
  String get dr04InsuranceCompany => 'شركة التأمين';

  @override
  String get dr04PolicyNumber => 'رقم وثيقة التأمين';

  @override
  String get dr04PolicyNumberHint => 'POL-2041';

  @override
  String get dr04PolicyExpires => 'تاريخ انتهاء الوثيقة';

  @override
  String get dr04PolicyExpiresHint => 'يوم/شهر/سنة';

  @override
  String get dr04PrimaryVehicle => 'المركبة الرئيسية';

  @override
  String get dr04PrimarySubtitle => 'تُستخدم أولاً عند إنشاء بلاغ حادث.';

  @override
  String get dr04FooterNotice =>
      'ستتحقق شركة التأمين من هذه الوثيقة. تغيير المؤمّن أو الوثيقة يعيد ضبط التحقق.';

  @override
  String get dr04SaveButton => 'حفظ المركبة';

  @override
  String get dr04ErrorPlate => 'يرجى إدخال رقم لوحة صحيح (مثال: 12345 116 16)';

  @override
  String get dr04ErrorMake => 'نوع المركبة مطلوب';

  @override
  String get dr04ErrorModel => 'طراز المركبة مطلوب';

  @override
  String get dr04ErrorYear => 'يرجى إدخال سنة صنع صالحة';

  @override
  String get dr04ErrorInsurer => 'شركة التأمين مطلوبة';

  @override
  String get dr04ErrorPolicy => 'رقم الوثيقة مطلوب';

  @override
  String get dr04ErrorExpiry => 'تاريخ الانتهاء مطلوب';

  @override
  String get pp10Title => 'حذف هذه المركبة؟';

  @override
  String pp10Message(String vehicle) {
    return 'سيتم حذف $vehicle من حسابك. لا يمكن حذف مركبة مرتبطة ببلاغ مفتوح.';
  }

  @override
  String get pp10Confirm => 'حذف المركبة';

  @override
  String get pp10Cancel => 'إلغاء';

  @override
  String get claimFormNewClaim => 'بلاغ حادث جديد';

  @override
  String claimFormStepOf(int step) {
    return 'الخطوة $step من 11 · محفوظ على هذا الجهاز';
  }

  @override
  String get claimFormSaved => 'محفوظ على هذا الجهاز';

  @override
  String get claimFormNext => 'التالي';

  @override
  String get claimFormBack => 'السابق';

  @override
  String get claimFormSend => 'إرسال البلاغ';

  @override
  String claimFormRequiredMissing(int count) {
    return 'يوجد $count متطلبات ناقصة.';
  }

  @override
  String get pp02Title => 'مغادرة استمارة التصريح؟';

  @override
  String get pp02Message =>
      'إجاباتك محفوظة على هذا الجهاز. يمكنك المتابعة لاحقاً ضمن المهلة المحددة للتصريح.';

  @override
  String get pp02SaveExit => 'حفظ وخروج';

  @override
  String get pp02KeepFilling => 'مواصلة الملء';

  @override
  String get pp02Discard => 'حذف هذه المسودة';

  @override
  String get dr14Title => 'موقع الحادث';

  @override
  String get dr14DragPin => 'حرّك الخريطة لوضع الدبوس';

  @override
  String get dr14Address => 'العنوان';

  @override
  String get dr14Suggested => 'مقترح من الخريطة. يمكنك تعديله.';

  @override
  String get dr14UseLocation => 'استخدام هذا الموقع';

  @override
  String dr14GpsAccuracyPill(int accuracy) {
    return 'GPS ±$accuracy م';
  }

  @override
  String get reviewDeadlineStrip =>
      'التصريح خلال 7 أيام من الحادث · متبقي 5 أيام';

  @override
  String get reviewDeclaration =>
      'أصرح بشرفي بأن المعلومات المقدمة صحيحة وكاملة.';

  @override
  String get reviewSignHere => 'وقّع هنا';

  @override
  String get reviewClear => 'مسح';

  @override
  String get dr05Title => 'ملفاتي';

  @override
  String get dr05TabInProgress => 'قيد المعالجة';

  @override
  String get dr05TabClosed => 'مغلقة';

  @override
  String get dr05EmptyTitle => 'لا توجد حوادث في هذه القائمة';

  @override
  String get dr05EmptySubtitle => 'عند التصريح بحادث، سيظهر ملفك هنا.';

  @override
  String get dr05NewClaimButton => 'تصريح جديد';

  @override
  String dr05DeadlineDays(int days) {
    return 'باقي $days أيام للتصريح';
  }

  @override
  String dr06Title(String claimNumber) {
    return 'الملف $claimNumber';
  }

  @override
  String get dr06TimelineSubmitted => 'مُودع';

  @override
  String get dr06TimelineReview => 'قيد الدراسة';

  @override
  String get dr06TimelineAction => 'معاينة / معلومات';

  @override
  String get dr06TimelineDecision => 'القرار';

  @override
  String get dr06InfoRequestedBanner =>
      'مطلوب اتخاذ إجراء: طُلب منك تقديم معلومات إضافية';

  @override
  String get dr06InfoReplyButton => 'الرد الآن';

  @override
  String get dr06OfficeVisitBanner => 'تم تحديد موعد زيارة الوكالة';

  @override
  String get dr06OfficeVisitButton => 'عرض الموعد';

  @override
  String get dr06SectionVehicle => 'المركبة والتأمين';

  @override
  String get dr06SectionEvidence => 'الوثائق والصور';

  @override
  String get dr06AddDocumentsButton => 'إضافة وثائق أخرى';

  @override
  String get dr06SectionChat => 'مراسلة الخبير';

  @override
  String get dr06OpenChatButton => 'فتح المحادثة';

  @override
  String get dr06WithdrawOption => 'سحب الملف';

  @override
  String get dr07Title => 'إضافة وثائق';

  @override
  String get dr07Subtitle => 'أضف صوراً أو فواتير تكميلية لملف الحادث.';

  @override
  String get dr07NotesLabel => 'ملاحظات حول الوثائق';

  @override
  String get dr07SubmitButton => 'إرسال الوثائق';

  @override
  String get dr08Title => 'طلب معلومات';

  @override
  String get dr08AdjusterMessageTitle => 'رسالة المكلف بالملف';

  @override
  String get dr08YourReplyLabel => 'ردك';

  @override
  String get dr08SendReplyButton => 'إرسال الرد';

  @override
  String get dr09Title => 'زيارة الوكالة';

  @override
  String get dr09AppointmentWindow => 'موعد الزيارة';

  @override
  String get dr09BranchDetails => 'تفاصيل الوكالة';

  @override
  String get dr09DocumentsRequired => 'الوثائق المطلوبة';

  @override
  String get dr09AcknowledgeButton => 'تأكيد الموعد';

  @override
  String get dr09AcknowledgedBadge => 'تم تأكيد الموعد';

  @override
  String get dr10Title => 'محادثة الملف';

  @override
  String get dr10Placeholder => 'اكتب رسالة...';

  @override
  String get dr10Send => 'إرسال';

  @override
  String get pp05SentTitle => 'تم إرسال الملف بنجاح!';

  @override
  String get pp05QueuedTitle => 'الملف في قائمة الانتظار بدون إنترنت';

  @override
  String pp05SentBody(String claimNumber) {
    return 'تم إرسال تصريحك لشركة التأمين. رقم الملف: $claimNumber';
  }

  @override
  String get pp05QueuedBody =>
      'أنت حالياً غير متصل بالإنترنت. تم حفظ ملفك بأمان وسيرسل تلقائياً عند عودة الاتصال.';

  @override
  String get pp05ViewClaims => 'عرض ملفاتي';

  @override
  String get pp12Title => 'تأكيد الموعد';

  @override
  String get pp12Body =>
      'يرجى تأكيد حضورك في الموعد المحدد للوكالة مع إحضار الوثائق المطلوبة.';

  @override
  String get pp12Confirm => 'أؤكد الحضور';

  @override
  String get pp12Cancel => 'إلغاء';

  @override
  String get pp14Title => 'سحب الملف';

  @override
  String get pp14Warning =>
      'لا يمكن إعادة فتح ملف مسحوب. يمكنك تقديم ملف جديد ما دام أجل التصريح مفتوحاً.';

  @override
  String get pp14ReasonLabel => 'سبب السحب (اختياري)';

  @override
  String get pp14Confirm => 'سحب الملف';

  @override
  String get pp14Cancel => 'الاحتفاظ بالملف';

  @override
  String get dr15Title => 'الإشعارات';

  @override
  String get dr15EmptyTitle => 'لا توجد إشعارات حتى الآن';

  @override
  String get dr15EmptySubtitle =>
      'ستظهر هنا التحديثات الهامة حول ملفاتك وتنبيهات المعاينة.';

  @override
  String get dr15MarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get dr15LoadError => 'تعذر تحميل الإشعارات';

  @override
  String get dr15Today => 'اليوم';

  @override
  String get dr15Earlier => 'سابقاً';

  @override
  String get dr15Yesterday => 'أمس';

  @override
  String get dr15MarkReadFailed => 'تعذر تحديث حالة الإشعار';

  @override
  String get notifInfoRequestedTitle => 'إجراء مطلوب';

  @override
  String notifInfoRequestedBody(String claimNumber) {
    return 'طلب الخبير توضيحات للملف $claimNumber';
  }

  @override
  String get notifClaimApprovedTitle => 'تمت الموافقة على الملف';

  @override
  String notifClaimApprovedBody(String claimNumber) {
    return 'تمت الموافقة على الملف $claimNumber.';
  }

  @override
  String get dr16Title => 'الإعدادات';

  @override
  String get dr16SectionAccount => 'الحساب';

  @override
  String get dr16EditProfile => 'تعديل الملف الشخصي';

  @override
  String get dr16MyVehicles => 'مركباتي';

  @override
  String get dr16MySubscription => 'الاشتراك';

  @override
  String get dr16SectionPreferences => 'التفضيلات';

  @override
  String get dr16Language => 'اللغة';

  @override
  String get dr16AppLock => 'قفل التطبيق برمز PIN';

  @override
  String get dr16SectionLegal => 'قانوني وعن التطبيق';

  @override
  String get dr16PrivacyData => 'الخصوصية والبيانات';

  @override
  String get dr16HelpAbout => 'المساعدة ومعلومات عنا';

  @override
  String get dr16Logout => 'تسجيل الخروج';

  @override
  String get dr17Title => 'تعديل الملف الشخصي';

  @override
  String get dr17FullName => 'الاسم الكامل';

  @override
  String get dr17Phone => 'رقم الهاتف';

  @override
  String get dr17Wilaya => 'الولاية / المدينة';

  @override
  String get dr17LicenceNumber => 'رقم رخصة السياقة';

  @override
  String get dr17SaveButton => 'حفظ التغييرات';

  @override
  String get dr17SuccessNotice => 'تم تحديث الملف الشخصي بنجاح.';

  @override
  String get dr18Title => 'الخصوصية والبيانات';

  @override
  String get dr18ExportTitle => 'تصدير بياناتي';

  @override
  String get dr18ExportSubtitle =>
      'تنزيل نسخة من بياناتك الشخصية وسجلات ملفاتك.';

  @override
  String get dr18ExportButton => 'طلب تصدير البيانات';

  @override
  String get dr18ExportRequested =>
      'تم تسجيل طلب التصدير. سيتم إشعارك عند الجاهزية.';

  @override
  String get dr18ClearCacheTitle => 'الذاكرة المؤقتة';

  @override
  String get dr18ClearCacheSubtitle => 'مسح الصور المؤقتة ومسودات النماذج.';

  @override
  String get dr18ClearCacheButton => 'مسح الذاكرة المؤقتة';

  @override
  String get dr18CacheCleared => 'تم مسح الذاكرة المؤقتة.';

  @override
  String get dr18DeleteAccount => 'حذف الحساب';

  @override
  String get dr19Title => 'المساعدة ومعلومات عنا';

  @override
  String get dr19FaqTitle => 'الأسئلة الشائعة';

  @override
  String get dr19Faq1Q => 'كيف أصرح بحادث؟';

  @override
  String get dr19Faq1A =>
      'اضغط على \'ملف جديد\'. أكمل الخطوات الـ11 والتقط الصور المطلوبة مباشرة بكاميرا التطبيق.';

  @override
  String get dr19Faq2Q => 'هل يمكنني استخدام صور من المعرض؟';

  @override
  String get dr19Faq2A =>
      'لا. لضمان الموثوقية ومنع الاحتيال، يقبل AcciTrack فقط الصور الملتقطة مباشرة عبر كاميرا التطبيق.';

  @override
  String get dr19Faq3Q => 'ماذا يحدث عند انقطاع الاتصال؟';

  @override
  String get dr19Faq3A =>
      'يتم حفظ التصريح والصور بأمان على جهازك، ويتم إرسالها تلقائيًا فور استعادة الاتصال.';

  @override
  String get dr19ContactSupport => 'الاتصال بالدعم';

  @override
  String get dr19SupportEmail => 'support@accitrack.dz';

  @override
  String get dr19AppVersion => 'الإصدار 0.1.0 (نموذج أولي)';

  @override
  String get ac12Title => 'اشتراكي';

  @override
  String get ac12PlanName => 'AcciTrack سائق برو';

  @override
  String get ac12StatusNone => 'لا يوجد اشتراك نشط';

  @override
  String get ac12StatusActive => 'نشط';

  @override
  String get ac12StatusExpired => 'منتهي';

  @override
  String get ac12StatusGrace => 'فترة سماح';

  @override
  String get ac12StatusSuspended => 'معلق';

  @override
  String get ac12NoRenewal => 'لا يوجد تاريخ تجديد';

  @override
  String get ac12SoftWarning => 'الاشتراك غير نشط. وضع السماح قيد التشغيل.';

  @override
  String ac12RenewalDate(String date) {
    return 'تاريخ التجديد: $date';
  }

  @override
  String get ac12ManagedNotice =>
      'يتم إدارة اشتراكك مباشرة من قبل شركتك أو شركة التأمين. لا تتم أي مدفوعات داخل التطبيق.';

  @override
  String get ac12FeaturesTitle => 'المزايا المشمولة';

  @override
  String get ac12Feature1 => 'تصريحات غير محدودة بالحوادث';

  @override
  String get ac12Feature2 => 'توثيق رقمي مشفر للصور وحماية من التلاعب';

  @override
  String get ac12Feature3 => 'مراسلة مباشرة مع خبير التعويضات';

  @override
  String get ac12Feature4 => 'تنسيق المساعدة والقطر على الطريق';

  @override
  String get pp07Title => 'الاشتراك مطلوب';

  @override
  String get pp07Body =>
      'يلزم وجود اشتراك نشط أو اعتماد من جهة العمل للتصريح بحادث. يُرجى الاتصال بمسؤول الأسطول أو شركة التأمين.';

  @override
  String get pp07ContactManager => 'عرض الاشتراك';

  @override
  String get pp07Close => 'إغلاق';

  @override
  String get pp09Title => 'تسجيل الخروج؟';

  @override
  String get pp09Body =>
      'هل أنت متأكد من رغبتك في تسجيل الخروج من AcciTrack؟ ستبقى المسودات المحفوظة بأمان على هذا الجهاز.';

  @override
  String get pp09Confirm => 'تسجيل الخروج';

  @override
  String get pp09Cancel => 'إلغاء';

  @override
  String get pp13Title => 'انتهت الجلسة';

  @override
  String get pp13Body =>
      'انتهت جلستك لدواعي الأمان. يُرجى تسجيل الدخول مجددًا للمتابعة.';

  @override
  String get pp13Login => 'تسجيل الدخول مجددًا';

  @override
  String get pp15Title => 'حذف الحساب؟';

  @override
  String get pp15Body =>
      'هذا الإجراء نهائي. سيتم حذف جميع بياناتك المحلية ومركباتك وملفك الشخصي. لا يمكن حذف الملفات المفتوحة.';

  @override
  String get pp15Confirm => 'حذف حسابي';

  @override
  String get pp15Cancel => 'إلغاء';

  @override
  String get ac04Title => 'تسجيل الدخول بالهاتف';

  @override
  String get ac04Subtitle => 'أدخل رقم هاتفك المحمول الجزائري لتلقي رمز التحقق';

  @override
  String get ac04PhoneLabel => 'رقم الهاتف';

  @override
  String get ac04PhoneHint => '0550 12 34 56';

  @override
  String get ac04SendCode => 'إرسال الرمز';

  @override
  String get ac04UseCompanyId => 'تسجيل الدخول بمعرف الشركة';

  @override
  String get ac04InvalidPhone =>
      'يرجى إدخال رقم هاتف جزائري صحيح (05 أو 06 أو 07)';

  @override
  String ac04CooldownMessage(int seconds) {
    return 'يرجى الانتظار $seconds ثانية قبل طلب رمز جديد';
  }

  @override
  String get ac04RateLimited => 'طلبات تحقق كثيرة جداً. يرجى المحاولة لاحقاً.';

  @override
  String get ac05Title => 'تأكيد الرمز';

  @override
  String ac05Subtitle(String phone) {
    return 'أدخل الرمز المكون من 6 أرقام المرسل إلى $phone';
  }

  @override
  String get ac05CodeLabel => 'رمز التحقق';

  @override
  String get ac05Verify => 'تأكيد';

  @override
  String get ac05ResendCode => 'إعادة إرسال الرمز';

  @override
  String ac05ResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ثانية';
  }

  @override
  String ac05InvalidCode(int remaining) {
    return 'رمز غير صحيح. بقيت $remaining محاولات.';
  }

  @override
  String get ac05TooManyAttempts =>
      'محاولات خاطئة كثيرة جداً. العودة لإدخال رقم الهاتف...';

  @override
  String get ac05ChangePhone => 'تغيير رقم الهاتف';

  @override
  String get ac06Title => 'معرف الشركة';

  @override
  String get ac06Subtitle => 'أدخل المعرف ورمز المرور المسلمين لك من الشركة';

  @override
  String get ac06IdLabel => 'معرف الشركة';

  @override
  String get ac06IdHint => 'مثال ADJ-001 أو CUS-102';

  @override
  String get ac06CodeLabel => 'رمز المرور';

  @override
  String get ac06CodeHint => '••••••••';

  @override
  String get ac06SignIn => 'تسجيل الدخول';

  @override
  String get ac06ForgotCode => 'نسيت رمز المرور؟';

  @override
  String get ac06ForgotCodeBody =>
      'تتم إدارة رموز المرور من قبل مدير الأسطول أو شركة التأمين. يرجى التواصل مع المسؤول لإعادة تعيين الرمز.';

  @override
  String get ac06UsePhone => 'تسجيل الدخول برقم الهاتف';

  @override
  String get ac06InvalidId =>
      'لا يمكن لمعرف الشركة أن يحتوي على @ أو يكون فارغاً';

  @override
  String get ac07Title => 'الموافقة والخصوصية';

  @override
  String get ac07Subtitle => 'يرجى مراجعة وقبول شروط معالجة البيانات';

  @override
  String get ac07TermsTitle => 'سياسة الخصوصية وقانون 18-07';

  @override
  String get ac07TermsBody =>
      'يجمع تطبيق AcciTrack فقط البيانات الضرورية لمعالجة ملفات الحوادث. يتم حفظ الصور بختم الوقت والموقع لضمان النزاهة.';

  @override
  String get ac07Checkbox =>
      'أوافق على معالجة بيانات الحوادث وصور المركبات وفقاً لقانون 18-07.';

  @override
  String get ac07Accept => 'قبول ومتابعة';

  @override
  String get ac07Decline => 'رفض وخروج';

  @override
  String get ac08Title => 'إكمال الملف الشخصي';

  @override
  String get ac08Subtitle => 'أدخل بياناتك الشخصية لإكمال إعداد الحساب';

  @override
  String get ac08NameLabel => 'الاسم الكامل';

  @override
  String get ac08NameHint => 'مثال كريم بن علي';

  @override
  String get ac08LangLabel => 'اللغة المفضلة';

  @override
  String get ac08Continue => 'الدخول إلى التطبيق';

  @override
  String get ac08InvalidName => 'يرجى إدخال اسم كامل صحيح (حرفين على الأقل)';

  @override
  String get ac09Title => 'تعيين رمز PIN';

  @override
  String get ac09Subtitle => 'اختر رمزاً من 4 أرقام لتأمين مطالباتك وصورك';

  @override
  String get ac09ConfirmSubtitle => 'أكّد رمز PIN المكوّن من 4 أرقام';

  @override
  String get ac09TrivialPinError =>
      'اختر رمزاً أقل قابلية للتخمين (تجنب 1234، 0000، إلخ)';

  @override
  String get ac09MismatchError => 'الرمزان غير متطابقين. يرجى إعادة المحاولة.';

  @override
  String get ac09EnableBiometrics => 'تفعيل الفتح بالبصمة الحيوية';

  @override
  String get ac09Save => 'حفظ الرمز';

  @override
  String get ac09Skip => 'تخطي الآن';

  @override
  String get ac10Title => 'أدخل رمز PIN';

  @override
  String get ac10Subtitle => 'افتح AcciTrack للمتابعة';

  @override
  String get ac10WrongPin => 'رمز PIN غير صحيح';

  @override
  String ac10RemainingAttempts(int count) {
    return '$count محاولات متبقية';
  }

  @override
  String ac10LockedOut(int seconds) {
    return 'محاولات خاطئة كثيرة. حاول ثانية بعد $seconds ثانية';
  }

  @override
  String get ac10ForgotPin => 'نسيت رمز PIN؟';

  @override
  String get ac10ForgotPinDialogTitle =>
      'إعادة ضبط الرمز عن طريق تسجيل الخروج؟';

  @override
  String get ac10ForgotPinDialogBody =>
      'لأمانك، يتطلب إعادة ضبط الرمز تسجيل الدخول مرة أخرى. سيتم الحفاظ على مطالباتك وصورك المحفوظة على هذا الجهاز.';

  @override
  String get ac10ForgotPinSignOut => 'تسجيل الخروج وإعادة الضبط';

  @override
  String get ac10UseBiometrics => 'استخدام البصمة / الوجه';

  @override
  String get dr13OpenSettings => 'فتح الإعدادات';

  @override
  String get dr13PermissionPermanentlyDenied =>
      'تم تعطيل الوصول إلى الكاميرا في إعدادات النظام. قم بتفعيله لالتقاط الصور.';

  @override
  String get dr13GpsUnavailable => 'نظام تحديد المواقع غير متاح';

  @override
  String get dr13OfflineBanner =>
      'الوضع غير المتصل: يتم حفظ الصور محلياً في مساحتي';

  @override
  String get dr13SceneGuideText => 'التقط صورة لموقع الحادث ومحيط الطريق';

  @override
  String get dr13OtherGuideText => 'ضع منطقة الضرر بوضوح داخل خطوط الإرشاد';

  @override
  String get dr11AllVehicles => 'كل المركبات';

  @override
  String get dr11OfflineBanner =>
      'الوضع غير المتصل: عرض الصور المحفوظة على هذا الجهاز';

  @override
  String get pp11UsedWarning =>
      'هذه الصورة مرفقة بمسودة أو تصريح. سيؤدي حذفها إلى إزالة المرفق أيضاً.';

  @override
  String get dr13Done => 'تم';

  @override
  String get dr13SceneLimitReached => 'الحد الأقصى 20 صورة لكل جلسة معاينة';

  @override
  String get dr13SceneSavedTitle => 'تم حفظ صور الموقع';

  @override
  String dr13SceneSavedSubtitle(int count) {
    return 'تم حفظ $count صور في مساحتي على هذا الجهاز.';
  }

  @override
  String get dr13StartClaimNow => 'ابدأ التصريح الآن';

  @override
  String get dr13Later => 'لاحقاً';

  @override
  String get pp01Title => 'تصريح جديد';

  @override
  String pp01StepProgress(int step, int total) {
    return 'الخطوة $step من $total · محفوظ على هذا الجهاز';
  }

  @override
  String get pp01Back => 'السابق';

  @override
  String get pp01Next => 'التالي';

  @override
  String get pp01SendClaim => 'إرسال التصريح';

  @override
  String pp01DeadlineDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متبقي $days أيام للتصريح',
      one: 'متبقي يوم واحد للتصريح',
      zero: 'اليوم الأخير للتصريح',
    );
    return '$_temp0';
  }

  @override
  String pp01DeadlineExpired(int days) {
    return 'انتهت مهلة التصريح (تأخير $days يوم)';
  }

  @override
  String get pp01HitAndRunNote =>
      'تم تفعيل خيار عدم التعرف على المركبة الأخرى: تم إخفاء حقول وأوراق الطرف الآخر.';

  @override
  String get pp01Camera => 'الكاميرا';

  @override
  String get pp01MyStorage => 'مساحتي';

  @override
  String get pp01Step10Reassurance =>
      'تُعرض ملاحظاتك لخبير التأمين كما كتبتها تماماً. لا نضيف أو نغيّر أي شيء.';

  @override
  String get pp01Step10Optional => 'اختياري. يمكنك ترك هذا الحقل فارغاً.';

  @override
  String get pp01Step11Subtitle =>
      'راجع كل شيء. لا يزال بإمكانك تعديل أي خطوة.';

  @override
  String get pp01Step11SummaryTitle => 'ملخص الإجابات';

  @override
  String get pp01Step11Edit => 'تعديل';

  @override
  String get pp01Step11SignatureTitle => 'توقيع السائق';

  @override
  String get pp01Step11SignatureSubtitle =>
      'وقّع أدناه بإصبعك. سيُرفق هذا التوقيع بتصريح الحادث الخاص بك.';

  @override
  String get pp01Step11SignHint => 'وقّع هنا';

  @override
  String get pp01Step11Clear => 'مسح';

  @override
  String get pp01Step11SignatureLimit =>
      'تم بلوغ الحد الأقصى لحجم التوقيع (20 كيلوبايت).';

  @override
  String get pp01Step9Subtitle => 'التقطها هنا، أو اختر من مساحتي.';

  @override
  String pp01Step9MissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر إلزامية مفقودة.',
      one: 'عنصر إلزامي واحد مفقود.',
    );
    return '$_temp0';
  }

  @override
  String pp01SlotAddedProgress(int count, int min) {
    return 'تمت إضافة $count · المطلوب $min على الأقل';
  }

  @override
  String pp01SlotDone(int count, int max) {
    return 'مكتمل · $count / $max';
  }

  @override
  String pp01SlotOptional(int count, int max) {
    return '$count / $max · اختياري';
  }

  @override
  String pp01SlotRequiredChip(int count, int min) {
    return 'مطلوب ($count/$min)';
  }

  @override
  String get pp02Body =>
      'تم حفظ إجاباتك على هذا الجهاز. يمكنك المتابعة لاحقاً ضمن مهلة التصريح.';

  @override
  String get dr05DraftsHeader => 'المسودات المحفوظة';

  @override
  String get dr05SubmittedHeader => 'التصريحات المرسلة';

  @override
  String dr05DraftStep(int step) {
    return 'الخطوة $step من 11';
  }

  @override
  String get dr05DraftResume => 'متابعة المسودة';

  @override
  String get notifPermTitle => 'تفعيل تذكيرات المهلة';

  @override
  String get notifPermBody =>
      'يستخدم تطبيق AcciTrack إشعارات محلية لتذكيرك قبل انتهاء المهلة القانونية للتصريح بالحادث.';

  @override
  String get notifPermAllow => 'تفعيل التذكيرات';

  @override
  String get notifPermNotNow => 'ليس الآن';

  @override
  String get pp05SendingTitle => 'جاري إرسال التصريح...';

  @override
  String pp05UploadProgress(int uploaded, int total) {
    return 'تم رفع $uploaded من أصل $total صورة';
  }

  @override
  String get pp05SendingForm => 'جاري تسجيل التصريح لدى شركة التأمين...';

  @override
  String get pp05QueuedOfflineSubtitle =>
      'أنت غير متصل بالإنترنت. تم حفظ التصريح والصور بأمان وسيتم إرسالها تلقائياً عند عودة الاتصال.';

  @override
  String get pp05EntitlementBlockedTitle => 'يلزم اشتراك نشط للإرسال';

  @override
  String get pp05EntitlementBlockedBody =>
      'تم حفظ المسودة والصور بأمان في قائمة الانتظار. بعد تفعيل الاشتراك اضغط على إعادة المحاولة.';

  @override
  String get pp05SendFailedTitle => 'تعذر إرسال التصريح';

  @override
  String get pp05RetryButton => 'إعادة المحاولة';

  @override
  String get pp05CloseButton => 'إغلاق';

  @override
  String get dr05QueuedHeader => 'قيد الانتظار والإرسال';

  @override
  String get dr05EntitlementBadge => 'يتطلب اشتراكاً';

  @override
  String get dr05LoadError => 'تعذر تحميل التصريحات';

  @override
  String get dr05LoadMoreError => 'تعذر تحميل المزيد من التصريحات';

  @override
  String get dr05StatusSubmitted => 'مُرسل';

  @override
  String get dr05StatusAwaitingReview => 'جديد';

  @override
  String get dr05StatusUnderReview => 'قيد الدراسة';

  @override
  String get dr05StatusRequiresInfo => 'معلومات مطلوبة';

  @override
  String get dr05StatusApproved => 'مقبول';

  @override
  String get dr05StatusRejected => 'مرفوض';

  @override
  String get dr05StatusClosed => 'مغلق';

  @override
  String get dr05StatusWithdrawn => 'مسحوب';

  @override
  String get dr05StatusDraft => 'مسودة';

  @override
  String get dr05DeclaredLateBadge => 'تصريح متأخر';

  @override
  String get dr06DetailsTitle => 'تفاصيل التصريح';

  @override
  String get dr06NotFound => 'التصريح غير موجود';

  @override
  String get dr06LoadError => 'تعذر تحميل تفاصيل التصريح';

  @override
  String get dr06TimelineTitle => 'مراحل معالجة الملف';

  @override
  String get dr06TimelineOfficeVisit => 'زيارة الوكالة';

  @override
  String dr06PhotosCount(int count) {
    return '$count صور';
  }

  @override
  String dr06AddedLaterCount(int count) {
    return '$count مضافة لاحقاً';
  }

  @override
  String get dr06ChatComingSoon => 'قريباً';

  @override
  String get dr06ChatComingSoonSubtitle =>
      'ستتوفر المراسلة المباشرة مع المكلف بالملف قريباً.';

  @override
  String get dr06AnswersTitle => 'إجابات التصريح';

  @override
  String get dr06AnswersSubtitle => 'عرض ما أرسلته';

  @override
  String get dr06AnswersEmpty => 'لا توجد إجابات مرسلة.';

  @override
  String dr06DeadlineRemaining(int days) {
    return 'متبقي $days أيام للتصريح';
  }

  @override
  String get dr06DeclaredLate => 'تم التصريح بعد مهلة 7 أيام';

  @override
  String get dr06EventSubmitted => 'تم إرسال التصريح';

  @override
  String get dr06EventAwaitingReview => 'استلمته شركة التأمين';

  @override
  String get dr06EventUnderReview => 'قيد المراجعة';

  @override
  String get dr06EventRequiresInfo => 'معلومات إضافية مطلوبة';

  @override
  String get dr06EventApproved => 'تمت الموافقة';

  @override
  String get dr06EventRejected => 'مرفوض';

  @override
  String get dr06EventClosed => 'مغلق';

  @override
  String get dr06EventWithdrawn => 'تم سحب التصريح';

  @override
  String get dr06EventEvidenceAdded => 'تمت إضافة وثيقة';

  @override
  String get dr06EventIntegrityMismatch => 'تنبيه فحص الصورة';

  @override
  String get dr06AddedLaterBadge => 'مضاف لاحقاً';

  @override
  String get dr06SendingPhotoLabel => 'جاري الإرسال...';

  @override
  String get dr06AttachRollbackBanner =>
      'تعذر إرفاق الصور. تمت إزالتها من الملف.';

  @override
  String get dr07InfoBanner =>
      'الصور التي تضيفها الآن تُوسم كمضافة لاحقاً وتُعرض للمكلف بملفك.';

  @override
  String get dr07TakePhotoTitle => 'التقاط صورة الآن';

  @override
  String get dr07TakePhotoSubtitle => 'باستخدام كاميرا التطبيق';

  @override
  String get dr07StorageGridTitle => 'أو اختر من مساحة التخزين';

  @override
  String dr07UnusedCount(int count) {
    return '$count غير مستخدمة';
  }

  @override
  String get dr07CategoryQuestion => 'ما نوع هذه الصور؟';

  @override
  String get dr07CatOtherPapers => 'وثائق السائق الآخر';

  @override
  String get dr07CatDamage => 'الأضرار';

  @override
  String get dr07CatOther => 'أخرى';

  @override
  String get pp14ReasonMistake => 'ارتكبت خطأ';

  @override
  String get pp14ReasonSettled => 'تمت التسوية ودياً مع السائق الآخر';

  @override
  String get pp14ReasonNoLonger => 'لم أعد أرغب في التصريح';

  @override
  String get pp14ReasonOther => 'سبب آخر';

  @override
  String get pp14ErrorFailed =>
      'تعذر سحب الملف. يرجى التحقق من الاتصال والمحاولة مجدداً.';

  @override
  String get pp14WithdrawnSnackbar => 'تم سحب التصريح.';

  @override
  String get ad01Title => 'طابور الملفات';

  @override
  String get ad01SearchHint => 'رقم الملف أو لوحة الترقيم';

  @override
  String ad01TabNew(int count) {
    return 'جديد · $count';
  }

  @override
  String ad01TabMine(int count) {
    return 'ملفاتي · $count';
  }

  @override
  String ad01TabAll(int count) {
    return 'الكل · $count';
  }

  @override
  String get ad01FilterStatus => 'الحالة';

  @override
  String get ad01FilterDate => 'التاريخ';

  @override
  String get ad01FilterBranch => 'الوكالة';

  @override
  String get ad01FilterAll => 'الكل';

  @override
  String get ad01ClearFilters => 'مسح';

  @override
  String get ad01StatusNew => 'جديد';

  @override
  String get ad01StatusAnswerReceived => 'تم استلام الرد';

  @override
  String get ad01StatusInReview => 'قيد الدراسة';

  @override
  String get ad01StatusInfoRequested => 'معلومات مطلوبة';

  @override
  String get ad01StatusApproved => 'مقبول';

  @override
  String get ad01StatusRejected => 'مرفوض';

  @override
  String get ad01StatusClosed => 'مغلق';

  @override
  String get ad01StatusWithdrawn => 'مسحوب';

  @override
  String get ad01BadgeAddedLater => 'أضيف لاحقاً';

  @override
  String get ad01BadgeInjury => 'إصابات';

  @override
  String ad01BadgeUnread(int count) {
    return '$count غير مقروء';
  }

  @override
  String get ad01TakeCaseCta => 'تولي هذا الملف';

  @override
  String get ad01EmptyTitle => 'لا توجد ملفات في هذا الطابور';

  @override
  String get ad01EmptySubtitle => 'ستظهر هنا ملفات شركة التأمين الخاصة بك.';

  @override
  String ad01SentAgo(String ago) {
    return 'أُرسل $ago';
  }

  @override
  String ad01UpdatedAgo(String ago) {
    return 'حُدّث $ago';
  }

  @override
  String get ad02PlateCheckTitle => 'التحقق من اللوحة';

  @override
  String get ad02PlateCheckSubtitle => 'مقارنة بالعين';

  @override
  String get ad02RegisteredInApp => 'المسجلة في التطبيق';

  @override
  String get ad02PlatePhotoLabel => 'صورة اللوحة';

  @override
  String get ad02PlateMatches => 'مطابقة';

  @override
  String get ad02PlateMismatch => 'غير مطابقة';

  @override
  String get ad02PlateMatchedBadge => 'اللوحة مطابقة';

  @override
  String get ad02PlateMismatchedBadge => 'اللوحة غير مطابقة';

  @override
  String ad02PolicyTitle(String number) {
    return 'العقد $number';
  }

  @override
  String get ad02PolicyToVerify => 'قيد التحقق';

  @override
  String get ad02PolicyVerified => 'مؤكد';

  @override
  String get ad02PolicyRejected => 'مرفوض';

  @override
  String get ad02ConfirmPolicy => 'تأكيد العقد';

  @override
  String ad02PhotosTitle(int count) {
    return 'الصور · $count';
  }

  @override
  String get ad02ViewAll => 'عرض الكل';

  @override
  String get ad02TakenAtClaimTime => 'التقطت وقت التصريح';

  @override
  String get ad02IntegrityMismatch => 'تعارض في البصمة';

  @override
  String get ad02DeclaredFacts => 'الوقائع المصرح بها';

  @override
  String get ad02InfoResponsesTitle => 'إجابات السائق';

  @override
  String get ad02TimelineTitle => 'السجل الزمني';

  @override
  String get ad02ActionRequestInfo => 'طلب معلومات';

  @override
  String get ad02ActionReject => 'رفض';

  @override
  String get ad02ActionApprove => 'قبول';

  @override
  String get ad02ActionClose => 'إغلاق الملف';

  @override
  String get ad02ReadOnlyBanner => 'وضع القراءة فقط';

  @override
  String get ad02CallDriver => 'الاتصال بالسائق';

  @override
  String ad03PhotoCounter(String type, int index, int total) {
    return '$type · $index من $total';
  }

  @override
  String get ad03TakenLabel => 'الالتقاط';

  @override
  String get ad03UploadedLabel => 'الاستلام بالخادم';

  @override
  String get ad03GpsLabel => 'الموقع GPS';

  @override
  String get ad03DeclaredPlaceLabel => 'المكان المصرح به';

  @override
  String ad03DistanceFromPhoto(String distance) {
    return 'يبعد $distance عن الصورة';
  }

  @override
  String get ad03RegisteredPlateLabel => 'اللوحة المسجلة';

  @override
  String get ad03ButtonPlateMatches => 'اللوحة مطابقة';

  @override
  String get ad03ButtonDoesNotMatch => 'غير مطابقة';

  @override
  String get ad03GpsUnavailable => 'غير متاح';

  @override
  String get pp19Title => 'تولي هذا الملف؟';

  @override
  String pp19Body(String claimNumber, String driverName) {
    return 'سيتم إسناد $claimNumber · $driverName إليك وسيظهر اسمك للسائق.';
  }

  @override
  String get pp19Confirm => 'تولي هذا الملف';

  @override
  String get pp19Cancel => 'إلغاء';

  @override
  String get pp20Title => 'طلب معلومات إضافية';

  @override
  String pp20ItemLabel(int index) {
    return 'العنصر $index';
  }

  @override
  String get pp20TypeAnswer => 'إجابة';

  @override
  String get pp20TypePhoto => 'صورة';

  @override
  String get pp20ItemHint => 'اذكر ما يجب على السائق تقديمه';

  @override
  String get pp20AddItem => 'إضافة عنصر';

  @override
  String get pp20MessageLabel => 'رسالة إلى السائق (اختياري)';

  @override
  String get pp20UseTemplate => 'استخدام نموذج';

  @override
  String get pp20Send => 'إرسال الطلب';

  @override
  String get pp21Title => 'رفض الملف';

  @override
  String get pp21ReasonHeader => 'السبب';

  @override
  String get pp21ReasonPolicyInvalid => 'العقد غير ساري في تاريخ الحادث';

  @override
  String get pp21ReasonPlateMismatch => 'اللوحة لا تطابق الصور';

  @override
  String get pp21ReasonDocsIncomplete => 'الوثائق ما زالت ناقصة';

  @override
  String get pp21ReasonNotCovered => 'غير مشمول بالتأمين';

  @override
  String get pp21ReasonLate => 'تم التصريح بعد الأجل المحدد';

  @override
  String get pp21ReasonOther => 'سبب آخر';

  @override
  String get pp21NoteLabel => 'ملاحظة للملف (إلزامي)';

  @override
  String get pp21NoteHint => 'At least 10 characters explaining the decision';

  @override
  String get pp21NoteValidation => 'يرجى إدخال 10 أحرف على الأقل.';

  @override
  String get pp21Notice => 'سيتم إبلاغ السائق بالقرار والسبب.';

  @override
  String get pp21Confirm => 'رفض الملف';

  @override
  String get pp22Title => 'قبول وتحديد موعد الوكالة';

  @override
  String get pp22BranchLabel => 'الوكالة';

  @override
  String get pp22DateLabel => 'التاريخ';

  @override
  String get pp22DocumentsLabel => 'الوثائق المطلوبة';

  @override
  String get pp22DocConstat => 'المعاينة الورقية الموقعة';

  @override
  String get pp22DocLicence => 'رخصة السياقة';

  @override
  String get pp22DocRegistration => 'البطاقة الرمادية';

  @override
  String get pp22DocInsurance => 'شهادة التأمين';

  @override
  String get pp22InstructionsLabel => 'تعليمات (اختياري)';

  @override
  String get pp22AmountLabel => 'المبلغ المسجل للملف (اختياري، دج)';

  @override
  String get pp22RecordedOnly =>
      'للتسجيل فقط. لا تتم أي معاملات مالية في التطبيق.';

  @override
  String get pp22Confirm => 'قبول وإشعار السائق';
}
