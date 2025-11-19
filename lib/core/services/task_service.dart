import 'package:solar_radian/core/models/task_model.dart';

class TaskService {
  final List<Task> _tasks = [];

  // Fetch tasks assigned to a user
  Future<List<Task>> fetchUserTasks(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _tasks.where((task) => task.assignedToUserId == userId).toList();
  }

  // Add a new task
  Future<void> addTask(Task task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _tasks.add(task);
  }

  // Update task status
  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = Task(
        id: _tasks[index].id,
        assignedToUserId: _tasks[index].assignedToUserId,
        title: _tasks[index].title,
        description: _tasks[index].description,
        dueDate: _tasks[index].dueDate,
        status: status,
      );
    }
  }
}
