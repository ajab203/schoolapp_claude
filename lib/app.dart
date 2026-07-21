import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_fonts.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/pending_approval_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/admin_approval.dart';
import 'screens/teacher/teacher_dashboard.dart';
import 'screens/teacher/teacher_grades.dart';
import 'screens/parent/parent_dashboard.dart';
import 'screens/parent/parent_grades.dart';
import 'screens/student/student_dashboard.dart';
import 'screens/student/student_grades.dart';

class SchoolApp extends ConsumerWidget {
  const SchoolApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // ===== الاستماع لرابط استعادة كلمة المرور (Deep Link) =====
    // عندما يفتح المستخدم رابط "madrasati://reset-password" من بريده،
    // يكتشف Supabase ذلك تلقائياً ويُصدر هذا الحدث — فننتقل لشاشة التعيين
    ref.listen(passwordRecoveryEventProvider, (previous, next) {
      final isRecovery = next.value ?? false;
      if (isRecovery) {
        router.push('/reset-password');
      }
    });

    return MaterialApp.router(
      title: 'مدرستي',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: _buildTheme(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Tajawal',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.adminPrimary,
        brightness: Brightness.light),
      cardTheme: CardThemeData(
        elevation: 4.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppFonts.tajawal(size: 18, weight: FontWeight.bold)),
    );
  }
}

// ===== GoRouter =====
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) async {
      final isLoggedIn = authState.value != null;
      final loc = state.matchedLocation;
      final isPublic = loc == '/splash' || loc == '/onboarding' ||
          loc.startsWith('/auth');

      if (!isLoggedIn && !isPublic) return '/auth/login';
      if (isLoggedIn && loc == '/auth/login') return null;
      return null;
    },
    routes: [
      GoRoute(path: '/splash',
        builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding',
        builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/auth/login',
        builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/signup',
        builder: (_, __) => const SignupScreen()),
      GoRoute(path: '/auth/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/auth/pending',
        builder: (_, __) => const PendingApprovalScreen()),
      // ===== شاشة تعيين كلمة مرور جديدة — Deep Link =====
      GoRoute(path: '/reset-password',
        builder: (_, __) => const ResetPasswordScreen()),

      // ===== Admin =====
      GoRoute(path: '/admin',
        builder: (_, __) => const AdminDashboard()),
      GoRoute(path: '/admin/approvals',
        builder: (_, __) => const AdminApprovalScreen()),

      // ===== Teacher =====
      GoRoute(path: '/teacher',
        builder: (_, __) => const TeacherDashboard()),
      GoRoute(path: '/teacher/grades',
        builder: (_, __) => const TeacherGradesScreen()),

      // ===== Parent =====
      GoRoute(path: '/parent',
        builder: (_, __) => const ParentDashboard()),
      GoRoute(path: '/parent/grades/:studentId/:studentName',
        builder: (context, state) => ParentGradesScreen(
          studentId: state.pathParameters['studentId']!,
          studentName: Uri.decodeComponent(state.pathParameters['studentName']!),
        )),

      // ===== Student =====
      GoRoute(path: '/student',
        builder: (_, __) => const StudentDashboard()),
      GoRoute(path: '/student/grades',
        builder: (_, __) => const StudentGradesScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('صفحة غير موجودة: ${state.error}'))),
  );
});
