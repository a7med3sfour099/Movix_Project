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
  String get enterYourName => 'أدخل اسمك';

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
}
