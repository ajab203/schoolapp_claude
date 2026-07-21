import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class TeacherGradesScreen extends ConsumerStatefulWidget {
  const TeacherGradesScreen({super.key});
  @override
  ConsumerState<TeacherGradesScreen> createState() => _TeacherGradesState();
}

class _TeacherGradesState extends ConsumerState<TeacherGradesScreen> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _subjects  = [];
  List<Map<String, dynamic>> _students  = [];
  List<Map<String, dynamic>> _grades    = [];

  String? _selectedSubjectId;
  String _selectedTerm = 'الفصل الأول';
  String _selectedType = 'written';
  bool _isLoading = true;
  bool _isSaving  = false;

  final _terms  = ['الفصل الأول', 'الفصل الثاني', 'الفصل الثالث'];
  final _typeNames = {
    'oral':          'شفهي',
    'written':       'تحريري',
    'project':       'مشروع',
    'participation': 'مشاركة',
    'final':         'نهائي',
  };

  // درجات مؤقتة: studentId -> score
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) c.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      _profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (_profile == null) return;

      // جلب المواد الخاصة بالمعلم
      final subs = await SupabaseConfig.client
          .from('subjects')
          .select('id, name, class_id')
          .eq('teacher_id', _profile!['id']);

      setState(() {
        _subjects = List<Map<String, dynamic>>.from(subs);
        if (_subjects.isNotEmpty && _selectedSubjectId == null) {
          _selectedSubjectId = _subjects.first['id'];
        }
        _isLoading = false;
      });

      if (_selectedSubjectId != null) await _loadStudentsAndGrades();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStudentsAndGrades() async {
    if (_selectedSubjectId == null) return;
    setState(() => _isLoading = true);
    try {
      final subject = _subjects.firstWhere((s) => s['id'] == _selectedSubjectId);
      final classId = subject['class_id'];

      // جلب الطلاب
      final studs = await SupabaseConfig.client
          .from('students')
          .select('id, full_name, student_number')
          .eq('school_id', _profile!['school_id'])
          .eq('class_id', classId)
          .eq('is_active', true)
          .order('full_name');

      // جلب الدرجات الموجودة لهذا الفصل والنوع
      final existingGrades = await SupabaseConfig.client
          .from('grades')
          .select()
          .eq('subject_id', _selectedSubjectId!)
          .eq('term', _selectedTerm)
          .eq('grade_type', _selectedType)
          .eq('teacher_id', _profile!['id']);

      final gradeMap = <String, dynamic>{};
      for (final g in (existingGrades as List)) {
        gradeMap[g['student_id']] = g;
      }

      // تهيئة controllers
      for (final c in _controllers.values) c.dispose();
      _controllers.clear();

      final students = List<Map<String, dynamic>>.from(studs);
      for (final s in students) {
        final sid = s['id'];
        final existing = gradeMap[sid];
        _controllers[sid] = TextEditingController(
          text: existing != null ? existing['score'].toString() : '');
      }

      setState(() {
        _students = students;
        _grades   = List<Map<String, dynamic>>.from(existingGrades);
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveGrades() async {
    setState(() => _isSaving = true);
    int saved = 0, errors = 0;

    for (final student in _students) {
      final sid  = student['id'] as String;
      final ctrl = _controllers[sid];
      final text = ctrl?.text.trim() ?? '';
      if (text.isEmpty) continue;

      final score = double.tryParse(text);
      if (score == null || score < 0 || score > 100) {
        errors++;
        continue;
      }

      try {
        await SupabaseConfig.client.from('grades').upsert({
          'student_id':   sid,
          'subject_id':   _selectedSubjectId,
          'teacher_id':   _profile!['id'],
          'school_id':    _profile!['school_id'],
          'term':         _selectedTerm,
          'academic_year':'2025-2026',
          'grade_type':   _selectedType,
          'score':        score,
          'max_score':    100,
        }, onConflict: 'student_id,subject_id,term,grade_type,academic_year');
        saved++;
      } catch (_) {
        errors++;
      }
    }

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(errors == 0
          ? '✅ تم حفظ $saved درجة بنجاح'
          : '⚠️ تم حفظ $saved وفشل $errors'),
        backgroundColor: errors == 0 ? AppColors.success : AppColors.warning,
        duration: const Duration(seconds: 3)));
      await _loadStudentsAndGrades();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.teacherPrimary,
        title: Text('إدخال الدرجات',
          style: AppFonts.heading3.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!_isLoading && _students.isNotEmpty)
            TextButton.icon(
              onPressed: _isSaving ? null : _saveGrades,
              icon: _isSaving
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_rounded, color: Colors.white, size: 20),
              label: Text('حفظ', style: AppFonts.button.copyWith(color: Colors.white)),
            ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.teacherPrimary))
        : Column(children: [
            _buildFilters(),
            Expanded(child: _students.isEmpty
              ? _buildEmpty()
              : _buildGradesList()),
          ]),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(children: [
        // المادة
        if (_subjects.isNotEmpty) DropdownButtonFormField<String>(
          value: _selectedSubjectId,
          decoration: _dec('المادة', Icons.book_outlined),
          items: _subjects.map((s) => DropdownMenuItem(
            value: s['id'] as String,
            child: Text(s['name'] ?? '', style: AppFonts.body))).toList(),
          onChanged: (v) {
            setState(() => _selectedSubjectId = v);
            _loadStudentsAndGrades();
          },
        ),
        if (_subjects.isEmpty)
          Text('لا توجد مواد مرتبطة بك',
            style: AppFonts.body.copyWith(color: AppColors.textSecondary)),

        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: DropdownButtonFormField<String>(
            value: _selectedTerm,
            decoration: _dec('الفصل', Icons.calendar_today_outlined),
            items: _terms.map((t) => DropdownMenuItem(
              value: t, child: Text(t, style: AppFonts.bodySmall))).toList(),
            onChanged: (v) {
              setState(() => _selectedTerm = v!);
              _loadStudentsAndGrades();
            },
          )),
          const SizedBox(width: 10),
          Expanded(child: DropdownButtonFormField<String>(
            value: _selectedType,
            decoration: _dec('النوع', Icons.grade_outlined),
            items: _typeNames.entries.map((e) => DropdownMenuItem(
              value: e.key, child: Text(e.value, style: AppFonts.bodySmall))).toList(),
            onChanged: (v) {
              setState(() => _selectedType = v!);
              _loadStudentsAndGrades();
            },
          )),
        ]),
      ]),
    );
  }

  Widget _buildGradesList() {
    return Column(children: [
      // رأس الجدول
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: AppColors.teacherPrimary.withValues(alpha: 0.08),
        child: Row(children: [
          Expanded(flex: 3, child: Text('اسم الطالب',
            style: AppFonts.tajawal(size: 13, weight: FontWeight.w600,
              color: AppColors.teacherPrimary))),
          SizedBox(width: 90, child: Center(child: Text('الدرجة / 100',
            style: AppFonts.tajawal(size: 13, weight: FontWeight.w600,
              color: AppColors.teacherPrimary)))),
          const SizedBox(width: 50),
        ]),
      ),

      // قائمة الطلاب
      Expanded(child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: _students.length,
        itemBuilder: (ctx, i) {
          final s   = _students[i];
          final sid = s['id'] as String;
          final ctrl = _controllers[sid]!;
          return FadeInUp(
            delay: Duration(milliseconds: i * 40),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(
                  color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))]),
              child: Row(children: [
                // رقم + اسم
                Expanded(flex: 3, child: Row(children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.teacherLight,
                    child: Text('${i + 1}',
                      style: AppFonts.tajawal(size: 12, color: AppColors.teacherPrimary))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s['full_name'] ?? '',
                    style: AppFonts.body, overflow: TextOverflow.ellipsis)),
                ])),

                // حقل الدرجة
                SizedBox(width: 90, child: TextField(
                  controller: ctrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}\.?\d{0,1}')),
                  ],
                  style: AppFonts.tajawal(size: 16, weight: FontWeight.bold,
                    color: _getScoreColor(ctrl.text)),
                  decoration: InputDecoration(
                    hintText: '—',
                    hintStyle: AppFonts.body.copyWith(color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.teacherPrimary, width: 1.5))),
                  onChanged: (_) => setState(() {}),
                )),

                // مؤشر الدرجة
                const SizedBox(width: 8),
                SizedBox(width: 32, child: Center(
                  child: _gradeIndicator(ctrl.text))),
              ]),
            ),
          );
        },
      )),

      // شريط الإحصائيات
      _buildStatsBar(),
    ]);
  }

  Widget _buildStatsBar() {
    final scores = _students
      .map((s) => double.tryParse(_controllers[s['id']]?.text ?? '') ?? -1)
      .where((v) => v >= 0).toList();

    if (scores.isEmpty) return const SizedBox.shrink();

    final avg = scores.reduce((a, b) => a + b) / scores.length;
    final max = scores.reduce((a, b) => a > b ? a : b);
    final min = scores.reduce((a, b) => a < b ? a : b);
    final entered = scores.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.teacherPrimary.withValues(alpha: 0.05),
        border: Border(top: BorderSide(
          color: AppColors.teacherPrimary.withValues(alpha: 0.2)))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('مُدخَل', '$entered/${_students.length}', AppColors.teacherPrimary),
          _stat('المتوسط', avg.toStringAsFixed(1), AppColors.adminSecondary),
          _stat('الأعلى', max.toStringAsFixed(1), AppColors.success),
          _stat('الأدنى', min.toStringAsFixed(1), AppColors.error),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) => Column(children: [
    Text(value, style: AppFonts.tajawal(
      size: 16, weight: FontWeight.bold, color: color)),
    Text(label, style: AppFonts.label.copyWith(color: AppColors.textSecondary)),
  ]);

  Widget _gradeIndicator(String text) {
    final score = double.tryParse(text);
    if (score == null) return const SizedBox.shrink();
    final color = _getScoreColor(text);
    final letter = score >= 90 ? 'A'
        : score >= 80 ? 'B'
        : score >= 70 ? 'C'
        : score >= 60 ? 'D' : 'F';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6)),
      child: Text(letter,
        style: AppFonts.tajawal(size: 11, weight: FontWeight.bold, color: color)));
  }

  Color _getScoreColor(String text) {
    final score = double.tryParse(text);
    if (score == null) return AppColors.textPrimary;
    if (score >= 90) return AppColors.success;
    if (score >= 70) return AppColors.adminSecondary;
    if (score >= 50) return AppColors.warning;
    return AppColors.error;
  }

  Widget _buildEmpty() => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.group_outlined, size: 64,
        color: AppColors.textSecondary.withValues(alpha: 0.4)),
      const SizedBox(height: 12),
      Text('لا يوجد طلاب في هذه المادة',
        style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 6),
      Text('تأكد من ربط الطلاب بالفصل الدراسي',
        style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
    ],
  ));

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: AppFonts.caption.copyWith(color: AppColors.textSecondary),
    prefixIcon: Icon(icon, color: AppColors.teacherPrimary, size: 18),
    filled: true, fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.teacherPrimary, width: 1.5)));
}
