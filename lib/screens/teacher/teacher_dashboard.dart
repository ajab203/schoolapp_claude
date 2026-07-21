import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class TeacherDashboard extends ConsumerStatefulWidget {
  const TeacherDashboard({super.key});

  @override
  ConsumerState<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends ConsumerState<TeacherDashboard> {
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (_profile == null) return;

      final studentsResp = await SupabaseConfig.client
          .from('students')
          .select('id, full_name, photo_url, class_id')
          .eq('school_id', _profile!['school_id'])
          .eq('is_active', true)
          .limit(20);

      final assignmentsResp = await SupabaseConfig.client
          .from('assignments')
          .select()
          .eq('teacher_id', _profile!['id'])
          .order('due_date', ascending: true)
          .limit(10);

      if (mounted) {
        setState(() {
          _students = List<Map<String, dynamic>>.from(studentsResp);
          _assignments = List<Map<String, dynamic>>.from(assignmentsResp);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // ===== Drawer بدلاً من Sidebar ثابت العرض =====
      // يحل مشاكل الـ overflow على الشاشات الضيقة ويضمن ظهور زر الخروج دائماً
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.teacherPrimary,
        title: Text('لوحة المعلم',
            style: AppFonts.tajawal(size: 16, weight: FontWeight.bold, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.teacherPrimary))
          : _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAssignmentSheet,
        backgroundColor: AppColors.teacherPrimary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('واجب جديد',
            style: AppFonts.button.copyWith(color: Colors.white)),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.teacherPrimary,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white24,
                  child: Text(
                    (_profile?['full_name'] as String? ?? 'م').substring(0, 1),
                    style: AppFonts.tajawal(
                        size: 24, weight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _profile?['full_name'] ?? 'المعلم',
                  style: AppFonts.tajawal(
                      size: 14, weight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                Text('معلم',
                    style: AppFonts.tajawal(size: 12, color: Colors.white60)),
              ]),
            ),
            const Divider(color: Colors.white24, height: 1),

            // ===== عناصر التنقّل — قابلة للتمرير دائماً =====
            Expanded(
              child: ListView(
                children: [
                  _drawerItem(Icons.dashboard_rounded, 'الرئيسية', () => Navigator.pop(context)),
                  _drawerItem(Icons.people_rounded, 'الطلاب', () => Navigator.pop(context)),
                  _drawerItem(Icons.assignment_rounded, 'الواجبات', () => Navigator.pop(context)),
                  _drawerItem(Icons.grade_rounded, 'الدرجات', () {
                    Navigator.pop(context);
                    context.push('/teacher/grades');
                  }),
                  _drawerItem(Icons.schedule_rounded, 'الجدول', () => Navigator.pop(context)),
                  _drawerItem(Icons.settings_rounded, 'الإعدادات', () => Navigator.pop(context)),
                ],
              ),
            ),

            const Divider(color: Colors.white24, height: 1),

            // ===== زر الخروج — دائماً في أسفل الـ Drawer، لا يختفي أبداً =====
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
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(label,
          style: AppFonts.tajawal(size: 14, color: Colors.white70),
          overflow: TextOverflow.ellipsis),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FadeInDown(
          child: Text('مرحباً، ${_profile?['full_name'] ?? 'أستاذ'}',
              style: AppFonts.body.copyWith(color: AppColors.textSecondary),
              overflow: TextOverflow.ellipsis),
        ),

        const SizedBox(height: 20),

        // ===== إحصائيات — Wrap بدلاً من Row لتفادي الـ overflow على الشاشات الضيقة =====
        FadeInUp(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(width: cardWidth, child: _statCard('الطلاب', '${_students.length}',
                      Icons.people_rounded, AppColors.teacherPrimary)),
                  SizedBox(width: cardWidth, child: _statCard('الواجبات', '${_assignments.length}',
                      Icons.assignment_rounded, AppColors.adminSecondary)),
                  SizedBox(width: cardWidth, child: _statCard('الحضور', '—',
                      Icons.check_circle_outline, AppColors.success)),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        FadeInUp(
          delay: const Duration(milliseconds: 150),
          child: ElevatedButton.icon(
            onPressed: () => context.push('/teacher/grades'),
            icon: const Icon(Icons.grade_rounded, color: Colors.white),
            label: Text('إدخال الدرجات',
                style: AppFonts.button.copyWith(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.teacherPrimary,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),

        const SizedBox(height: 20),

        FadeInUp(
          delay: const Duration(milliseconds: 250),
          child: GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('تسجيل الحضور',
                        style: AppFonts.heading3.copyWith(color: AppColors.teacherPrimary),
                        overflow: TextOverflow.ellipsis),
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.qr_code_scanner_rounded,
                        size: 18, color: AppColors.teacherPrimary),
                    label: Text('QR',
                        style: AppFonts.bodySmall.copyWith(color: AppColors.teacherPrimary)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_students.isEmpty)
                Center(
                  child: Text('لا يوجد طلاب',
                      style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
                )
              else
                ..._students.take(5).map((s) => _attendanceRow(s)),
            ]),
          ),
        ),

        const SizedBox(height: 16),

        FadeInUp(
          delay: const Duration(milliseconds: 350),
          child: GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الواجبات النشطة',
                  style: AppFonts.heading3.copyWith(color: AppColors.teacherPrimary)),
              const SizedBox(height: 12),
              if (_assignments.isEmpty)
                Center(
                  child: Column(children: [
                    const Icon(Icons.assignment_outlined,
                        size: 40, color: AppColors.teacherSecondary),
                    const SizedBox(height: 8),
                    Text('لا توجد واجبات بعد',
                        style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
                  ]),
                )
              else
                ..._assignments.map((a) => _assignmentTile(a)),
            ]),
          ),
        ),

        const SizedBox(height: 80), // مساحة إضافية أسفل الصفحة كي لا يغطيها الـ FAB
      ]),
    );
  }

  Widget _attendanceRow(Map<String, dynamic> student) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.teacherLight,
          child: Text(
            (student['full_name'] as String? ?? '?').substring(0, 1),
            style: AppFonts.tajawal(size: 14, color: AppColors.teacherPrimary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(student['full_name'] ?? '',
              style: AppFonts.body, overflow: TextOverflow.ellipsis),
        ),
        _AttendanceChip(label: 'حاضر', color: AppColors.success),
        const SizedBox(width: 4),
        _AttendanceChip(label: 'غائب', color: AppColors.error),
      ]),
    );
  }

  Widget _assignmentTile(Map<String, dynamic> assignment) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.teacherLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.assignment_rounded,
            color: AppColors.teacherPrimary, size: 20),
      ),
      title: Text(assignment['title'] ?? '',
          style: AppFonts.body.copyWith(fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis),
      subtitle: Text(
        'الموعد: ${assignment['due_date']?.toString().substring(0, 10) ?? '—'}',
        style: AppFonts.caption.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_left_rounded, color: AppColors.textSecondary),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value, style: AppFonts.playfair(size: 18, color: color)),
        Text(label,
            style: AppFonts.caption.copyWith(color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis),
      ]),
    );
  }

  void _showAddAssignmentSheet() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text('إضافة واجب جديد',
              style: AppFonts.heading3.copyWith(color: AppColors.teacherPrimary)),
          const SizedBox(height: 20),
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(
              labelText: 'عنوان الواجب',
              prefixIcon: Icon(Icons.title_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'الوصف والتعليمات',
              prefixIcon: Icon(Icons.description_outlined),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () async {
              if (titleCtrl.text.isEmpty) return;
              try {
                await SupabaseConfig.client.from('assignments').insert({
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'teacher_id': _profile?['id'],
                  'school_id': _profile?['school_id'],
                  'due_date': DateTime.now().add(const Duration(days: 7)).toIso8601String(),
                  'is_published': true,
                });
                if (mounted) {
                  Navigator.pop(ctx);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إضافة الواجب بنجاح ✓'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('خطأ: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.teacherPrimary,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.check_rounded, color: Colors.white),
            label: Text('حفظ الواجب', style: AppFonts.button.copyWith(color: Colors.white)),
          ),
        ]),
      ),
    );
  }
}

class _AttendanceChip extends StatefulWidget {
  final String label;
  final Color color;
  const _AttendanceChip({required this.label, required this.color});

  @override
  State<_AttendanceChip> createState() => _AttendanceChipState();
}

class _AttendanceChipState extends State<_AttendanceChip> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _selected = !_selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _selected ? widget.color : widget.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          widget.label,
          style: AppFonts.label.copyWith(
            color: _selected ? Colors.white : widget.color,
          ),
        ),
      ),
    );
  }
}
