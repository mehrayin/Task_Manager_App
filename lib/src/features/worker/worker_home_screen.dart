import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/db_helper.dart';
import '../../core/models/task_model.dart';
import '../../core/models/user_model.dart';

class WorkerHomeScreen extends StatefulWidget {
  final UserModel currentUser;

  const WorkerHomeScreen({super.key, required this.currentUser});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  List<TaskModel> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final db = DBHelper.instance.db;
    final maps = await db.query(
      'tasks',
      where: 'assigned_to = ?',
      whereArgs: [widget.currentUser.id],
      orderBy: 'id DESC',
    );
    setState(() {
      _tasks = maps.map((e) => TaskModel.fromMap(e)).toList();
      _loading = false;
    });
  }

  Future<void> _changeStatus(TaskModel task, TaskStatus status) async {
    final db = DBHelper.instance.db;
    final updated = task.copyWith(status: status);
    await db.update(
      'tasks',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    await _loadTasks();
  }

  String _statusLabel(TaskStatus s) {
    switch (s) {
      case TaskStatus.pending:
        return 'در انتظار';
      case TaskStatus.inProgress:
        return 'در حال انجام';
      case TaskStatus.done:
        return 'انجام شده';
    }
  }

  Color _statusColor(TaskStatus s) {
    switch (s) {
      case TaskStatus.pending:
        return Colors.orange;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.done:
        return Colors.green;
    }
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return 'کم';
      case TaskPriority.medium:
        return 'متوسط';
      case TaskPriority.high:
        return 'زیاد';
    }
  }

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
    }
  }

  String _formatDate(String? date) {
    if (date == null) return '';
    try {
      final d = DateTime.parse(date);
      return DateFormat('yyyy/MM/dd').format(d);
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('وظایف من - ${widget.currentUser.name}'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTasks,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'لیست وظایف',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (_tasks.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('هیچ وظیفه‌ای برای شما ثبت نشده است.'),
                      ),
                    )
                  else
                    ..._tasks.map(
                      (t) => Card(
                        child: ListTile(
                          title: Text(t.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (t.description != null && t.description!.isNotEmpty)
                                Text(t.description!),
                              if (t.dueDate != null && t.dueDate!.isNotEmpty)
                                Text('سررسید: ${_formatDate(t.dueDate)}'),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Chip(
                                label: Text(_statusLabel(t.status)),
                                backgroundColor: _statusColor(t.status).withOpacity(0.1),
                                labelStyle: TextStyle(color: _statusColor(t.status)),
                              ),
                              const SizedBox(height: 4),
                              Chip(
                                label: Text(_priorityLabel(t.priority)),
                                backgroundColor: _priorityColor(t.priority).withOpacity(0.1),
                                labelStyle: TextStyle(color: _priorityColor(t.priority)),
                              ),
                            ],
                          ),
                          onTap: () async {
                            await showModalBottomSheet(
                              context: context,
                              builder: (ctx) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.play_arrow),
                                    title: const Text('در حال انجام'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      _changeStatus(t, TaskStatus.inProgress);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.check),
                                    title: const Text('انجام شده'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      _changeStatus(t, TaskStatus.done);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.pending),
                                    title: const Text('در انتظار'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      _changeStatus(t, TaskStatus.pending);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
