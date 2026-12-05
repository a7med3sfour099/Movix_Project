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
  String get comment => '----------------------------------------------';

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
      'يعالج تطبيق MOVIX الحد الأدنى الضروري من البيانات الوصفية لتوفير ميزات تنظيم المحتوى الشخصي. نجمع بيانات الحساب الاختيارية، مثل اسم العرض والصورة الشخصية، عند إنشاء حساب. يتم تخزين قوائم المشاهدة والمفضلة والتصنيفات الشخصية التي تنشئها ضمن مساحة التخزين المحلية الآمنة للتطبيق، ومزامنتها مع مساحة التخزين السحابية الخاصة بك.';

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
      'باستخدام تطبيق MOVIX أو تصفح محتواه أو مزامنة مكتبتك من خلاله، فإنك توافق صراحةً على الالتزام بهذه الأحكام القانونية. تم تصميم MOVIX للاستخدام الفردي فقط، بهدف تنظيم الوسائط واختيارها والاحتفاظ بسجلات المشاهدة الشخصية، وليس للاستخدام التجاري. إذا كنت لا توافق على هذه الشروط، يُرجى إنهاء جلستك المحلية وإيقاف مزامنة التطبيق.';

  @override
  String get tmdbDataAndContent => '2. بيانات ومحتوى TMDB';

  @override
  String get tmdbDataAndContentText =>
      'يتم توفير جميع الأعمال الفنية والملصقات السينمائية والخلفيات العريضة بنسبة 16:9 والسير الذاتية للممثلين والبيانات الأساسية للأفلام من خلال واجهة برمجة التطبيقات الخاصة بـ The Movie Database (TMDB). يستخدم هذا المنتج واجهة TMDB API، ولكنه غير معتمد أو موثّق أو مُدار رسميًا من قِبل TMDB.';

  @override
  String get limitationOfLiability => '3. حدود المسؤولية وإخلاء المسؤولية';

  @override
  String get limitationOfLiabilityContent =>
      'يُقدَّم تطبيق MOVIX كما هو (AS IS) وحسب التوافر (AS AVAILABLE). وعلى الرغم من توفير آليات لتخزين البيانات الوصفية مؤقتًا وإتاحتها دون اتصال بالإنترنت، فإننا لا نقدم أي ضمانات بشأن استمرارية الاتصال بالشبكات أو قواعد البيانات التابعة لأطراف خارجية. ولا يتحمل القائمون على MOVIX أو المتعاونون أو المساهمون فيه، تحت أي ظرف، المسؤولية عن الأضرار غير المباشرة أو العرضية أو الاستثنائية الناتجة عن عدم تزامن البيانات أو التعديلات التي تتم على الجهاز المحلي.';
}
