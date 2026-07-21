import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/earthy_button.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';
import 'package:flutter/services.dart';

class CountryData {
  final String nameAr;
  final String code;
  final String dialCode;
  final int phoneDigits;
  final String flag;
  const CountryData({required this.nameAr, required this.code,
    required this.dialCode, required this.phoneDigits, required this.flag});
}

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl   = TextEditingController();
  final _fatherNameCtrl  = TextEditingController();
  final _grandfatherCtrl = TextEditingController();
  final _familyNameCtrl  = TextEditingController();
  final _emailCtrl       = TextEditingController();
  final _passCtrl        = TextEditingController();
  final _phoneCtrl       = TextEditingController();
  final _parentPhoneCtrl = TextEditingController();
  final _schoolCodeCtrl  = TextEditingController();

  String _selectedRole = 'parent';
  bool _isLoading = false;
  bool _obscurePass = true;

  bool? _emailAvailable;
  bool? _phoneAvailable;
  Timer? _emailDebounce;
  Timer? _phoneDebounce;

  List<CountryData> _countries = [];
  CountryData? _selectedCountry;
  bool _countriesLoading = true;

  final _roles = {
    'teacher': 'معلم',
    'parent': 'ولي أمر',
    'student': 'طالب',
    'admin': 'مدير مدرسة',
  };

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final data = await SupabaseConfig.client
          .from('supported_countries')
          .select('country_name_ar, country_code, dial_code, phone_digits, flag_emoji')
          .eq('is_active', true)
          .order('country_name_ar');
      final list = (data as List).map((c) => CountryData(
        nameAr: c['country_name_ar'] ?? '',
        code: c['country_code'] ?? '',
        dialCode: c['dial_code'] ?? '',
        phoneDigits: c['phone_digits'] ?? 9,
        flag: c['flag_emoji'] ?? '',
      )).toList();
      if (mounted) setState(() {
        _countries = list;
        _selectedCountry = list.firstWhere(
          (c) => c.code == 'SD', orElse: () => list.first);
        _countriesLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _countriesLoading = false);
    }
  }

  @override
  void dispose() {
    _emailDebounce?.cancel();
    _phoneDebounce?.cancel();
    for (final c in [_firstNameCtrl, _fatherNameCtrl, _grandfatherCtrl,
      _familyNameCtrl, _emailCtrl, _passCtrl, _phoneCtrl,
      _parentPhoneCtrl, _schoolCodeCtrl]) { c.dispose(); }
    super.dispose();
  }

  String get _fullName => [
    _firstNameCtrl.text.trim(), _fatherNameCtrl.text.trim(),
    _grandfatherCtrl.text.trim(), _familyNameCtrl.text.trim(),
  ].where((p) => p.isNotEmpty).join(' ');

  void _onEmailChanged(String value) {
    _emailDebounce?.cancel();
    if (AppValidators.email(value) != null) {
      setState(() => _emailAvailable = null);
      return;
    }
    _emailDebounce = Timer(const Duration(milliseconds: 800), () async {
      final ok = await ref.read(authServiceProvider).isEmailAvailable(value);
      if (mounted) setState(() => _emailAvailable = ok);
    });
  }

  void _onPhoneChanged(String value) {
    _phoneDebounce?.cancel();
    if (value.length < 7) { setState(() => _phoneAvailable = null); return; }
    _phoneDebounce = Timer(const Duration(milliseconds: 800), () async {
      final full = '${_selectedCountry?.dialCode ?? ""}$value';
      final ok = await ref.read(authServiceProvider).isPhoneAvailable(full);
      if (mounted) setState(() => _phoneAvailable = ok);
    });
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_emailAvailable == false) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('البريد الإلكتروني مسجل بالفعل'),
        backgroundColor: AppColors.error));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final fullPhone = _phoneCtrl.text.isNotEmpty
          ? '${_selectedCountry?.dialCode ?? ""}${_phoneCtrl.text.trim()}' : null;
      final fullParent = _parentPhoneCtrl.text.isNotEmpty
          ? '${_selectedCountry?.dialCode ?? ""}${_parentPhoneCtrl.text.trim()}' : null;

      final result = await ref.read(authServiceProvider).signUp(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        fullName: _fullName,
        role: _selectedRole,
        schoolCode: _schoolCodeCtrl.text.trim(),
        phone: fullPhone,
        parentPhone: fullParent,
        dialCode: _selectedCountry?.dialCode,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            'تم إرسال طلبك إلى ${result["school_name"]} — في انتظار موافقة المدير ✓'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 4)));
        context.go('/auth/login');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().replaceAll('Exception: ', '')),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 5)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('إنشاء حساب جديد', style: AppFonts.heading3),
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.go('/auth/login'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: FadeInUp(child: Form(key: _formKey, child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            _sec('الدور في المدرسة'),
            DropdownButtonFormField<String>(
              initialValue: _selectedRole,
              decoration: _dec('الدور', Icons.badge_outlined),
              items: _roles.entries.map((e) => DropdownMenuItem(
                value: e.key,
                child: Text(e.value, style: AppFonts.body))).toList(),
              onChanged: (v) => setState(() => _selectedRole = v!)),
            const SizedBox(height: 16),

            _sec('الاسم الكامل'),
            Row(children: [
              Expanded(child: _nameF(_firstNameCtrl, 'الاسم الأول *', TextInputAction.next)),
              const SizedBox(width: 8),
              Expanded(child: _nameF(_fatherNameCtrl, 'اسم الأب *', TextInputAction.next)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _nameF(_grandfatherCtrl, 'اسم الجد', TextInputAction.next, req: false)),
              const SizedBox(width: 8),
              Expanded(child: _nameF(_familyNameCtrl, 'العائلة *', TextInputAction.next)),
            ]),
            const SizedBox(height: 16),

            _sec('البريد الإلكتروني'),
            TextFormField(
              controller: _emailCtrl,
              validator: AppValidators.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              onChanged: _onEmailChanged,
              decoration: _dec('البريد الإلكتروني *', Icons.email_outlined,
                suffix: _statusIcon(_emailAvailable))),
            if (_emailAvailable == false)
              _msg('هذا البريد مسجل بالفعل — استخدم بريداً آخر', AppColors.error),
            if (_emailAvailable == true)
              _msg('البريد متاح ✓', AppColors.success),
            const SizedBox(height: 12),

            _sec('رقم الهاتف'),
            _phoneRow(_phoneCtrl,
              label: _selectedRole == 'student' ? 'رقم الطالب (اختياري)' : 'رقم الهاتف *',
              required: _selectedRole != 'student',
              onChanged: _onPhoneChanged,
              avail: _phoneAvailable),
            if (_phoneAvailable == false)
              _msg('رقم الهاتف مسجل بالفعل', AppColors.error),
            if (_phoneAvailable == true)
              _msg('الرقم متاح ✓', AppColors.success),

            if (_selectedRole == 'student') ...[
              const SizedBox(height: 10),
              _phoneRow(_parentPhoneCtrl,
                label: 'رقم هاتف ولي الأمر *', required: true),
            ],
            const SizedBox(height: 16),

            _sec('كلمة المرور (8 خانات على الأقل، تتطلب رقمًا ورمزًا وحرفًا كبيرًا واحدًا على الأقل)'),
            TextFormField(
              controller: _passCtrl,
              validator: AppValidators.password,
              obscureText: _obscurePass,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              decoration: _dec('كلمة المرور *', Icons.lock_outline,
                counter: '',
                suffix: IconButton(
                  icon: Icon(_obscurePass
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscurePass = !_obscurePass)))),
            const SizedBox(height: 16),

            _sec('كود المدرسة (6 خانات)'),
            Text('احصل على الكود من مدير مدرستك',
              style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _schoolCodeCtrl,
              validator: AppValidators.schoolCode,
              textCapitalization: TextCapitalization.characters,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              maxLength: 6,
              decoration: _dec('كود المدرسة *', Icons.vpn_key_outlined)),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.3))),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.info, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'سيتم مراجعة طلبك من مدير المدرسة قبل تفعيل حسابك.',
                  style: AppFonts.caption.copyWith(color: AppColors.info))),
              ])),
            const SizedBox(height: 24),

            EarthyButton(label: 'إرسال طلب الانضمام', onPressed: _signup,
              isLoading: _isLoading, color: AppColors.adminPrimary,
              icon: Icons.send_rounded),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go('/auth/login'),
              child: Text('لديّ حساب بالفعل — تسجيل الدخول',
                style: AppFonts.body.copyWith(color: AppColors.adminPrimary))),
            const SizedBox(height: 20),
          ],
        ))),
      ),
    );
  }

  Widget _phoneRow(TextEditingController ctrl, {
    required String label, required bool required,
    void Function(String)? onChanged, bool? avail,
  }) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14)),
        child: _countriesLoading
          ? const Padding(padding: EdgeInsets.all(14),
              child: SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2)))
          : DropdownButtonHideUnderline(child: DropdownButton<CountryData>(
              value: _selectedCountry,
              onChanged: (c) { if (c != null) setState(() => _selectedCountry = c); },
              items: _countries.map((c) => DropdownMenuItem(
                value: c,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('${c.flag} ${c.dialCode}',
                    style: AppFonts.body.copyWith(fontSize: 13))))).toList())),
      ),
      const SizedBox(width: 8),
      Expanded(child: TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        textInputAction: TextInputAction.next,
        maxLength: _selectedCountry?.phoneDigits ?? 10,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(_selectedCountry?.phoneDigits ?? 10),
        ],
        onChanged: onChanged,
        validator: required
          ? (v) {
              if (v == null || v.trim().isEmpty) return 'مطلوب';
              final digits = _selectedCountry?.phoneDigits ?? 9;
              if (v.length < digits) return '$digits خانات مطلوبة';
              return null;
            }
          : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppFonts.caption.copyWith(color: AppColors.textSecondary),
          counterText: '',
          suffixIcon: _statusIcon(avail),
          filled: true, fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.adminPrimary, width: 1.5)),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error, width: 2))),
      )),
    ]);
  }

  Widget? _statusIcon(bool? avail) {
    if (avail == null) return null;
    return Icon(
      avail ? Icons.check_circle_rounded : Icons.cancel_rounded,
      color: avail ? AppColors.success : AppColors.error, size: 20);
  }

  Widget _msg(String text, Color color) => Padding(
    padding: const EdgeInsets.only(top: 4, right: 12, bottom: 2),
    child: Text(text, style: AppFonts.caption.copyWith(color: color)));

  Widget _sec(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(t, style: AppFonts.tajawal(
      size: 13, weight: FontWeight.w600, color: AppColors.adminPrimary)));

  Widget _nameF(TextEditingController c, String label, TextInputAction action,
      {bool req = true}) {
    return TextFormField(
      controller: c,
      validator: req ? (v) => AppValidators.name(v, label.replaceAll(' *', '')) : null,
      textCapitalization: TextCapitalization.words,
      textInputAction: action,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppFonts.caption.copyWith(color: AppColors.textSecondary),
        prefixIcon: const Icon(Icons.person_outline, size: 18, color: AppColors.adminPrimary),
        filled: true, fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.adminPrimary, width: 1.5)),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5))));
  }

  InputDecoration _dec(String label, IconData icon,
      {Widget? suffix, String? counter}) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppFonts.body.copyWith(color: AppColors.textSecondary),
      prefixIcon: Icon(icon, color: AppColors.adminPrimary, size: 20),
      suffixIcon: suffix,
      counterText: counter,
      filled: true, fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.adminPrimary, width: 1.5)),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 2)));
  }
}

