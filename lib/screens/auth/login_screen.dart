import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/earthy_button.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signInWithEmail(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      // الانتقال يتم تلقائياً عبر GoRouter redirect
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تسجيل الدخول: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // ===== الجانب الأيمن: ملهم بصرياً (Split Screen - UI-11) =====
          if (size.width > 600)
            Expanded(
              flex: 1,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.adminGradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school_rounded,
                        color: Colors.white, size: 80),
                    const SizedBox(height: 24),
                    Text('مدرستي',
                        style: AppFonts.tajawal(
                            size: 40,
                            weight: FontWeight.bold,
                            color: Colors.white)),
                    const SizedBox(height: 12),
                    Text('نظام إدارة المدارس الذكي',
                        style: AppFonts.tajawal(
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
              ),
            ),

          // ===== الجانب الأيسر: نموذج الدخول =====
          Expanded(
            flex: size.width > 600 ? 1 : 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: FadeInUp(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 60),

                      // عنوان
                      Text('تسجيل الدخول',
                          style: AppFonts.heading1
                              .copyWith(color: AppColors.adminPrimary),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text('مرحباً بك في مدرستي',
                          style: AppFonts.body
                              .copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center),

                      const SizedBox(height: 40),

                      // البريد الإلكتروني
                      TextFormField(
                        controller: _emailCtrl,
                        validator: AppValidators.email,
                        keyboardType: TextInputType.emailAddress,
                        textDirection: TextDirection.ltr,
                        decoration: _inputDecoration(
                          label: 'البريد الإلكتروني',
                          icon: Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // كلمة المرور
                      TextFormField(
                        controller: _passCtrl,
                        validator: AppValidators.password,
                        obscureText: _obscurePass,
                        textDirection: TextDirection.ltr,
                        decoration: _inputDecoration(
                          label: 'كلمة المرور',
                          icon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePass
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () =>
                                setState(() => _obscurePass = !_obscurePass),
                          ),
                        ),
                      ),

                      // نسيت كلمة المرور
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => context.go('/auth/forgot-password'),
                          child: Text('نسيت كلمة المرور؟',
                              style: AppFonts.bodySmall
                                  .copyWith(color: AppColors.adminPrimary)),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // زر الدخول
                      EarthyButton(
                        label: 'تسجيل الدخول',
                        onPressed: _login,
                        isLoading: _isLoading,
                        color: AppColors.adminPrimary,
                        icon: Icons.login_rounded,
                      ),

                      const SizedBox(height: 16),

                      // إنشاء حساب
                      EarthyButton(
                        label: 'إنشاء حساب جديد',
                        onPressed: () => context.go('/auth/signup'),
                        isOutlined: true,
                        color: AppColors.adminPrimary,
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppFonts.body.copyWith(color: AppColors.textSecondary),
      prefixIcon: Icon(icon, color: AppColors.adminPrimary),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            const BorderSide(color: AppColors.adminPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}

