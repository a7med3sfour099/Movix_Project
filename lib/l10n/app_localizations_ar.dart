// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Movix';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get home => 'الرئيسية';

  @override
  String get settingComment =>
      '-----------------Setting------------------------------';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get name => 'الاسم';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get noEmail => 'لا يوجد بريد إلكتروني';

  @override
  String get verified => 'تم التحقق';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get profileUpdatedSuccessfully => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get preference => 'التفضيلات';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get about => 'حول';

  @override
  String get aboutApp => 'حول التطبيق';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get chooseYourLanguage => 'اختر لغتك';

  @override
  String get selectYourPreferredLanguage => 'اختر لغتك المفضلة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutQuestion => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmationDescription =>
      'هل أنت متأكد أنك تريد تسجيل الخروج من حساب MOVIX؟ ستظل قائمة المفضلة المحفوظة محليًا آمنة.';

  @override
  String get aboutUs => 'من نحن';

  @override
  String get applicationDescription => 'وصف التطبيق';

  @override
  String get applicationDescriptionContent =>
      'اكتشف الأفلام والمسلسلات التلفزيونية، وتعرّف على طاقم العمل، وتابع أفلامك المفضلة وقائمة المشاهدة الخاصة بك.';

  @override
  String get teamInformation => 'معلومات الفريق';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get informationWeCollect => '1. المعلومات التي نجمعها';

  @override
  String get informationWeCollectContent =>
      'يستخدم تطبيق MOVIX البيانات اللازمة لتوفير ميزات الحساب والتطبيق. تتم إدارة تسجيل الدخول والتحقق من الحساب من خلال Firebase Authentication. يتم تخزين صورة الملف الشخصي وقوائم المشاهدة والمفضلة وسجل المشاهدة والتقييمات والتذكيرات محليًا على جهازك باستخدام مساحة تخزين التطبيق وقاعدة بيانات SQLite. لا يقوم MOVIX حاليًا بمزامنة بيانات المكتبة بين الأجهزة أو مع قاعدة بيانات سحابية. قد يؤدي مسح بيانات التطبيق أو إلغاء تثبيته إلى حذف المعلومات المخزنة محليًا.';

  @override
  String get tmdbApiIntegration => '2. التكامل مع TMDB API';

  @override
  String get tmdbApiIntegrationContent =>
      'يعتمد كتالوج الأفلام والمسلسلات لدينا على البيانات الوصفية العامة التي يتم جلبها من خلال واجهة برمجة التطبيقات TMDB (The Movie Database). يستخدم MOVIX نقاط الوصول العامة لـ TMDB لجلب الملصقات وقوائم الممثلين والملخصات ومواعيد الإصدار فقط. يستخدم هذا المنتج واجهة TMDB API، لكنه غير معتمد أو مدعوم رسميًا من TMDB. لا ترسل عمليات البحث الخاصة بك أي معرّفات شخصية للتتبع إلى خوادم TMDB.';

  @override
  String get localOfflineStorage => '3. التخزين المحلي دون اتصال';

  @override
  String get localOfflineStorageContent =>
      'يستخدم MOVIX بنية تخزين تعتمد على العمل دون اتصال أولًا، من خلال مخازن مفاتيح وقيم آمنة على الجهاز وقواعد بيانات SQLite. تظل التقييمات الشخصية والملاحظات المؤرخة وحالات المشاهدة متاحة محليًا حتى عند عدم الاتصال بالإنترنت. عند مسح بيانات التطبيق أو إلغاء تثبيته دون وجود مزامنة نشطة، يتم حذف البيانات المحلية غير المتزامنة وفقًا لسياسات أمان نظام التشغيل.';

  @override
  String get acceptanceOfTerms => '1. الموافقة على الشروط';

  @override
  String get acceptanceOfTermsContent =>
      'باستخدام تطبيق MOVIX، فإنك توافق على هذه الشروط. تم تصميم التطبيق للاستخدام الفردي وغير التجاري بهدف تنظيم الأفلام والمسلسلات والاحتفاظ بسجلات المشاهدة الشخصية. يتم تخزين بيانات مكتبتك محليًا على جهازك، ولا تتم مزامنتها حاليًا بين الأجهزة. تتطلب بعض الميزات اتصالًا بالإنترنت لجلب معلومات الأفلام والمسلسلات. إذا كنت لا توافق على هذه الشروط، يُرجى التوقف عن استخدام التطبيق.';

  @override
  String get tmdbDataAndContent => '2. بيانات ومحتوى TMDB';

  @override
  String get tmdbDataAndContentText =>
      'يتم توفير جميع الأعمال الفنية والملصقات السينمائية والخلفيات العريضة بنسبة 16:9 والسير الذاتية للممثلين والبيانات الأساسية للأفلام من خلال واجهة برمجة التطبيقات الخاصة بـ The Movie Database (TMDB). يستخدم هذا المنتج واجهة TMDB API، ولكنه غير معتمد أو موثّق أو مُدار رسميًا من قِبل TMDB.';

  @override
  String get limitationOfLiability => '3. حدود المسؤولية وإخلاء المسؤولية';

  @override
  String get limitationOfLiabilityContent =>
      'يُقدَّم تطبيق MOVIX كما هو (AS IS) وحسب التوافر (AS AVAILABLE). لا نضمن استمرار الوصول دون انقطاع إلى خدمات أو قواعد بيانات الأطراف الخارجية. ولا يتحمل التطبيق المسؤولية عن فقدان البيانات الناتج عن مسح بيانات التطبيق أو إلغاء تثبيته أو تعطل الجهاز أو التغييرات التي تتم على التخزين المحلي. يتحمل المستخدم مسؤولية الاحتفاظ بنسخ احتياطية من بياناته عند الحاجة.';

  @override
  String get profileComment =>
      '-------------------Profile----------------------------';

  @override
  String get watchedHistory => 'سجل المشاهدة';

  @override
  String get totalWatchedMovies => 'إجمالي الأفلام\nالمشاهدة';

  @override
  String get totalWatchedTvShows => 'إجمالي المسلسلات\nالمشاهدة';

  @override
  String get movies => 'أفلام';

  @override
  String get series => 'مسلسلات';

  @override
  String get watchlist => 'قائمة المشاهدة';

  @override
  String get moviesInWatchlist => 'الأفلام في قائمة\nالمشاهدة';

  @override
  String get tvShowsInWatchlist => 'المسلسلات في قائمة المشاهدة';

  @override
  String get saved => 'محفوظ';

  @override
  String get allTimeFavorites => 'المفضلة طوال الوقت';

  @override
  String get favoriteMovies => 'الأفلام المفضلة';

  @override
  String get favoriteTvShows => 'المسلسلات المفضلة';

  @override
  String get curated => 'مختارة';

  @override
  String get user => 'مستخدم';

  @override
  String get authComment =>
      '-------------------Authentication----------------------------';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get loginSuccessful => 'تم تسجيل الدخول بنجاح!';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithFacebook => 'المتابعة باستخدام Facebook';

  @override
  String get continueWithX => 'المتابعة باستخدام X';

  @override
  String get continueAsGuest => 'المتابعة كضيف';

  @override
  String get guestExploreMessage => 'استكشف MOVIX دون الحاجة إلى إنشاء حساب.';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordMustMatch => 'يجب أن تتطابق كلمتا المرور';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get accountCreatedVerifyEmail =>
      'تم إنشاء الحساب! يُرجى مراجعة بريدك الإلكتروني لتأكيد حسابك.';

  @override
  String get passwordMinLength => '8 أحرف على الأقل';

  @override
  String get passwordUppercase => 'حرف كبير واحد على الأقل';

  @override
  String get passwordLowercase => 'حرف صغير واحد على الأقل';

  @override
  String get passwordNumberSpecial => 'رقم واحد ورمز خاص على الأقل';

  @override
  String get authEmailAlreadyInUse => 'هذا البريد الإلكتروني مسجل بالفعل.';

  @override
  String get authInvalidEmail => 'يرجى إدخال بريد إلكتروني صحيح.';

  @override
  String get authWeakPassword => 'كلمة المرور ضعيفة جدًا.';

  @override
  String get authOperationNotAllowed => 'طريقة تسجيل الدخول هذه غير مفعّلة.';

  @override
  String get authUserNotFound => 'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.';

  @override
  String get authInvalidCredential =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get authNetworkError => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get authTooManyRequests =>
      'عدد المحاولات كبير جدًا. حاول مرة أخرى لاحقًا.';

  @override
  String get authRequiresRecentLogin =>
      'يرجى تسجيل الدخول مرة أخرى لتنفيذ هذا الإجراء.';

  @override
  String get authCredentialAlreadyInUse =>
      'بيانات تسجيل الدخول هذه مرتبطة بحساب آخر بالفعل.';

  @override
  String get authEmailNotVerified =>
      'يرجى تأكيد بريدك الإلكتروني قبل تسجيل الدخول.';

  @override
  String get authUnknownError => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get authNoCurrentUser =>
      'لا يوجد مستخدم مسجل الدخول حاليًا. يرجى تسجيل الدخول والمحاولة مرة أخرى.';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get createNewPassword => 'أنشئ كلمة مرور جديدة';

  @override
  String get passwordChangedSuccessfully => 'تم تغيير كلمة المرور بنجاح!';

  @override
  String get passwordResetSuccessfully => 'تم إعادة تعيين كلمة المرور بنجاح!';

  @override
  String get forgetPasswordTitle => 'استعادة كلمة المرور';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get invalidEmail => 'البريد الإلكتروني غير صحيح';

  @override
  String get forgetPasswordDescription =>
      'سنرسل إليك رسالة عبر البريد الإلكتروني لإعادة تعيين كلمة المرور.';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get passwordResetEmailSent =>
      'إذا كان هناك حساب مرتبط بهذا البريد الإلكتروني، فستصلك رسالة لإعادة تعيين كلمة المرور. يُرجى مراجعة صندوق الوارد.';

  @override
  String get emailVerifiedTitle => 'تم تأكيد البريد الإلكتروني!';

  @override
  String get emailVerifiedDescription =>
      'تم تأكيد بريدك الإلكتروني بنجاح. يمكنك الآن تسجيل الدخول إلى حساب MOVIX والاستمتاع بالتطبيق.';

  @override
  String get continueToLogin => 'الانتقال إلى تسجيل الدخول';

  @override
  String get validationNameRequired => 'الاسم مطلوب';

  @override
  String get validationNameTooShort => 'الاسم قصير جدًا';

  @override
  String get validationNameStartsWithNumber => 'لا يمكن أن يبدأ الاسم برقم';

  @override
  String get validationEmailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get validationInvalidEmail => 'البريد الإلكتروني غير صحيح';

  @override
  String get validationPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get validationPasswordUppercase =>
      'يجب أن تحتوي كلمة المرور على حرف كبير';

  @override
  String get validationPasswordLowercase =>
      'يجب أن تحتوي كلمة المرور على حرف صغير';

  @override
  String get validationPasswordMinLength => 'يجب ألا تقل كلمة المرور عن 8 أحرف';

  @override
  String get validationPasswordNumber => 'يجب أن تحتوي كلمة المرور على رقم';

  @override
  String get validationPasswordSpecialCharacter =>
      'يجب أن تحتوي كلمة المرور على رمز خاص';

  @override
  String get validationConfirmPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get validationPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get validationCurrentPasswordRequired =>
      'يرجى إدخال كلمة المرور الحالية';
}
