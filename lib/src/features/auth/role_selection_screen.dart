import 'package:flutter/material.dart';
import '../../core/db_helper.dart';
import '../../core/models/user_model.dart';
import '../manager/manager_dashboard_screen.dart';
import '../worker/worker_home_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  List<UserModel> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final db = DBHelper.instance.db;
    final maps = await db.query('users', orderBy: 'id DESC');
    setState(() {
      _users = maps.map((e) => UserModel.fromMap(e)).toList();
      _loading = false;
    });
  }

  Future<void> _addUserDialog() async {
    final nameController = TextEditingController();
    String role = 'worker';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('افزودن کاربر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'نام',
              ),
            ),
            const SizedBox(height: 16),
            const Text('نقش:'),
            Row(
              children: [
                Radio<String>(
                  value: 'worker',
                  groupValue: role,
                  onChanged: (v) => setState(() => role = v!),
                ),
                const Text('کارمند'),
                const SizedBox(width: 16),
                Radio<String>(
                  value: 'manager',
                  groupValue: role,
                  onChanged: (v) => setState(() => role = v!),
                ),
                const Text('مدیر'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              final db = DBHelper.instance.db;
              final user = UserModel(name: nameController.text.trim(), role: role);
              final id = await db.insert('users', user.toMap());
              final created = user.copyWith(id: id);
              if (!mounted) return;
              Navigator.pop(ctx);
              _navigate(created);
            },
            child: const Text('ورود'),
          ),
        ],
      ),
    );

    await _loadUsers();
  }

  void _navigate(UserModel user) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => user.isManager
            ? ManagerDashboardScreen(currentUser: user)
            : WorkerHomeScreen(currentUser: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  children: [
                    const SizedBox(height: 40),
                    const Icon(Icons.task_alt, size: 80, color: Colors.white),
                    const SizedBox(height: 16),
                    const Text(
                      'مدیریت وظایف تیمی',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'انتخاب کاربر یا ساخت کاربر جدید',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 32),
                    Expanded(
                      child: Card(
                        margin: const EdgeInsets.all(16),
                        child: _users.isEmpty
                            ? const Center(
                                child: Text('هنوز کاربری ثبت نشده است.'),
                              )
                            : ListView.builder(
                                itemCount: _users.length,
                                itemBuilder: (ctx, i) {
                                  final u = _users[i];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text(u.name.characters.first),
                                    ),
                                    title: Text(u.name),
                                    subtitle: Text(
                                      u.isManager ? 'مدیر' : 'کارمند',
                                    ),
                                    onTap: () => _navigate(u),
                                  );
                                },
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1565C0),
                        ),
                        onPressed: _addUserDialog,
                        icon: const Icon(Icons.person_add),
                        label: const Text('افزودن کاربر جدید'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
