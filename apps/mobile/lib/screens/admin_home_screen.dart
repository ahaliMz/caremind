import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../api_client.dart';
import '../auth_state.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';
import 'my_profile_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;
  String? _error;

  List<dynamic> _users = [];
  List<dynamic> _auditLogs = [];
  List<dynamic> _templates = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        ApiClient.get('/admin/users'),
        ApiClient.get('/admin/logs'),
        ApiClient.get('/admin/prompt-templates'),
      ]);

      if (results[0].statusCode == 200 &&
          results[1].statusCode == 200 &&
          results[2].statusCode == 200) {
        if (mounted) {
          final usersData = jsonDecode(results[0].body);
          final logsData = jsonDecode(results[1].body);
          final templatesData = jsonDecode(results[2].body);

          setState(() {
            _users = usersData is List
                ? usersData
                : (usersData is Map && usersData['users'] is List ? usersData['users'] : []);
            _auditLogs = logsData is List
                ? logsData
                : (logsData is Map && logsData['audit_logs'] is List ? logsData['audit_logs'] : []);
            _templates = templatesData is List
                ? templatesData
                : (templatesData is Map && templatesData['templates'] is List ? templatesData['templates'] : []);
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = context.t('ডাটা লোড করতে ব্যর্থ হয়েছে', 'Failed to load data');
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = context.t('সার্ভার সংযোগ ত্রুটি: $e', 'Server connection error: $e');
          _loading = false;
        });
      }
    }
  }

  Future<void> _toggleUserStatus(Map<String, dynamic> user) async {
    final bool currentStatus = user['is_active'] == 1 || user['is_active'] == true;
    final bool newStatus = !currentStatus;

    final res = await ApiClient.patch('/admin/users/${user['id']}/status', {
      'is_active': newStatus,
    });

    if (res.statusCode == 200 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              '${user['first_name']} এর অ্যাকাউন্ট ${newStatus ? 'সক্রিয়' : 'নিষ্ক্রিয়'} করা হয়েছে',
              "Account of ${user['first_name']} set to ${newStatus ? 'Active' : 'Inactive'}",
            ),
          ),
          backgroundColor: newStatus ? AppTheme.success : AppTheme.dangerSOS,
        ),
      );
      _fetchAllData();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('স্ট্যাটাস আপডেট ব্যর্থ হয়েছে: ${res.statusCode}', 'Error updating status: ${res.statusCode}'))),
      );
    }
  }

  void _editTemplateDialog(Map<String, dynamic> template) {
    final textCtrl = TextEditingController(text: template['template_text'] ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          context.t('${template['template_key']} এডিট করুন', 'Edit ${template['template_key']}'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${context.t("বর্ণনা:", "Description:")} ${template['description'] ?? ''}',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Template Text (Bounded Variables)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              context.t('বাতিল', 'Cancel'),
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await ApiClient.patch('/admin/prompt-templates/${template['id']}', {
                'template_text': textCtrl.text.trim(),
              });

              if (res.statusCode == 200 && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.t('টেম্পলেট সফলভাবে আপডেট করা হয়েছে', 'Template updated successfully'),
                    ),
                    backgroundColor: AppTheme.success,
                  ),
                );
                _fetchAllData();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: Text(context.t('আপডেট করুন', 'Update')),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'Elderly':
        return const Color(0xFFD97706);
      case 'Caregiver':
        return AppTheme.primary;
      case 'Admin':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF475569);
    }
  }

  void _confirmLogout(BuildContext context, AuthState auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.logout, color: Color(0xFFDC2626), size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              ctx.t('লগআউট নিশ্চিতকরণ', 'Confirm Logout'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          ctx.t(
            'আপনি কি নিশ্চিত যে আপনি CareMind অ্যাডমিন প্যানেল থেকে লগআউট করতে চান?',
            'Are you sure you want to log out from CareMind Admin panel?',
          ),
          style: const TextStyle(fontSize: 14, color: Color(0xFF475569)),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              ctx.t('বাতিল', 'Cancel'),
              style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            child: Text(
              ctx.t('লগআউট করুন', 'Log Out'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('কেয়ারমাইন্ড অ্যাডমিন', 'CareMind Admin'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Iconsax.refresh),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: _fetchAllData,
          ),
          IconButton(
            icon: const Icon(Iconsax.user, color: AppTheme.primary),
            tooltip: context.t('আমার প্রোফাইল', 'My Profile'),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          tabs: [
            Tab(icon: const Icon(Iconsax.people), text: context.t('ইউজার্স', 'Users')),
            Tab(icon: const Icon(Iconsax.security_safe), text: context.t('অডিট লগ', 'Audit Logs')),
            Tab(icon: const Icon(Iconsax.book), text: context.t('প্রম্পট টেম্পলেট', 'Prompt Templates')),
          ],
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.security_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 12),
                  const Text('CareMind', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(
                    context.isBn ? '${auth.user?['first_name'] ?? 'অ্যাডমিন'} - অ্যাডমিন' : '${auth.user?['first_name'] ?? 'Admin'} - Admin',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13.5),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Iconsax.people, color: AppTheme.primary),
              title: Text(context.t('ব্যবহারকারী ব্যবস্থাপনা', 'User Management')),
              onTap: () {
                Navigator.pop(context);
                _tabController.animateTo(0);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.security_safe, color: Color(0xFF0284C7)),
              title: Text(context.t('অডিট লগ', 'Audit Logs')),
              onTap: () {
                Navigator.pop(context);
                _tabController.animateTo(1);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.book, color: Color(0xFFD97706)),
              title: Text(context.t('প্রম্পট টেম্পলেট', 'Prompt Templates')),
              onTap: () {
                Navigator.pop(context);
                _tabController.animateTo(2);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.user, color: Color(0xFF4F46E5)),
              title: Text(context.t('আমার প্রোফাইল', 'My Profile')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              },
            ),
            const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Iconsax.logout, color: Color(0xFFDC2626), size: 18),
              ),
              title: Text(
                context.t('লগআউট', 'Log Out'),
                style: const TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                context.t('অ্যাডমিন সেশন থেকে প্রস্থান করুন', 'Sign out of admin session'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(context, auth);
              },
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Iconsax.warning_2, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchAllData,
                        child: Text(context.t('পুনরায় চেষ্টা করুন', 'Retry')),
                      ),
                    ],
                  ),
                )
              : SafeArea(
                  child: AppShell(
                    maxWidth: 780,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildUsersTab(),
                        _buildAuditLogsTab(),
                        _buildTemplatesTab(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildUsersTab() {
    final currentUserId = context.read<AuthState>().user?['id'];
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final u = _users[index];
        final isActive = u['is_active'] == 1 || u['is_active'] == true;
        final isSelf = currentUserId != null && u['id'] == currentUserId;
        final role = u['role'] ?? 'User';
        final roleColor = _getRoleColor(role);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: isActive ? roleColor.withValues(alpha: 0.12) : const Color(0xFFF1F5F9),
                child: Icon(
                  role == 'Admin'
                      ? Iconsax.security_user
                      : role == 'Caregiver'
                          ? Iconsax.profile_2user
                          : Iconsax.user,
                  color: isActive ? roleColor : const Color(0xFF94A3B8),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${u['first_name'] ?? ''} ${u['last_name'] ?? ''}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isActive ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                            decoration: isActive ? null : TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: roleColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            role,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: roleColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${u['email']}',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              if (isSelf)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(context.t('অ্যাডমিন নিজে', 'Admin Self'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
                )
              else
                Switch(
                  value: isActive,
                  activeThumbColor: AppTheme.primary,
                  onChanged: (_) => _toggleUserStatus(u),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAuditLogsTab() {
    if (_auditLogs.isEmpty) {
      return Center(
        child: Text(
          context.t('কোনো অডিট লগ রেকর্ড পাওয়া যায়নি।', 'No audit logs found.'),
          style: const TextStyle(color: Color(0xFF94A3B8)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _auditLogs.length,
      itemBuilder: (context, index) {
        final log = _auditLogs[index];
        final action = log['action'] ?? '';
        final date = log['created_at']?.toString().replaceFirst('T', ' ').substring(0, 19) ?? '';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Text(
                      action,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF0F172A)),
                    ),
                  ),
                  Text(date, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${context.t("অ্যাডমিন:", "Admin:")} ${log['admin_email'] ?? 'System'} • ${context.t("টার্গেট:", "Target:")} ${log['target_type']} #${log['target_id']}',
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
              ),
              if (log['details'] != null) ...[
                const SizedBox(height: 6),
                Text(
                  '${context.t("বিস্তারিত:", "Details:")} ${log['details'].toString()}',
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTemplatesTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _templates.length,
      itemBuilder: (context, index) {
        final t = _templates[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Iconsax.book, color: AppTheme.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        t['template_key'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Iconsax.edit, size: 20, color: AppTheme.primary),
                    tooltip: context.t('টেম্পলেট এডিট করুন', 'Edit Template'),
                    onPressed: () => _editTemplateDialog(t),
                  ),
                ],
              ),
              Text(
                t['description'] ?? '',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  t['template_text'] ?? '',
                  style: const TextStyle(fontSize: 13, fontFamily: 'monospace', color: Color(0xFF334155), height: 1.4),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
