import 'package:intl/intl.dart';

class Formatter {
  static String currency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  static String date(String isoDate) {
    if (isoDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return DateFormat('dd MMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  static String dateTime(String isoDate) {
    if (isoDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  static String apiDate(DateTime dt) {
    return DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(dt.toUtc());
  }

  static String shortDate(DateTime dt) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(dt);
  }
}
