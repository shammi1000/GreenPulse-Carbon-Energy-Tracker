import 'package:intl/intl.dart';

class Formatters {
  static final _num0 = NumberFormat('#,##0');
  static final _num1 = NumberFormat('#,##0.0');

  static String kgCo2(double value) {
    if (value >= 1000) {
      return '${_num1.format(value / 1000)} tCO₂e';
    }
    return '${_num1.format(value)} kgCO₂e';
  }

  static String kwh(double value) => '${_num1.format(value)} kWh';

  static String date(DateTime d) => DateFormat('EEE, MMM d').format(d);

  static String time(DateTime d) => DateFormat('h:mm a').format(d);

  static String compact(double v) {
    if (v.abs() >= 1000) return _num1.format(v / 1000) + 'k';
    return _num0.format(v);
  }
}
