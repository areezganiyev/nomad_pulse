// lib/features/task_manager/task_model.dart

import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 1) // TimeModel 0 idi, bu 1 olmalıdır
class TaskModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String clientName;

  @HiveField(3)
  final String status; // 'todo', 'doing', 'done'

  @HiveField(4)
  final String priority; // 'Low', 'Medium', 'High'

  TaskModel({
    required this.id,
    required this.title,
    required this.clientName,
    required this.status,
    required this.priority,
  });
}
