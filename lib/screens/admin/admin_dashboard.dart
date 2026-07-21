import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});
  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  Map<String, dynamic>? _school;
  Map<String, dynamic>? _profile;
  int _pendingCount  = 0;
  int _studentsCount = 0;
  int _teachersCount = 0;
  bool _isLoading = true;
  bool get _isSuperAdmin => _profile?['role'] == 'super_admin';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (_profile == null) return;

      final schoolId = _profile!['school_id'];
      if (schoolId != null) {
        _school = await SupabaseConfig.client
            .from('schools').select().eq('id', schoolId).maybeSingle();
      }

      // ===== super_admin يرى كل المدارس، admin العادي يرى مدرسته فقط =====
      var studentsQuery = SupabaseConfig.client.from('profiles').select('id').eq('role', 'student');
      var teachersQuery = SupabaseConfig.client.from('profiles').select('id')
          .inFilter('role', ['teacher', 'class_teacher', 'subject_teacher']);
      var pendingQuery = SupabaseConfig.client.from('pending_registrations').select('id').eq('status', 'pending');

      if (!_isSuperAdmin) {
        if (schoolId == null) {
          if (mounted) setState(() => _isLoading = false);
          return;
        }
        studentsQuery = studentsQuery.eq('school_id', schoolId);
        teachersQuery = teachersQuery.eq('school_id', schoolId);
        pendingQuery = pendingQuery.eq('school_code', _school?['school_code'] ?? '__none__');
      }

      final students = await studentsQuery;
      final teachers = await teachersQuery;
      final pending = await pendingQuery;

      if (mounted) setState(() {
        _pendingCount  = (pending as List).length;
        _studentsCount = (students as List).length;
        _teachersCount = (teachers as List).length;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // ===== Drawer بدلاً من Sidebar ثابت — يعمل بأمان على أي حجم شاشة =====
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.adminPrimary,
        title: Text('لوحة التحكم',
            style: AppFonts.tajawal(size: 16, weight: FontWeight.bold, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.adminPrimary))
        : _buildBody(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.adminPrimary,
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(children: [
              const Icon(Icons.school_rounded, color: Colors.white, size: 44),
              const SizedBox(height: 8),
              Text('مدرستي', style: AppFonts.tajawal(
                size: 18, weight: FontWeight.bold, color: Colors.white)),
              Text(
                _isSuperAdmin ? '👑 أدمن النظام الكامل' : (_school?['name'] ?? 'لوحة الإدارة'),
                style: AppFonts.caption.copyWith(color: Colors.white60),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ]),
          ),
          const Divider(color: Colors.white24, height: 1),

          Expanded(child: ListView(children: [
            _drawerItem(Icons.dashboard_rounded, 'الرئيسية', () => Navigator.pop(context)),
            _drawerItem(Icons.people_rounded, 'الطلاب', () => Navigator.pop(context)),
            _drawerItem(Icons.cast_for_education_rounded, 'المعلمون', () => Navigator.pop(context)),
            _drawerItem(Icons.campaign_rounded, 'التعاميم', () => Navigator.pop(context)),
            _drawerItem(Icons.check_circle_outline_rounded, 'الموافقات', () {
              Navigator.pop(context);
              context.push('/admin/approvals').then((_) => _loadData());
            }, badge: _pendingCount),
            _drawerItem(Icons.bar_chart_rounded, 'التقارير', () => Navigator.pop(context)),
            _drawerItem(Icons.settings_rounded, 'الإعدادات', () => Navigator.pop(context)),
          ])),

          const Divider(color: Colors.white24, height: 1),

          // ===== زر الخروج — ثابت دائماً في الأسفل، لا يختفي مهما ضاقت الشاشة =====
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () async {
                  await ref.read(authServiceProvider).signOut();
                  if (mounted) context.go('/auth/login');
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 18),
                label: Text('تسجيل الخروج',
                    style: AppFonts.tajawal(size: 13, color: Colors.white70)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap, {int badge = 0}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(label,
          style: AppFonts.tajawal(size: 14, color: Colors.white70),
          overflow: TextOverflow.ellipsis),
      trailing: badge > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10)),
              child: Text('$badge', style: AppFonts.label.copyWith(color: Colors.white)),
            )
          : null,
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        FadeInDown(child: Text(
          _profile?['full_name'] ?? 'المدير',
          style: AppFonts.body.copyWith(color: AppColors.textSecondary),
          overflow: TextOverflow.ellipsis,
        )),
        const SizedBox(height: 16),

        if (_pendingCount > 0) FadeInDown(
          child: GestureDetector(
            onTap: () => context.push('/admin/approvals').then((_) => _loadData()),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.3))),
              child: Row(children: [
                const Icon(Icons.notification_important_rounded, color: AppColors.error, size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  '$_pendingCount طلب انضمام ينتظر موافقتك',
                  style: AppFonts.body.copyWith(color: AppColors.error),
                  overflow: TextOverflow.ellipsis)),
                const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.error, size: 14),
              ]),
            ),
          ),
        ),
        if (_pendingCount > 0) const SizedBox(height: 16),

        // ===== Wrap بدلاً من GridView الثابت — يتكيف مع أي عرض شاشة =====
        FadeInUp(child: LayoutBuilder(builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - 14) / 2;
          return Wrap(spacing: 14, runSpacing: 14, children: [
            SizedBox(width: cardWidth, child: _statCard('الطلاب', '$_studentsCount',
              Icons.people_rounded, AppColors.adminPrimary)),
            SizedBox(width: cardWidth, child: _statCard('المعلمون', '$_teachersCount',
              Icons.cast_for_education_rounded, AppColors.teacherPrimary)),
            SizedBox(width: cardWidth, child: _statCard('طلبات منتظرة', '$_pendingCount',
              Icons.hourglass_top_rounded,
              _pendingCount > 0 ? AppColors.error : AppColors.success)),
            SizedBox(width: cardWidth, child: _statCard('الحالة', 'نشطة',
              Icons.school_rounded, AppColors.adminSecondary)),
          ]);
        })),
        const SizedBox(height: 20),

        if (!_isSuperAdmin) FadeInUp(delay: const Duration(milliseconds: 200),
          child: GlassCard(
            backgroundColor: AppColors.adminPrimary.withValues(alpha: 0.05),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.adminSecondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.vpn_key_rounded, color: AppColors.adminSecondary, size: 22)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('كود المدرسة',
                  style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
                Text(_school?['school_code'] ?? '------',
                  style: AppFonts.playfair(size: 24, color: AppColors.adminPrimary),
                  overflow: TextOverflow.ellipsis),
              ])),
              IconButton(
                onPressed: () {
                  final code = _school?['school_code'] ?? '';
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('✅ تم نسخ الكود'), duration: Duration(seconds: 2)));
                },
                icon: const Icon(Icons.copy_rounded, color: AppColors.adminPrimary)),
            ]),
          ),
        ),
        const SizedBox(height: 16),

        FadeInUp(delay: const Duration(milliseconds: 300),
          child: ElevatedButton.icon(
            onPressed: () => context.push('/admin/approvals').then((_) => _loadData()),
            icon: const Icon(Icons.how_to_reg_rounded, color: Colors.white),
            label: Text('مراجعة طلبات الانضمام ($_pendingCount)',
              style: AppFonts.button.copyWith(color: Colors.white), overflow: TextOverflow.ellipsis),
            style: ElevatedButton.styleFrom(
              backgroundColor: _pendingCount > 0 ? AppColors.adminPrimary : AppColors.textSecondary,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          ),
        ),
        const SizedBox(height: 40),
      ]),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(value, style: AppFonts.playfair(size: 20, color: color), overflow: TextOverflow.ellipsis),
          Text(label, style: AppFonts.caption.copyWith(color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis),
        ]),
    );
  }
}
