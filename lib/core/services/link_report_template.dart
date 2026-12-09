import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/core/utils/ll_order_parser.dart';

/// The approved Arabic outage letter. Identifiers remain strings so leading
/// zeroes are preserved. Station details are optional, but must be a pair.
class LinkReportTemplate {
  static const contactName = 'م/ هشام';
  static const contactPhone = '01010394999';

  static String _line(String value) =>
      value.trim().replaceAll(RegExp(r'[\r\n]+'), ' ');
  static String order(LinkEntity link) => link.branchLlOrder.trim().isNotEmpty
      ? link.branchLlOrder.trim()
      : LlOrderParser.fromNotes(link.notes);

  /// The current link name is the single source of truth, including stations.
  static List<String> missingFields(LinkEntity link) => [
    if (link.name.trim().isEmpty) 'name',
    if (order(link).isEmpty) 'branchLlOrder',
    if (link.site.trim().isEmpty) 'site',
    if (link.stationLlOrder.trim().isNotEmpty &&
        link.stationName.trim().isEmpty)
      'stationName',
    if (link.stationName.trim().isNotEmpty &&
        link.stationLlOrder.trim().isEmpty)
      'stationLlOrder',
  ];

  static String subject(LinkEntity link) =>
      'بلاغ عطل بخط الربط — ${_line(link.name)}';

  static String body(LinkEntity link, {bool preview = false}) {
    final missing = missingFields(link);
    if (missing.isNotEmpty && !preview) {
      throw ArgumentError('Missing email details: ${missing.join(', ')}');
    }
    final branch = _line(link.name);
    final station = link.stationName.trim().isEmpty
        ? null
        : _line(link.stationName);
    final connection = station == null ? branch : '$branch و$station';
    final orders = [
      if (order(link).isNotEmpty)
        'رقم أمر الطلب ب$branch (LL Order): ${_line(order(link))}',
      if (station != null && link.stationLlOrder.trim().isNotEmpty)
        'رقم أمر الطلب ب$station (LL Order): ${_line(link.stationLlOrder)}',
    ].join('\n');
    return '''تحية طيبة وبعد،،،
نود إفادتكم بوجود عطل فني وانقطاع في الخدمة الخاصة بخط الربط المتعلق ب$connection

بيانات الخط والعطل:
$orders
الموقع: ${_line(link.site)}

بيانات التواصل والمتابعة:
المسؤول من المركز الرئيسي: $contactName — $contactPhone
برجاء العمل على اتخاذ اللازم لإصلاح العطل وإعادة الخدمة للعمل في أقرب وقت ممكن، وإفادتنا بالمستجدات.

شاكرين لكم حسن تعاونكم

مع خالص التقدير''';
  }
}
