// flutter_ui_taksi-ден алынды, ₸ үшін бейімделді
String formatToTenge(double amount) {
  final intAmount = amount.toInt();
  final str = intAmount.toString();
  final buffer = StringBuffer();
  final mod = str.length % 3;
  for (int i = 0; i < str.length; i++) {
    if (i != 0 && (i - mod) % 3 == 0) buffer.write(' ');
    buffer.write(str[i]);
  }
  return '${buffer.toString()} ₸';
}

double applyDiscount(double price, double discountPercent) {
  return price * (1 - discountPercent / 100);
}

String formatDiscount(double percent) => '-${percent.toInt()}%';
