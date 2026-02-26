enum TaskStatus { pending, inProgress, done }
enum TaskPriority { low, medium, high }

class TaskModel {
  final int? id;
  final String title;
  final String? description;
  final int? assignedTo;
  final TaskStatus status;
  final TaskPriority priority;
  final String? dueDate;

  TaskModel({
    this.id,
    required this.title,
    this.description,
    this.assignedTo,
    this.status = TaskStatus.pending,
    this.priority = TaskPriority.medium,
    this.dueDate,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      assignedTo: map['assigned_to'],
      status: TaskStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TaskStatus.pending,
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      dueDate: map['due_date'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'assigned_to': assignedTo,
      'status': status.name,
      'priority': priority.name,
      'due_date': dueDate,
    };
  }

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    int? assignedTo,
    TaskStatus? status,
    TaskPriority? priority,
    String? dueDate,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
