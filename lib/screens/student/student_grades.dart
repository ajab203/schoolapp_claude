import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class StudentGradesScreen extends ConsumerStatefulWidget {
  const StudentGradesScreen({super.key});
  @override
  ConsumerState<StudentGradesScreen> createState() => _StudentGradesState();
}

class _StudentGradesState extends ConsumerState<StudentGradesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _terms = ['الفصل الأول', 'الفصل الثاني', 'الفصل الثالث'];
  Map<String, List<Map<String, dynamic>>> _gradesByTerm = {};
  bool _isLoading = true;
  String? _studentId;

  final _typeNames = {
    'oral': 'شفهي', 'written': 'تحريري',
    'project': 'مشروع', 'participation': 'مشاركة', 'final': 'نهائي',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _terms.length, vsync: this);
    _loadGrades();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadGrades() async {
    setState(() => _isLoading = true);
    try {
      final profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (profile == null) return;

      // جلب student_id المرتبط بالـ profile
      final student = await SupabaseConfig.client
          .from('students')
          .select('id')
          .eq('profile_id', profile['id'])
          .maybeSingle();

      if (student == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      _studentId = student['id'];

      final data = await SupabaseConfig.client
          .from('grades')
          .select('*, subjects(name)')
          .eq('student_id', _studentId!)
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(data);
      final Map<String, List<Map<String, dynamic>>> byTerm = {};
      for (final term in _terms) {
        byTerm[term] = list.where((g) => g['term'] == term).toList();
      }
      if (mounted) setState(() { _gradesByTerm = byTerm; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.studentPrimary,
        title: Text('درجاتي', style: AppFonts.heading3.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: AppFonts.tajawal(size: 13, weight: FontWeight.w600),
          tabs: _terms.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.studentPrimary))
        : _studentId == null
          ? Center(child: Text('لم يتم ربط حسابك بملف طالب بعد',
              style: AppFonts.body.copyWith(color: AppColors.textSecondary)))
          : TabBarView(
              controller: _tabController,
              children: _terms.map((term) => _buildTermView(term)).toList(),
            ),
    );
  }

  Widget _buildTermView(String term) {
    final grades = _gradesByTerm[term] ?? [];
    if (grades.isEmpty) return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.grade_outlined, size: 56,
          color: AppColors.textSecondary.withValues(alpha: 0.4)),
        const SizedBox(height: 12),
        Text('لا توجد درجات لهذا الفصل بعد',
          style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
      ],
    ));

    final Map<String, List<Map<String, dynamic>>> bySubject = {};
    for (final g in grades) {
      final subName = (g['subjects'] as Map?)?['name'] ?? 'غير محدد';
      bySubject.putIfAbsent(subName, () => []).add(g);
    }

    final scores = grades.map((g) => (g['score'] as num).toDouble()).toList();
    final overallAvg = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a + b) / scores.length;

    return RefreshIndicator(
      onRefresh: _loadGrades,
      color: AppColors.studentPrimary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FadeInDown(child: _buildHeroCard(overallAvg, grades.length)),
          const SizedBox(height: 16),
          ...bySubject.entries.toList().asMap().entries.map((entry) =>
            FadeInUp(
              delay: Duration(milliseconds: entry.key * 80),
              child: _buildSubjectChart(entry.value.key, entry.value.value),
            )),
        ],
      ),
    );
  }

  Widget _buildHeroCard(double avg, int count) {
    final letter = avg >= 90 ? 'A' : avg >= 80 ? 'B'
        : avg >= 70 ? 'C' : avg >= 60 ? 'D' : 'F';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.studentPrimary, AppColors.studentSecondary],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24)),
      child: Column(children: [
        Text('🌟 معدلك العام', style: AppFonts.body.copyWith(color: Colors.white70)),
        const SizedBox(height: 8),
        Text('${avg.toStringAsFixed(1)}%',
          style: AppFonts.playfair(size: 44, color: Colors.white)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20)),
          child: Text('تقدير $letter',
            style: AppFonts.tajawal(size: 14, color: Colors.white))),
        const SizedBox(height: 12),
        Text('$count درجة مُسجَّلة', style: AppFonts.caption.copyWith(color: Colors.white70)),
      ]),
    );
  }

  Widget _buildSubjectChart(String subjectName, List<Map<String, dynamic>> grades) {
    final scores = grades.map((g) => (g['score'] as num).toDouble()).toList();
    final avg = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a + b) / scores.length;
    final color = avg >= 90 ? AppColors.success : avg >= 70 ? AppColors.studentPrimary
        : avg >= 50 ? AppColors.warning : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(
          color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(subjectName,
            style: AppFonts.body.copyWith(fontWeight: FontWeight.w600))),
          Text('${avg.toStringAsFixed(0)}%',
            style: AppFonts.tajawal(size: 16, weight: FontWeight.bold, color: color)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: avg / 100,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 8)),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: grades.map((g) {
          final score = (g['score'] as num).toDouble();
          final type  = _typeNames[g['grade_type']] ?? '';
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8)),
            child: Text('$type: ${score.toStringAsFixed(0)}',
              style: AppFonts.caption.copyWith(color: AppColors.textSecondary)));
        }).toList()),
      ]),
    );
  }
}
