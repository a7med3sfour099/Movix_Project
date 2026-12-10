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

  @override
  String get homeComment =>
      '-------------------Home----------------------------';

  @override
  String get all => 'الكل';

  @override
  String get actors => 'الممثلون';

  @override
  String get tvShows => 'المسلسلات';

  @override
  String get searchAllHint => 'ابحث عن الأفلام والمسلسلات والممثلين...';

  @override
  String get searchMoviesHint => 'ابحث عن الأفلام...';

  @override
  String get searchTvShowsHint => 'ابحث عن المسلسلات...';

  @override
  String get searchActorsHint => 'ابحث عن الممثلين...';

  @override
  String get trendingToday => 'الأكثر رواجًا اليوم';

  @override
  String get trendingThisWeek => 'الأكثر رواجًا هذا الأسبوع';

  @override
  String get discover => 'اكتشف';

  @override
  String get topMovies => 'أفضل الأفلام';

  @override
  String get topTvShows => 'أفضل المسلسلات';

  @override
  String get popularMovies => 'الأفلام الشائعة';

  @override
  String get popularTvShows => 'المسلسلات الشائعة';

  @override
  String get nowPlaying => 'يُعرض حاليًا';

  @override
  String get upcoming => 'قريبًا';

  @override
  String get onTheAir => 'يُعرض على التلفزيون';

  @override
  String get airingToday => 'يُعرض اليوم';

  @override
  String get popularActors => 'الممثلون الأكثر شهرة';

  @override
  String get nothingHereYet => 'لا يوجد شيء هنا حاليًا';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get seeMore => 'عرض المزيد';

  @override
  String get allActors => 'كل الممثلين';

  @override
  String get actresses => 'الممثلات';

  @override
  String get maleActors => 'الممثلون';

  @override
  String get filter => 'تصفية';

  @override
  String get show => 'عرض';

  @override
  String get allGenres => 'كل التصنيفات';

  @override
  String get sort => 'ترتيب';

  @override
  String get genres => 'التصنيفات';

  @override
  String get apply => 'تطبيق';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get mostPopular => 'الأكثر شعبية';

  @override
  String get topRated => 'الأعلى تقييمًا';

  @override
  String get newest => 'الأحدث';

  @override
  String get genre => 'تصنيف';

  @override
  String selectedGenresCount(int count) {
    return '$count تصنيفات';
  }

  @override
  String searchIn(String title) {
    return 'ابحث في $title';
  }

  @override
  String get defaultSort => 'الافتراضي';

  @override
  String get sortAZ => 'أ إلى ي';

  @override
  String noResultsFor(String query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get failedToLoadMoreItems => 'فشل تحميل المزيد من العناصر';

  @override
  String get exploreVaults => 'استكشف الأقسام';

  @override
  String itemsCount(String count) {
    return '$count عنصر';
  }

  @override
  String get genericError => 'حدث خطأ';

  @override
  String get watchTrailer => 'مشاهدة الإعلان';

  @override
  String get removeFromWatchlistTitle => 'إزالة من قائمة المشاهدة؟';

  @override
  String get removeMovieFromWatchlistConfirmation =>
      'هل أنت متأكد أنك تريد إزالة هذا الفيلم من قائمة المشاهدة؟ لن يظهر بعد ذلك في مكتبتك المحفوظة.';

  @override
  String get remove => 'إزالة';

  @override
  String get alreadyWatchedCannotAddToWatchlist =>
      'لقد شاهدت هذا الفيلم بالفعل، لذلك لا يمكن إضافته إلى قائمة المشاهدة';

  @override
  String get premiere => 'العرض الأول';

  @override
  String get movieType => 'فيلم';

  @override
  String get tvType => 'مسلسل';

  @override
  String get noMoviesFound => 'لم يتم العثور على أفلام';

  @override
  String get noTvShowsFound => 'لم يتم العثور على مسلسلات';

  @override
  String get noRecommendationsAvailableYet => 'لا توجد ترشيحات متاحة حاليًا.';

  @override
  String get actorProfile => 'الملف الشخصي للممثل';

  @override
  String get age => 'العمر';

  @override
  String get ageAtDeath => 'العمر عند الوفاة';

  @override
  String get years => 'سنة';

  @override
  String get born => 'تاريخ الميلاد';

  @override
  String get birthplace => 'مكان الميلاد';

  @override
  String get recommendations => 'الترشيحات';

  @override
  String get recommendedForYou => 'مقترحة لك';

  @override
  String get networkError =>
      'لا يوجد اتصال بالإنترنت. يُرجى التحقق من اتصالك بالشبكة.';

  @override
  String get requestCancelled => 'تم إلغاء الطلب.';

  @override
  String get requestTimeout =>
      'استغرق الطلب وقتًا طويلًا. يُرجى المحاولة مرة أخرى.';

  @override
  String get sessionExpired =>
      'انتهت صلاحية الجلسة. يُرجى تسجيل الدخول مرة أخرى.';

  @override
  String get permissionDenied => 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';

  @override
  String get requestedItemNotFound => 'العنصر المطلوب غير موجود.';

  @override
  String get tooManyRequests =>
      'عدد كبير جدًا من الطلبات. يُرجى المحاولة لاحقًا.';

  @override
  String get serverError => 'حدث خطأ في الخادم. يُرجى المحاولة مرة أخرى.';

  @override
  String get unexpectedResponseFormat => 'استجاب الخادم بتنسيق غير متوقع.';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع. يُرجى المحاولة مرة أخرى.';

  @override
  String get calendarComment =>
      '-------------------Calendar----------------------------';

  @override
  String get reminderType => 'نوع التذكير';

  @override
  String get movie => 'فيلم';

  @override
  String get tvShow => 'مسلسل';

  @override
  String get selectMovie => 'اختر فيلمًا';

  @override
  String get selectShow => 'اختر مسلسلًا';

  @override
  String get reminderTitle => 'عنوان التذكير';

  @override
  String get enterTitle => 'أدخل العنوان';

  @override
  String get reminderSchedule => 'موعد التذكير';

  @override
  String get enterDate => 'أدخل التاريخ';

  @override
  String get enterTime => 'أدخل الوقت';

  @override
  String get repeatFrequency => 'تكرار التذكير';

  @override
  String get none => 'بدون تكرار';

  @override
  String get daily => 'يوميًا';

  @override
  String get weekly => 'أسبوعيًا';

  @override
  String get saveReminder => 'حفظ التذكير';

  @override
  String get selectMediaOrEnterTitle =>
      'يرجى اختيار فيلم أو مسلسل أو إدخال عنوان';

  @override
  String get pleaseSelectDate => 'يرجى اختيار التاريخ';

  @override
  String get pleaseSelectTime => 'يرجى اختيار الوقت';

  @override
  String get failedToSaveReminder => 'فشل حفظ التذكير. حاول مرة أخرى.';

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get appReminder => 'تذكيرات التطبيق';

  @override
  String get scheduleAlertsDescription => 'جدول تنبيهات العروض القادمة';

  @override
  String get searchMovies => 'ابحث عن الأفلام...';

  @override
  String get searchTvShows => 'ابحث عن المسلسلات...';

  @override
  String get removeReminderTitle => 'حذف التذكير؟';

  @override
  String removeReminderConfirmation(String title) {
    return 'هل أنت متأكد أنك تريد حذف هذا التذكير الخاص بـ \"$title\"؟';
  }

  @override
  String get moviePremiere => 'عرض فيلم';

  @override
  String get tvShowCategory => 'مسلسل تلفزيوني';

  @override
  String get showPremiere => 'عرض مسلسل';

  @override
  String get scheduledPremiere => 'عرض مجدول';

  @override
  String get customAlert => 'تنبيه مخصص';

  @override
  String get remindersLoadedWithNotificationErrors =>
      'تم تحميل التذكيرات، لكن تعذّر جدولة بعض الإشعارات.';

  @override
  String get failedToLoadReminders => 'فشل تحميل التذكيرات. حاول مرة أخرى.';

  @override
  String get notificationPermissionNotGranted =>
      'تم حفظ التذكير، لكن لم يتم منح إذن الإشعارات.';

  @override
  String get notificationUpdateFailed =>
      'تم حفظ التذكير، لكن تعذّر تحديث الإشعار الخاص به.';

  @override
  String get signInRequired => 'يرجى تسجيل الدخول لإدارة التذكيرات.';

  @override
  String remindersScheduled(int count) {
    return 'تم جدولة $count تذكير';
  }

  @override
  String get calendar => 'التقويم';

  @override
  String get scheduledQueue => 'التذكيرات المجدولة';

  @override
  String get addReminder => 'إضافة تذكير';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get noRemindersScheduled => 'لا توجد تذكيرات مجدولة حتى الآن';
}
