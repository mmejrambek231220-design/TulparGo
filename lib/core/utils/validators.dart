class Validators {
  // Қазақстан телефон нөмірі: +7XXXXXXXXXX немесе 8XXXXXXXXXX
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Телефон нөмірін енгізіңіз';
    final clean = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final pattern = RegExp(r'^(\+7|8)[0-9]{10}$');
    if (!pattern.hasMatch(clean)) return 'Дұрыс телефон нөмірін енгізіңіз (+7XXXXXXXXXX)';
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Аты-жөніңізді енгізіңіз';
    if (value.trim().length < 3) return 'Аты-жөні тым қысқа';
    if (!RegExp(r'^[а-яёА-ЯЁa-zA-ZәіңғүұқөһӘІҢҒҮҰҚӨҺ\s]+$').hasMatch(value.trim())) {
      return 'Аты-жөні тек әріптерден тұруы керек';
    }
    return null;
  }

  static String? plateNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Авто нөмірін енгізіңіз';
    // Қазақстан авто нөмірі: 001 AAA 01
    final pattern = RegExp(r'^\d{3}\s?[A-ZА-Я]{2,3}\s?\d{2}$', caseSensitive: false);
    if (!pattern.hasMatch(value.trim())) return 'Дұрыс авто нөмірін енгізіңіз (мысалы: 001 AAA 01)';
    return null;
  }

  static String? notEmpty(String? value, [String field = 'Өріс']) {
    if (value == null || value.trim().isEmpty) return '$field бос болмауы керек';
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.length != 6) return '6 санды код енгізіңіз';
    if (!RegExp(r'^\d{6}$').hasMatch(value)) return 'Тек сандар енгізіңіз';
    return null;
  }
}
