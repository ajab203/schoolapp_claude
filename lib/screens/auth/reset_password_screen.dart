import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/earthy_button.dart';
import '../../providers/auth_provider.dart';

/// شاشة تعيين كلمة مرور جديدة
/// تُفتح تلقائياً عند الضغط على رابط الاسترداد القادم من البريد
/// (Deep Link: madrasati://reset-password)
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _done = false;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('كلمتا المرور غير متطابقتين'),
        backgroundColor: AppColors.error));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).updatePassword(_passCtrl.text);
      if (mounted) setState(() { _isLoading = false; _done = true; });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('حدث خطأ: ${e.toString().replaceAll('Exception: ', '')}\n'
            'قد تكون صلاحية الرابط انتهت — اطلب رابطاً جديداً'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _done ? _buildSuccess() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeInDown(
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded,
                size: 56, color: AppColors.success),
            ),
          ),
          const SizedBox(height: 28),
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Text('تم تغيير كلمة المرور بنجاح!',
              style: AppFonts.heading2.copyWith(color: AppColors.adminPrimary),
              textAlign: TextAlign.center),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: Text('يمكنك الآن تسجيل الدخول بكلمة المرور الجديدة',
              style: AppFonts.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center),
          ),
          const SizedBox(height: 32),
          FadeInUp(
            delay: const Duration(milliseconds: 500),
            child: EarthyButton(
              label: 'تسجيل الدخول',
              color: AppColors.adminPrimary,
              onPressed: () => context.go('/auth/login'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.lock_reset_rounded,
            size: 56, color: AppColors.adminPrimary),
          const SizedBox(height: 20),
          Text('تعيين كلمة مرور جديدة',
            style: AppFonts.heading2.copyWith(color: AppColors.adminPrimary),
            textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text('أدخل كلمة المرور الجديدة (6 خانات على الأقل)',
            style: AppFonts.body.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center),
          const SizedBox(height: 32),

          TextFormField(
            controller: _passCtrl,
            validator: AppValidators.password,
            obscureText: _obscurePass,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: 'كلمة المرور الجديدة',
              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.adminPrimary),
              suffixIcon: IconButton(
                icon: Icon(_obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscurePass = !_obscurePass)),
              filled: true, fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.adminPrimary, width: 1.5))),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _confirmCtrl,
            validator: (v) {
              if (v == null || v.isEmpty) return 'أعد كتابة كلمة المرور';
              return null;
            },
            obscureText: _obscureConfirm,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: 'تأكيد كلمة المرور',
              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.adminPrimary),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm)),
              filled: true, fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.adminPrimary, width: 1.5))),
          ),
          const SizedBox(height: 28),

          EarthyButton(
            label: 'تحديث كلمة المرور',
            onPressed: _updatePassword,
            isLoading: _isLoading,
            color: AppColors.adminPrimary,
            icon: Icons.check_rounded,
          ),
        ],
      ),
    );
  }
}
