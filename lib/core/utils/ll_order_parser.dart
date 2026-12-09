/// Only accepts explicitly labelled LL Order lines. Never substitutes 3G,
/// phone numbers, IP addresses or ambiguous multiple orders.
class LlOrderParser {
  static String fromNotes(String notes) {
    final normalized = notes
        .replaceAll(r'\r\n', '\n')
        .replaceAll(r'\n', '\n')
        .replaceAll('\r', '');
    final values = RegExp(
      r'^[ \t]*ll[ \t_-]+order[ \t]*[:：][ \t]*([0-9٠-٩]+)[ \t]*$',
      caseSensitive: false,
      multiLine: true,
    ).allMatches(normalized).map((m) => m.group(1)!).toSet();
    return values.length == 1 ? values.single : '';
  }
}
