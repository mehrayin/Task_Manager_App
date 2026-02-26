import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/db_helper.dart';
import '../../core/models/task_model.dart';
import '../../core/models/user_model.dart';

class TaskFormScreen extends StatefulWidget {
  final UserModel currentUser;
  final List<UserModel> users;
  final TaskModel? existingTask;

  const TaskFormScreen({
    super.key,
    required this.currentUser,
    required this.users,
    this.existingTask,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  int? _assignedTo;
  TaskPriority _priority = TaskPriority.medium;
  String? _dueDate;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _assignedTo = t?.assignedTo;
    _priority = t?.priority ?? TaskPriority.medium;
    _dueDate = t?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      locale: const Locale('fa', 'IR'),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked.toIso8601String();
      });
    }
  }

  String _formatDate(String? date) {
    if (date == null) return 'انتخاب تاریخ';
    try {
      final d = DateTime.parse(date);
      return DateFormat('yyyy/MM/dd').format(d);
    } catch (_) {
      return 'انتخاب تاریخ';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final db = DBHelper.instance.db;

    final task = TaskModel(
      id: widget.existingTask?.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      assignedTo: _assignedTo,
      priority: _priority,
      status: widget.existingTask?.status ?? TaskStatus.pending,
      dueDate: _dueDate,
    );

    if (widget.existingTask == null) {
      await db.insert('tasks', task.toMap());
    } else {
      await db.update(
        'tasks',
        task.toMap(),
        where: 'id = ?',
        whereArgs: [task.id],
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingTask != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'ویرایش وظیفه' : 'افزودن وظیفه'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'عنوان وظیفه',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'عنوان را وارد کنید' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'توضیحات',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _assignedTo,
                decoration: const InputDecoration(
                  labelText: 'مسئول',
                ),
                items: widget.users
                    .map(
                      (u) => DropdownMenuItem<int>(
                        value: u.id,
                        child: Text('${u.name} (${u.isManager ? 'مدیر' : 'کارمند'})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _assignedTo = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TaskPriority>(
                value: _priority,
                decoration: const InputDecoration(
                  labelText: 'اولویت',
                ),
                items: TaskPriority.values
                    .map(
                      (p) => DropdownMenuItem<TaskPriority>(
                        value: p,
                        child: Text(
                          p == TaskPriority.low
                              ? 'کم'
                              : p == TaskPriority.medium
                                  ? 'متوسط'
                                  : 'زیاد',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _priority = v!),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تاریخ سررسید'),
                subtitle: Text(_formatDate(_dueDate)),
                trailing: IconButton(
                  icon: const Icon(Icons.date_range),
                  onPressed: _pickDate,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'ذخیره تغییرات' : 'ثبت وظیفه'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
