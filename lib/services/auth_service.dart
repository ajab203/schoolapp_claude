import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

class AuthService {
  final _auth = SupabaseConfig.auth;
  final _client = SupabaseConfig.client;

  static const String _resetPasswordWebUrl = 'https://schoolappclaude.vercel.app';

  Future<AuthResponse> signInWithEmail({required String email, required String password}) async {
    return await _auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<Map<String, dynamic>?> validateSchoolCode(String code) async {
    try {
      return await _client.from('schools')
          .select('id, name, school_code, country_code')
          .eq('school_code', code.trim().toUpperCase())
          .eq('is_active', true)
          .maybeSingle();
    } catch (_) { return null; }
  }

  Future<bool> isEmailAvailable(String email) async {
    try {
      final r = await _client.rpc('check_email_available', params: {'p_email': email.trim().toLowerCase()});
      return r as bool;
    } catch (_) { return true; }
  }

  Future<bool> isPhoneAvailable(String phone) async {
    try {
      final r = await _client.rpc('check_phone_available', params: {'p_phone': phone.trim()});
      return r as bool;
    } catch (_) { return true; }
  }

  Future<bool> isEmailRegistered(String email) async {
    try {
      final r = await _client.rpc('check_email_registered', params: {'p_email': email.trim().toLowerCase()});
      return r as bool;
    } catch (_) { return false; }
  }

  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    required String schoolCode,
    String? phone,
    String? parentPhone,
    String? dialCode,
  }) async {
    final school = await validateSchoolCode(schoolCode);
    if (school == null) throw Exception('كود المدرسة غير صحيح أو المدرسة غير نشطة.\nتأكد من الكود مع مدير مدرستك.');

    final emailFree = await isEmailAvailable(email);
    if (!emailFree) throw Exception('هذا البريد الإلكتروني مسجل بالفعل.\nيرجى استخدام بريد آخر أو تسجيل الدخول.');

    if (phone != null && phone.isNotEmpty) {
      final fullPhone = '${dialCode ?? ""}$phone';
      final phoneFree = await isPhoneAvailable(fullPhone);
      if (!phoneFree) throw Exception('رقم الهاتف هذا مسجل بالفعل.\nيرجى استخدام رقم آخر.');
    }

    final response = await _auth.signUp(
      email: email.trim(), password: password,
      data: {'full_name': fullName, 'role': role, 'phone': phone},
    );
    if (response.user == null) throw Exception('فشل في إنشاء الحساب. حاول مجدداً.');

    await _client.from('pending_registrations').insert({
      'user_id': response.user!.id,
      'school_code': schoolCode.trim().toUpperCase(),
      'requested_role': role,
      'full_name': fullName,
      'email': email.trim(),
      'phone': phone,
      'parent_phone': parentPhone,
      'status': 'pending',
    });

    return {'user': response.user, 'school_name': school['name']};
  }

  Future<void> resetPassword(String email) async {
    final registered = await isEmailRegistered(email);
    if (!registered) throw Exception('هذا البريد الإلكتروني غير مسجل في التطبيق.\nتأكد من البريد أو أنشئ حساباً جديداً.');
    await _auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: _resetPasswordWebUrl,
    );
  }

  Future<void> signOut() async => await _auth.signOut();
  User? get currentUser => _auth.currentUser;
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  /// جلب بروفايل المستخدم الحالي.
  ///
  /// ⚠️ مهم: لا نُخفي الأخطاء هنا بعد الآن.
  /// - إن لم يكن هناك مستخدم مسجَّل دخوله → نُرجع null (حالة طبيعية).
  /// - إن حدث خطأ حقيقي (شبكة، صلاحيات...) → نرمي الخطأ (Exception)
  ///   ليتعامل معه المستدعي بشكل صريح، بدلاً من افتراض "غير موافَق عليه" خطأً.
  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    // maybeSingle() لا يرمي خطأ إن لم يجد صفاً (بعكس single())
    final result = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return result;
  }

  Future<void> updatePassword(String newPassword) async {
    await _auth.updateUser(UserAttributes(password: newPassword));
  }
}
