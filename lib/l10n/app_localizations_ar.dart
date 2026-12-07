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
  String get availability => 'نسبة التوفر';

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
  String get uptime => 'وقت التشغيل';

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
  String get invalidInterval => 'يجب أن تكون الفترة 5 ثوانٍ على الأقل';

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
      'تمت استعادة قاعدة البيانات بنجاح. يرجى إعادة تشغيل التطبيق.';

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
}
