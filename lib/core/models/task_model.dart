enum TaskStatus { todo, inProgress, done }

class Task {
  final String id;
  final String assignedToUserId;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;

  Task({
    required this.id,
    required this.assignedToUserId,
    required this.title,
    required this.description,
    required this.dueDate,
    this.status = TaskStatus.todo,
  });
}
