import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class AdminApprovalScreen extends ConsumerStatefulWidget {
  const AdminApprovalScreen({super.key});
  @override
  ConsumerState<AdminApprovalScreen> createState() => _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends ConsumerState<AdminApprovalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _pending  = [];
  List<Map<String, dynamic>> _approved = [];
  List<Map<String, dynamic>> _rejected = [];
  List<Map<String, dynamic>> _orphans  = []; // حسابات بلا طلب انضمام
  bool _isLoading = true;
  Map<String, dynamic>? _mySchool;

  final _roleNames = {
    'teacher': 'معلم',
    'parent':  'ولي أمر',
    'student': 'طالب',
    'admin':   'مدير',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (profile != null && profile['school_id'] != null) {
        _mySchool = await SupabaseConfig.client
            .from('schools').select().eq('id', profile['school_id']).maybeSingle();
      }

      final all = await SupabaseConfig.client
          .from('pending_registrations')
          .select()
          .order('created_at', ascending: false);

      final orphans = await SupabaseConfig.client.rpc('get_orphan_users');

      final list = List<Map<String, dynamic>>.from(all);
      setState(() {
        _pending  = list.where((r) => r['status'] == 'pending').toList();
        _approved = list.where((r) => r['status'] == 'approved').toList();
        _rejected = list.where((r) => r['status'] == 'rejected').toList();
        _orphans  = List<Map<String, dynamic>>.from(orphans ?? []);
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _approve(String registrationId) async {
    final profile = await ref.read(authServiceProvider).getCurrentProfile();
    if (profile == null) return;

    _showConfirmDialog(
      title: 'موافقة على الطلب',
      message: 'هل تريد قبول هذا المستخدم في مدرستك؟',
      confirmLabel: 'موافقة',
      confirmColor: AppColors.success,
      onConfirm: () async {
        try {
          await SupabaseConfig.client.rpc('approve_registration', params: {
            'p_registration_id': registrationId,
            'p_admin_id': profile['id'],
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('✅ تمت الموافقة — سيتمكن المستخدم من الدخول الآن'),
              backgroundColor: AppColors.success));
            await _loadData();
          }
        } catch (e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('خطأ: $e'), backgroundColor: AppColors.error));
        }
      },
    );
  }

  Future<void> _reject(String registrationId) async {
    final profile = await ref.read(authServiceProvider).getCurrentProfile();
    if (profile == null) return;
    final reasonCtrl = TextEditingController();

    _showConfirmDialog(
      title: 'رفض الطلب',
      message: 'هل تريد رفض هذا الطلب؟',
      confirmLabel: 'رفض',
      confirmColor: AppColors.error,
      extraWidget: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
          controller: reasonCtrl,
          decoration: InputDecoration(
            hintText: 'سبب الرفض (اختياري)',
            hintStyle: AppFonts.caption.copyWith(color: AppColors.textSecondary),
            filled: true, fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
          maxLines: 2,
        ),
      ),
      onConfirm: () async {
        try {
          await SupabaseConfig.client.rpc('reject_registration', params: {
            'p_registration_id': registrationId,
            'p_admin_id': profile['id'],
            'p_reason': reasonCtrl.text.trim().isEmpty ? null : reasonCtrl.text.trim(),
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('تم رفض الطلب'),
              backgroundColor: AppColors.warning));
            await _loadData();
          }
        } catch (e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('خطأ: $e'), backgroundColor: AppColors.error));
        }
      },
    );
  }

  /// ربط حساب يتيم (أُنشئ من خارج التطبيق) بمدرستي مباشرة
  Future<void> _linkOrphan(String userId) async {
    final profile = await ref.read(authServiceProvider).getCurrentProfile();
    if (profile == null || _mySchool == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('لا يمكن الربط — لا توجد مدرسة مرتبطة بحسابك'),
        backgroundColor: AppColors.error));
      return;
    }

    String selectedRole = 'parent';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('ربط الحساب بمدرستك', style: AppFonts.heading3),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('اختر الدور الذي سيُمنح لهذا المستخدم في "${_mySchool!['name']}"',
              style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: selectedRole,
              decoration: InputDecoration(
                filled: true, fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
              items: _roleNames.entries.map((e) => DropdownMenuItem(
                value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setDialogState(() => selectedRole = v!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء', style: AppFonts.body.copyWith(color: AppColors.textSecondary))),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await SupabaseConfig.client.rpc('admin_link_orphan_user', params: {
                    'p_user_id': userId,
                    'p_school_id': _mySchool!['id'],
                    'p_role': selectedRole,
                    'p_admin_id': profile['id'],
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('✅ تم ربط الحساب بنجاح'),
                      backgroundColor: AppColors.success));
                    await _loadData();
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('خطأ: $e'), backgroundColor: AppColors.error));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text('ربط', style: AppFonts.button.copyWith(color: Colors.white))),
          ],
        ),
      ),
    );
  }

  void _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required VoidCallback onConfirm,
    Widget? extraWidget,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: AppFonts.heading3),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message, style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
          if (extraWidget != null) extraWidget,
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: AppFonts.body.copyWith(color: AppColors.textSecondary))),
          ElevatedButton(
            onPressed: () { Navigator.pop(ctx); onConfirm(); },
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text(confirmLabel, style: AppFonts.button.copyWith(color: Colors.white))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.adminPrimary,
        title: Text('طلبات الانضمام',
            style: AppFonts.heading3.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.adminSecondary,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: AppFonts.tajawal(size: 13, weight: FontWeight.w600),
          tabs: [
            Tab(text: 'منتظرة (${_pending.length})'),
            Tab(text: 'مقبولة (${_approved.length})'),
            Tab(text: 'مرفوضة (${_rejected.length})'),
            Tab(text: 'حسابات بلا طلب (${_orphans.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.adminPrimary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList(_pending,  showActions: true),
                _buildList(_approved, showActions: false),
                _buildList(_rejected, showActions: false),
                _buildOrphansList(),
              ],
            ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> items, {required bool showActions}) {
    if (items.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.inbox_rounded, size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.4)),
        const SizedBox(height: 12),
        Text('لا توجد طلبات', style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
      ]));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.adminPrimary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) => FadeInUp(
          delay: Duration(milliseconds: i * 60),
          child: _buildCard(items[i], showActions: showActions)),
      ),
    );
  }

  Widget _buildOrphansList() {
    if (_orphans.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.link_off_rounded, size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.4)),
        const SizedBox(height: 12),
        Text('لا توجد حسابات بحاجة لربط يدوي',
          style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
      ]));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.adminPrimary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.warning.withValues(alpha: 0.3))),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(
                'هذه حسابات أُنشئت من خارج التطبيق (مثلاً من لوحة Supabase مباشرة) ولم تمر بنموذج التسجيل، لذا لا يوجد لها كود مدرسة. يمكنك ربطها بمدرستك يدوياً هنا.',
                style: AppFonts.caption.copyWith(color: AppColors.warning))),
            ]),
          ),
          ..._orphans.asMap().entries.map((entry) => FadeInUp(
            delay: Duration(milliseconds: entry.key * 60),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(
                  color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 3))]),
              child: Row(children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.warning.withValues(alpha: 0.12),
                  child: const Icon(Icons.person_outline, color: AppColors.warning, size: 20)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.value['email'] ?? '', style: AppFonts.body.copyWith(fontWeight: FontWeight.w600)),
                  Text(entry.value['full_name'] ?? '—',
                    style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
                ])),
                ElevatedButton(
                  onPressed: () => _linkOrphan(entry.value['id']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: Text('ربط بمدرستي', style: AppFonts.caption.copyWith(color: Colors.white))),
              ]),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> reg, {required bool showActions}) {
    final status   = reg['status'] as String? ?? 'pending';
    final role     = reg['requested_role'] as String? ?? '';
    final name     = reg['full_name'] as String? ?? '—';
    final email    = reg['email'] as String? ?? '—';
    final phone    = reg['phone'] as String?;
    final code     = reg['school_code'] as String? ?? '—';
    final date     = reg['created_at'] as String? ?? '';
    final note     = reg['admin_note'] as String?;
    final id       = reg['id'] as String;

    final statusColor = status == 'approved' ? AppColors.success
        : status == 'rejected' ? AppColors.error
        : AppColors.warning;
    final statusLabel = status == 'approved' ? 'مقبول'
        : status == 'rejected' ? 'مرفوض'
        : 'منتظر';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 4))],
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.adminPrimary.withValues(alpha: 0.1),
              child: Text(name.isNotEmpty ? name[0] : '?',
                  style: AppFonts.tajawal(size: 18, weight: FontWeight.bold,
                      color: AppColors.adminPrimary)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: AppFonts.tajawal(size: 15, weight: FontWeight.bold)),
              Text(_roleNames[role] ?? role,
                  style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20)),
              child: Text(statusLabel,
                  style: AppFonts.caption.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
            ),
          ]),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _infoRow(Icons.email_outlined, email),
          if (phone != null && phone.isNotEmpty) _infoRow(Icons.phone_outlined, phone),
          _infoRow(Icons.vpn_key_outlined, 'كود: $code'),
          if (date.isNotEmpty)
            _infoRow(Icons.calendar_today_outlined,
                date.length >= 10 ? date.substring(0, 10) : date),
          if (note != null && note.isNotEmpty)
            _infoRow(Icons.note_outlined, 'ملاحظة: $note', color: AppColors.error),

          if (showActions) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () => _reject(id),
                icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.error),
                label: Text('رفض', style: AppFonts.button.copyWith(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 10)),
              )),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton.icon(
                onPressed: () => _approve(id),
                icon: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
                label: Text('موافقة', style: AppFonts.button.copyWith(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 10)),
              )),
            ]),
          ],
        ]),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Icon(icon, size: 15, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(child: Text(text,
            style: AppFonts.caption.copyWith(color: color ?? AppColors.textSecondary))),
      ]),
    );
  }
}