// =====================================================
// شاشة استعادة كلمة المرور
// =====================================================
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotState();
}

class _ForgotState extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _reset() async {
    final err = AppValidators.email(_emailCtrl.text);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.error));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).resetPassword(_emailCtrl.text.trim());
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().replaceAll('Exception: ', '')),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 5)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('استعادة كلمة المرور', style: AppFonts.heading3),
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.go('/auth/login'))),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: _sent ? _success() : _form()));
  }

  Widget _success() => Column(children: [
    const SizedBox(height: 60),
    const Icon(Icons.mark_email_read_outlined, size: 72, color: AppColors.success),
    const SizedBox(height: 20),
    Text('تم الإرسال!', style: AppFonts.heading2),
    const SizedBox(height: 10),
    Text('تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.',
      style: AppFonts.body.copyWith(color: AppColors.textSecondary, height: 1.6),
      textAlign: TextAlign.center),
    const SizedBox(height: 28),
    EarthyButton(label: 'العودة لتسجيل الدخول',
      onPressed: () => context.go('/auth/login'), color: AppColors.adminPrimary),
  ]);

  Widget _form() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const SizedBox(height: 40),
    const Icon(Icons.lock_reset_rounded, size: 56, color: AppColors.adminPrimary),
    const SizedBox(height: 20),
    Text('أدخل بريدك الإلكتروني المسجل\nوسنرسل رابط إعادة التعيين',
      style: AppFonts.body.copyWith(color: AppColors.textSecondary, height: 1.6),
      textAlign: TextAlign.center),
    const SizedBox(height: 28),
    TextFormField(
      controller: _emailCtrl,
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _reset(),
      decoration: InputDecoration(
        labelText: 'البريد الإلكتروني',
        prefixIcon: const Icon(Icons.email_outlined, color: AppColors.adminPrimary),
        filled: true, fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.adminPrimary, width: 1.5)))),
    const SizedBox(height: 24),
    EarthyButton(label: 'إرسال رابط الاستعادة', onPressed: _reset,
      isLoading: _isLoading, color: AppColors.adminPrimary, icon: Icons.send_rounded),
  ]);
}
