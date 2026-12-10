// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مراقب الشبكة';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get links => 'الروابط';

  @override
  String get events => 'الأحداث';

  @override
  String get settings => 'الإعدادات';

  @override
  String get totalLinks => 'إجمالي الروابط';

  @override
  String get onlineLinks => 'الروابط المتصلة';

  @override
  String get offlineLinks => 'الروابط المنقطعة';

  @override
  String get availability => 'المتاح حاليًا';

  @override
  String get lastUpdate => 'آخر تحديث';

  @override
  String get status => 'الحالة';

  @override
  String get linkName => 'اسم الرابط';

  @override
  String get ipAddress => 'عنوان IP';

  @override
  String get site => 'الموقع';

  @override
  String get latency => 'زمن الاستجابة';

  @override
  String get lastCheck => 'آخر فحص';

  @override
  String get uptime => 'نجاح الفحص (آخر 500)';

  @override
  String get search => 'بحث...';

  @override
  String get filter => 'تصفية';

  @override
  String get all => 'الكل';

  @override
  String get online => 'متصل';

  @override
  String get offline => 'منقطع';

  @override
  String get highLatency => 'زمن استجابة مرتفع';

  @override
  String get addLink => 'إضافة رابط';

  @override
  String get editLink => 'تعديل الرابط';

  @override
  String get deleteLink => 'حذف الرابط';

  @override
  String get siteName => 'اسم الموقع';

  @override
  String get linkType => 'نوع الرابط';

  @override
  String get pingInterval => 'فترة الفحص (ثواني)';

  @override
  String get notes => 'ملاحظات';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get confirmDelete => 'هل أنت متأكد من حذف هذا الرابط؟';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidIp => 'عنوان IP غير صالح';

  @override
  String get invalidInterval => 'أدخل مدة من 5 إلى 86400 ثانية';

  @override
  String get linkDetails => 'تفاصيل الرابط';

  @override
  String get lastPing => 'آخر فحص';

  @override
  String get averageLatency => 'متوسط زمن الاستجابة';

  @override
  String get numberOfOutages => 'عدد الانقطاعات';

  @override
  String get currentDowntime => 'مدة الانقطاع الحالية';

  @override
  String get lastOnlineTime => 'آخر وقت اتصال';

  @override
  String get eventLogs => 'سجل الأحداث';

  @override
  String get timestamp => 'الوقت';

  @override
  String get eventType => 'نوع الحدث';

  @override
  String get details => 'التفاصيل';

  @override
  String get linkDown => 'انقطاع الرابط';

  @override
  String get linkUp => 'عودة الرابط';

  @override
  String get noLinks => 'لا توجد روابط';

  @override
  String get noLinksDescription => 'أضف أول رابط شبكة لبدء المراقبة.';

  @override
  String get noEvents => 'لا توجد أحداث';

  @override
  String get noEventsDescription => 'ستظهر الأحداث عند تغيير حالة الروابط.';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get error => 'حدث خطأ ما';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get highLatencyThreshold => 'حد زمن الاستجابة المرتفع (مللي ثانية)';

  @override
  String get monitoringStatus => 'حالة المراقبة';

  @override
  String get monitoringActive => 'نشط';

  @override
  String get monitoringInactive => 'غير نشط';

  @override
  String get about => 'حول';

  @override
  String get version => 'الإصدار';

  @override
  String get actions => 'إجراءات';

  @override
  String get edit => 'تعديل';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get ascending => 'تصاعدي';

  @override
  String get descending => 'تنازلي';

  @override
  String get never => 'أبداً';

  @override
  String get ms => 'مللي ثانية';

  @override
  String get seconds => 'ثوانٍ';

  @override
  String get minutes => 'دقائق';

  @override
  String get hours => 'ساعات';

  @override
  String get days => 'أيام';

  @override
  String get linkRestored => 'تم استعادة الرابط';

  @override
  String get linkDownNotification => 'الرابط منقطع';

  @override
  String get linkUpNotification => 'الرابط متصل مجدداً';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get recentEvents => 'الأحداث الأخيرة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get filterByType => 'تصفية حسب النوع';

  @override
  String get filterByStatus => 'تصفية حسب الحالة';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get fiber => 'ألياف بصرية';

  @override
  String get wireless => 'لاسلكي';

  @override
  String get microwave => 'مايكروويف';

  @override
  String get satellite => 'قمر صناعي';

  @override
  String get other => 'أخرى';

  @override
  String get currentStatus => 'الحالة الحالية';

  @override
  String get monitoringEngine => 'محرك المراقبة';

  @override
  String get database => 'قاعدة البيانات';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get enableNotifications => 'تفعيل إشعارات سطح المكتب';

  @override
  String get trace => 'تتبع المسار';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get checkNow => 'فحص الآن';

  @override
  String get checking => 'جاري الفحص...';

  @override
  String get backupDatabase => 'نسخ احتياطي لقاعدة البيانات';

  @override
  String get restoreDatabase => 'استعادة قاعدة البيانات';

  @override
  String get backupSuccess => 'تم إنشاء النسخة الاحتياطية بنجاح';

  @override
  String get backupFailed => 'فشل في إنشاء النسخة الاحتياطية';

  @override
  String get restoreSuccess =>
      'تم استرجاع قاعدة البيانات. يمكن متابعة المراقبة بدون إعادة تشغيل.';

  @override
  String get restoreFailed => 'فشل في استعادة قاعدة البيانات';

  @override
  String get ping => 'فحص اتصال (Ping)';

  @override
  String get disableNotification => 'إلغاء الإشعارات';

  @override
  String get enableNotification => 'تفعيل الإشعارات';

  @override
  String get clearDatabase => 'مسح قاعدة البيانات';

  @override
  String get confirmClearDatabase =>
      'هل أنت متأكد من أنك تريد حذف جميع البيانات من قاعدة البيانات؟';

  @override
  String get clearSuccess => 'تم مسح قاعدة البيانات بنجاح';

  @override
  String get clearFailed => 'فشل في مسح قاعدة البيانات';

  @override
  String get stale => 'نتيجة قديمة';

  @override
  String get monitorHealth => 'صحة محرك المراقبة';

  @override
  String get activeProbes => 'الفحوصات الجارية';

  @override
  String get queuedProbes => 'فحوصات في الانتظار';

  @override
  String get completedProbes => 'الفحوصات المكتملة';

  @override
  String get probeErrors => 'أخطاء التنفيذ';

  @override
  String get lastError => 'آخر خطأ تنفيذ';

  @override
  String get failureThreshold => 'عدد الفحوصات الفاشلة لتأكيد الانقطاع';

  @override
  String get recoveryThreshold => 'عدد الفحوصات الناجحة لتأكيد الاستعادة';

  @override
  String get maxConcurrentPings => 'الحد الأقصى للفحوصات المتزامنة';

  @override
  String get keepPingSamples => 'عدد العينات المحتفظ بها لكل لينك';

  @override
  String get retentionHelp =>
      'يتم تنظيف عينات Ping الأقدم كل ساعة، مع الاحتفاظ بالأحداث والانقطاعات.';

  @override
  String get alertConfirmationHelp =>
      'الحالة المباشرة تعرض آخر فحص. التنبيهات والانقطاعات تتطلب عدد الفحوصات المتتالية المحدد أدناه.';

  @override
  String get confirmRestore =>
      'استبدال البيانات الحالية بالنسخة الاحتياطية؟ يتم حفظ نسخة استعادة أولًا. النسخ غير الصالحة لا تغيّر البيانات الحالية.';

  @override
  String get previousPage => 'الصفحة السابقة';

  @override
  String get nextPage => 'الصفحة التالية';

  @override
  String get page => 'صفحة';

  @override
  String get exportCsv => 'تصدير اللينكات CSV';

  @override
  String get exportSuccess => 'تم حفظ التصدير';

  @override
  String get exportDiagnostics => 'تصدير معلومات التشخيص';

  @override
  String get diagnosticsHelp =>
      'يصدّر عدادات المحرك وإصدار التطبيق فقط؛ بدون كلمات مرور أو عناوين IP أو أسماء لينكات أو رسائل أخطاء خام.';

  @override
  String get rawSamples => 'آخر 500 فحص';

  @override
  String get pingOutputLimit => 'آخر 500 سطر · يتوقف تلقائيًا بعد 10 دقائق';

  @override
  String get paused => 'متوقف مؤقتًا';

  @override
  String get pauseLink => 'إيقاف المراقبة مؤقتًا';

  @override
  String get resumeLink => 'استئناف المراقبة';

  @override
  String get recentProbes => 'الفحوصات الأخيرة (حتى 120)';

  @override
  String get packetLoss => 'نسبة فشل الفحص';

  @override
  String get jitter => 'تفاوت زمن الاستجابة (Jitter)';

  @override
  String get latencyRange => 'نطاق زمن الاستجابة';

  @override
  String get reportDetails => 'بيانات بريد بلاغ العطل';

  @override
  String get reportDetailsHelp =>
      'اسم الخط والموقع من بيانات الرابط أعلاه. يُستخرج LL Order من الملاحظات عند توفره. اختر محطة إضافية من الروابط الموجودة عند معاينة الرسالة.';

  @override
  String get branchName => 'اسم الفرع';

  @override
  String get branchLlOrder => 'رقم أمر طلب هذا الخط (LL Order)';

  @override
  String get stationName => 'اسم المحطة';

  @override
  String get stationLlOrder => 'رقم أمر الطلب للمحطة (LL Order)';

  @override
  String get previewReport => 'معاينة بريد بلاغ العطل';

  @override
  String get emailFrom => 'من';

  @override
  String get emailTo => 'إلى';

  @override
  String get emailSubject => 'الموضوع';

  @override
  String get sendEmail => 'إرسال البريد';

  @override
  String get emailSending => 'جاري إرسال البريد…';

  @override
  String get emailSent => 'تم إرسال البريد بنجاح';

  @override
  String get emailFailed => 'تعذر إرسال البريد. يرجى المحاولة مرة أخرى.';

  @override
  String get emailMissingDetails => 'أكمل بيانات اللينك التالية قبل الإرسال:';

  @override
  String get reportOutage => 'إرسال بلاغ عطل بالبريد';

  @override
  String get networkWorkspace => 'مساحة عمليات الشبكة';

  @override
  String get desktopMonitoring => 'مراقبة الخطوط ومتابعة الأعطال';

  @override
  String get notChecked => 'لم يُفحص بعد';

  @override
  String get linksSubtitle => 'ابحث عن خط ربط، تابع حالته أو ابدأ الفحص.';

  @override
  String get eventsSubtitle => 'سجل قابل للبحث للانقطاعات واستعادة الخدمة.';

  @override
  String get settingsSubtitle => 'تحكم في المراقبة والتنبيهات وحفظ البيانات.';

  @override
  String get needsAttention => 'يحتاج متابعة';

  @override
  String get noAttention => 'لا توجد خطوط تحتاج متابعة حاليًا.';

  @override
  String get networkOverview => 'نظرة عامة على الشبكة';

  @override
  String get connectionDetails => 'بيانات الاتصال';

  @override
  String get emailCc => 'نسخة إلى';

  @override
  String get emailDelivery => 'إعدادات إرسال البريد';

  @override
  String get emailDeliveryHelp =>
      'تُرسل بلاغات الأعطال إلى العناوين التالية بعد المعاينة.';

  @override
  String get copyOutput => 'نسخ النتائج';

  @override
  String get copied => 'تم النسخ';

  @override
  String get connectionHelp => 'اسم خط الربط وعنوان الشبكة والموقع.';

  @override
  String get filterResults => 'الخطوط المطابقة';

  @override
  String get operations => 'العمليات';

  @override
  String get stopDiagnostics => 'إيقاف';

  @override
  String get closeDialog => 'إغلاق';

  @override
  String get llOrderHelp =>
      'رقم أمر طلب خط الربط لدى شركة الاتصالات؛ ليس عنوان IP ولا رقم طلب 3G. أدخله فقط من بيانات مزود الخدمة.';

  @override
  String get relatedReportLink => 'إضافة رابط / محطة للبلاغ (اختياري)';

  @override
  String get selectedLinkOnly => 'الرابط المحدد فقط';

  @override
  String get gridView => 'عرض الكروت';

  @override
  String get listView => 'عرض الجدول';
}
