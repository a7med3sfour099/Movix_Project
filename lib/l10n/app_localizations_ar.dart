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
  String get darkMode => 'الوضع الداكن';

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
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get enterYourName => 'أدخل اسمك';

  @override
  String get enterYourPassword => 'أدخل كلمة المرور';

  @override
  String get passwordConfirmation => 'تأكيد كلمة المرور';

  @override
  String get enterCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get enterNewPassword => 'أدخل كلمة المرور الجديدة';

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
  String get emailVerificationErrorTitle => 'انتهت صلاحية رابط التحقق';

  @override
  String get emailVerificationErrorDescription =>
      'رابط التحقق منتهي الصلاحية أو غير صالح أو تم استخدامه من قبل. يُرجى الرجوع إلى تسجيل الدخول وطلب رسالة تحقق جديدة.';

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
  String get photosGallery => 'معرض الصور';

  @override
  String viewAllPhotos(int count) {
    return 'عرض جميع الصور ($count)';
  }

  @override
  String get noActorsFound => 'لم يتم العثور على ممثلين';

  @override
  String get noBiographyAvailable => 'لا توجد سيرة ذاتية متاحة حاليًا.';

  @override
  String get biography => 'السيرة الذاتية';

  @override
  String get knownAliases => 'الأسماء البديلة';

  @override
  String popularity(String value) {
    return 'الشعبية $value';
  }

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

  @override
  String get notificationPermissionTitle => 'إذن الإشعارات مطلوب';

  @override
  String get notificationPermissionDescription =>
      'الإشعارات غير مسموح بها حاليًا. يمكنك تفعيلها من إعدادات التطبيق حتى تصلك تذكيرات الأفلام.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get notificationSettingsUpdateFailed =>
      'تعذر تحديث إعدادات الإشعارات. حاول مرة أخرى.';

  @override
  String get searchComment =>
      '-------------------Search----------------------------';

  @override
  String get search => 'بحث';

  @override
  String filterWithCount(int count) {
    return 'تصفية ($count)';
  }

  @override
  String get ascending => 'تصاعدي';

  @override
  String get descending => 'تنازلي';

  @override
  String get arabicOnly => 'المحتوى العربي';

  @override
  String get searchEmptyHint => 'ابحث عن الأفلام والمسلسلات والممثلين';

  @override
  String get searchHistory => 'سجل البحث';

  @override
  String get recentlyViewed => 'شوهد مؤخرًا';

  @override
  String get noSearchResults => 'لم يتم العثور على نتائج';

  @override
  String get noResultsMatchFilters => 'لا توجد نتائج تطابق عوامل التصفية';

  @override
  String get allTime => 'كل الفترات';

  @override
  String get older => 'أقدم';

  @override
  String decade(int decade) {
    return 'عقد $decade';
  }

  @override
  String get rating => 'التقييم';

  @override
  String get releaseDate => 'تاريخ الإصدار';

  @override
  String get title => 'الاسم';

  @override
  String get leastPopularFirst => 'الأقل شعبية أولًا';

  @override
  String get mostPopularFirst => 'الأكثر شعبية أولًا';

  @override
  String get oldestFirst => 'الأقدم أولًا';

  @override
  String get newestFirst => 'الأحدث أولًا';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get releaseYear => 'سنة الإصدار';

  @override
  String get any => 'أي تقييم';

  @override
  String get noGenresAvailable => 'لا توجد تصنيفات متاحة';

  @override
  String get actor => 'ممثل';

  @override
  String get actress => 'ممثلة';

  @override
  String get searchMoviesTvActorsHint =>
      'ابحث عن الأفلام والمسلسلات والممثلين...';

  @override
  String get sortPopularity => 'الشعبية';

  @override
  String get sortRating => 'التقييم';

  @override
  String get sortReleaseDate => 'تاريخ الإصدار';

  @override
  String get sortTitle => 'العنوان';

  @override
  String get filters => 'الفلاتر';

  @override
  String get filterRating => 'التقييم';

  @override
  String get detailsComment =>
      '-------------------Details----------------------------';

  @override
  String get movieDetails => 'تفاصيل الفيلم';

  @override
  String get tvShowDetails => 'تفاصيل المسلسل';

  @override
  String get cast => 'طاقم العمل';

  @override
  String get notReleasedYet => 'لم يُعرض بعد';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get noOverviewAvailable => 'لا توجد نبذة متاحة حاليًا.';

  @override
  String get averageRating => 'متوسط التقييم';

  @override
  String get officialTrailer => 'الإعلان الرسمي';

  @override
  String get trailerNotAvailable => 'الإعلان غير متاح حاليًا';

  @override
  String get castNotAnnouncedYet => 'لم يتم الإعلان عن طاقم العمل بعد';

  @override
  String get watchSeries => 'مشاهدة المسلسل';

  @override
  String get watchMovie => 'مشاهدة الفيلم';

  @override
  String get watchingSoon => 'قريبًا';

  @override
  String get comingSoon => 'سيُعرض قريبًا';

  @override
  String get stayTuned => 'ترقبوا';

  @override
  String get season => 'موسم';

  @override
  String get seasons => 'مواسم';

  @override
  String get hours => 'س';

  @override
  String get minutes => 'د';

  @override
  String get rateNow => 'قيّم الآن';

  @override
  String get favorite => 'المفضلة';

  @override
  String get watched => 'تمت مشاهدته';

  @override
  String get removeFromWatchlistDescription =>
      'هل أنت متأكد أنك تريد إزالة هذا الفيلم من قائمة المشاهدة؟ لن يظهر بعد ذلك في مكتبتك المحفوظة.';

  @override
  String get removeFromFavoritesTitle => 'إزالة من المفضلة؟';

  @override
  String get removeFromFavoritesDescription =>
      'هل أنت متأكد أنك تريد إزالة هذا الفيلم من المفضلة؟ لن يظهر بعد ذلك في مكتبتك المحفوظة.';

  @override
  String get removeFromHistoryTitle => 'إزالة من السجل؟';

  @override
  String get removeFromHistoryDescription =>
      'هل أنت متأكد أنك تريد إزالة هذا العمل من سجلك؟ لن يُحتسب بعد ذلك كمحتوى شاهدته.';

  @override
  String get selectedRating => 'التقييم المحدد';

  @override
  String get alreadyWatchedCannotAddWatchlist =>
      'لقد شاهدت هذا العمل بالفعل، لذلك لا يمكن إضافته إلى قائمة المشاهدة';

  @override
  String get addedToHistory => 'تمت الإضافة إلى السجل';

  @override
  String get rateThisMovie => 'قيّم هذا الفيلم';

  @override
  String get rateThisTvShow => 'قيّم هذا المسلسل';

  @override
  String get howWouldYouRateIt => 'ما تقييمك لهذا العمل؟';

  @override
  String get selectYourRating => 'اختر تقييمك';

  @override
  String get submitRating => 'إرسال التقييم';

  @override
  String get related => 'أعمال ذات صلة';

  @override
  String get noRelatedMovies => 'لا توجد أفلام أخرى في هذه السلسلة حاليًا.';

  @override
  String get noRelatedTvShows => 'لا توجد مواسم متاحة لهذا المسلسل.';

  @override
  String get episodes => 'الحلقات';

  @override
  String get noEpisodes => 'لا توجد حلقات متاحة لهذا الموسم.';

  @override
  String get episode => 'الحلقة';

  @override
  String get guestStars => 'ضيوف الشرف';

  @override
  String get crew => 'فريق العمل';

  @override
  String get onboardingComment =>
      '-------------------OnBoarding----------------------------';

  @override
  String get onboardingTagline1 => 'ذوقك الخاص، وعالمك المميز.';

  @override
  String get onboardingTitle1 => 'اكتشف ما تحب';

  @override
  String get onboardingDescription1 =>
      'أفلام أم مسلسلات؟ اختر الأنواع واللغات التي تفضلها، وسنجد لك القصص المناسبة لذوقك.';

  @override
  String get onboardingTagline2 => 'ابحث أقل، واستمتع أكثر.';

  @override
  String get onboardingTitle2 => 'اكتشف فيلمك القادم';

  @override
  String get onboardingDescription2 =>
      'ابحث عن الأفلام والمسلسلات والممثلين في مكان واحد. حدد النوع، وانتقل إلى أي عمل، واكتشف الأشخاص وراءه.';

  @override
  String get onboardingTagline3 => 'كل قصة، بكل تفاصيلها.';

  @override
  String get onboardingTitle3 => 'استكشف كل قصة';

  @override
  String get onboardingDescription3 =>
      'افتح أي عمل للاطلاع على قصته وطاقم التمثيل والتقييمات وتفاصيل الإصدار. كل ما تحتاجه لاختيار ما ستشاهده بعد ذلك في مكان واحد.';

  @override
  String get onboardingTagline4 => 'قصصك معك دائمًا.';

  @override
  String get onboardingTitle4 => 'احتفظ بعالمك السينمائي معك';

  @override
  String get onboardingDescription4 =>
      'احفظ أعمالك المفضلة، وقيّم ما شاهدته، ولا تفوّت الإصدارات القادمة. قوائمك متاحة لك حتى دون اتصال بالإنترنت.';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get next => 'التالي';

  @override
  String get skip => 'تخطي';

  @override
  String get setYourScene => 'خصص عالمك السينمائي.';

  @override
  String get pickTypeAndGenres => 'اختر نوع المحتوى والأنواع التي تفضلها.';

  @override
  String get scienceFictionGenre => 'خيال علمي';

  @override
  String get mysteryGenre => 'غموض';

  @override
  String get romanceGenre => 'رومانسي';

  @override
  String get trendingTopRatedUpcoming =>
      'الأكثر رواجًا وتقييمًا والإصدارات القادمة، خصيصًا لك';

  @override
  String get searchMoviesSeriesActors => 'ابحث عن الأفلام والمسلسلات والممثلين';

  @override
  String forYouMatch(int match) {
    return 'مقترح لك · تطابق بنسبة $match٪';
  }

  @override
  String playsCharacter(String character) {
    return 'بدور $character';
  }

  @override
  String get castAndStory => 'طاقم العمل والقصة';

  @override
  String get trendingNow => 'الرائج الآن';

  @override
  String get newReleases => 'الإصدارات الجديدة';

  @override
  String thisWeekRank(int rank) {
    return 'الترتيب #$rank هذا الأسبوع';
  }

  @override
  String get adventureGenre => 'مغامرة';

  @override
  String get aboutTheFilm => 'عن الفيلم';

  @override
  String asCharacter(String character) {
    return 'بدور $character';
  }

  @override
  String get fullCast => 'طاقم التمثيل بالكامل';

  @override
  String get ratings => 'التقييمات';

  @override
  String get details => 'التفاصيل';

  @override
  String get favorites => 'المفضلة';

  @override
  String get released => 'صدر';

  @override
  String get premieres => 'يُعرض لأول مرة';

  @override
  String get onYourCalendar => 'على تقويمك';

  @override
  String calendarMediaDate(String type, String verb, String month, String day) {
    return '$type · $verb $day $month';
  }

  @override
  String get onboardingFeaturedOverview =>
      'يواجه أبطال محبوبون من ثلاثة عوالم مختلفة مصيرًا مشتركًا وخطرًا وجوديًا غير مسبوق.';

  @override
  String get offlineComment =>
      '--------------------Offline----------------------------';

  @override
  String get loginRequired => 'تسجيل الدخول مطلوب';

  @override
  String get guestModeDescription =>
      'سجّل الدخول إلى حسابك لاستكشاف هذا المحتوى والاستمتاع بتجربة MOVIX الكاملة.';

  @override
  String get youreOffline => 'أنت غير متصل بالإنترنت';

  @override
  String get offlineDescription =>
      'يتم عرض المفضلة وقائمة المشاهدة المحفوظة. يُرجى التحقق من اتصالك بالإنترنت لمزامنة البيانات الجديدة.';

  @override
  String get goToLibrary => 'الانتقال إلى المكتبة';

  @override
  String get retryConnection => 'إعادة المحاولة';

  @override
  String get internetNoConnection =>
      'لا يوجد اتصال بالإنترنت. يُرجى المحاولة مرة أخرى.';

  @override
  String get internetUnknownError =>
      'حدث خطأ غير متوقع. يُرجى المحاولة مرة أخرى.';

  @override
  String get libraryComment =>
      '--------------------Library----------------------------';

  @override
  String get library => 'مكتبتي';

  @override
  String get history => 'سجل المشاهدة';

  @override
  String get noFavoritesYet => 'لا توجد مفضلات حتى الآن';

  @override
  String get savedMoviesAndShowsAppearHere =>
      'ستظهر الأفلام والمسلسلات التي تحفظها هنا';

  @override
  String get yourWatchlistIsEmpty => 'قائمة المشاهدة فارغة';

  @override
  String get noHistoryYet => 'لا يوجد سجل مشاهدة حتى الآن';

  @override
  String get watchedMoviesAndShowsAppearHere =>
      'ستظهر هنا الأفلام والمسلسلات التي تحددها كمُشاهدة';

  @override
  String nothingForFilter(String filter) {
    return 'لا توجد عناصر ضمن تصنيف \"$filter\"';
  }

  @override
  String get addedToFavorites => 'تمت الإضافة إلى المفضلة';

  @override
  String get removedFromFavorites => 'تمت الإزالة من المفضلة';

  @override
  String get removedFromHistory => 'تمت الإزالة من سجل المشاهدة';

  @override
  String get addedToWatchlist => 'تمت الإضافة إلى قائمة المشاهدة';

  @override
  String get removedFromWatchlist => 'تمت الإزالة من قائمة المشاهدة';

  @override
  String get removeMovieFromFavoritesConfirmation =>
      'هل أنت متأكد أنك تريد إزالة هذا الفيلم من المفضلة؟ لن يظهر بعد ذلك ضمن العناصر المحفوظة في مكتبتك.';

  @override
  String get inHistory => 'في سجل المشاهدة';

  @override
  String get addToHistory => 'إضافة إلى سجل المشاهدة';

  @override
  String get deleteFromHistoryTitle => 'حذف من سجل المشاهدة';

  @override
  String get removeHistoryItemConfirmation =>
      'هل أنت متأكد أنك تريد إزالة هذا العنصر من سجل المشاهدة؟';

  @override
  String get inFavorites => 'في المفضلة';

  @override
  String get addToFavorites => 'إضافة إلى المفضلة';
}
