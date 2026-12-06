const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// e.g. "Mar 12, 2024".
String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// e.g. "2 Years", "18 Months".
String formatWarranty(int months) {
  if (months % 12 == 0) {
    final years = months ~/ 12;
    return '$years ${years == 1 ? 'Year' : 'Years'}';
  }
  return '$months ${months == 1 ? 'Month' : 'Months'}';
}

/// e.g. "$1,999.00".
String formatPrice(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '\$$buffer.${parts[1]}';
}
