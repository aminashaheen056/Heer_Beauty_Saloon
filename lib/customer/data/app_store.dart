import '../../utils/formatters.dart';

/// Stateless formatting helper retained for compatibility.
/// All business records live strictly in Cloud Firestore.
class AppStore {
  AppStore._();

  static int parsePrice(String text) => HeerFormatters.parsePrice(text);

  static String formatPrice(int amount) => HeerFormatters.formatPrice(amount);

  static String longDate(DateTime d) => HeerFormatters.longDate(d);

  static String shortDate(DateTime d) => HeerFormatters.shortDate(d);
}
