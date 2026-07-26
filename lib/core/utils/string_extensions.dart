/// امتداد آمن لاستخراج أول حرف من اسم — يمنع انهيار substring(0,1)
/// عند وجود اسم فارغ (وليس null فقط، بل '' أيضاً)
extension SafeStringExtension on String? {
  /// يُرجع أول حرف من النص، أو '?' إن كان فارغاً/null
  String get safeInitial {
    final value = this;
    if (value == null || value.trim().isEmpty) return '؟';
    return value.trim().substring(0, 1);
  }

  /// يُرجع النص نفسه أو قيمة بديلة إن كان فارغاً/null
  String orDefault([String fallback = '—']) {
    final value = this;
    if (value == null || value.trim().isEmpty) return fallback;
    return value;
  }
}
