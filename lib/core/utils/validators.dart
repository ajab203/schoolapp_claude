class AppValidators {
  AppValidators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim()))
      return 'بريد إلكتروني غير صالح';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 8) return 'يجب أن تكون 8 خانات على الأقل';
    
    final regex = RegExp(r'^(?=.*[0-9])(?=.*[!@#$%^&*(),.?":{}|<>])(?=.*[A-Z])(?=.*[a-z]).{8,}$');
    if (!regex.hasMatch(value)) {
      return 'يجب أن تحتوي على رقم ورمز وحرف كبير وصغير واحد على الأقل';
    }
    return null;
  }

  static String? name(String? value, [String fieldName = 'هذا الحقل']) {
    if (value == null || value.trim().isEmpty) return '$fieldName مطلوب';
    if (value.trim().length < 2) return '$fieldName يجب أن يكون حرفين على الأقل';
    return null;
  }

  static String? schoolCode(String? value) {
    if (value == null || value.trim().isEmpty) return 'كود المدرسة مطلوب';
    if (value.trim().length < 4) return 'الكود يجب أن يكون 4 خانات على الأقل';
    final regex = RegExp(r'^[A-Z0-9]{4,}$');
    if (!regex.hasMatch(value.trim().toUpperCase())) {
      return 'يجب أن يكون الكود بأحرف كبيرة وأرقام فقط (4+ خانات)';
    }
    return null;
  }

  static String? phone(String? value, {bool required = false, int digits = 9}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'رقم الهاتف مطلوب' : null;
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    if (!RegExp(r'^[0-9]+$').hasMatch(cleaned)) return 'أرقام فقط';
    if (cleaned.length < digits) return 'يجب أن يكون $digits خانات';
    return null;
  }

  static String? required(String? value, [String fieldName = 'هذا الحقل']) {
    if (value == null || value.trim().isEmpty) return '$fieldName مطلوب';
    return null;
  }
}
