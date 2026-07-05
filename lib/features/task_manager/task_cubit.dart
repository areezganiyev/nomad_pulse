// lib/features/task_manager/task_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:nomad_pulse/features/task_manager/task_model.dart';
import 'package:uuid/uuid.dart';

// --- Ekranın Vəziyyətləri (States) ---
abstract class TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  TaskLoaded(this.tasks);
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
}

// --- İdarəetmə Mərkəzi (Cubit) ---
class TaskCubit extends Cubit<TaskState> {
  final _uuid = const Uuid();
  final String _boxName = 'tasks_box';

  TaskCubit() : super(TaskLoading());

  // 1. Bütün tapşırıqları bazadan oxuyuruq
  Future<void> loadTasks() async {
    try {
      final box = await Hive.openBox<TaskModel>(_boxName);
      emit(TaskLoaded(box.values.toList()));
    } catch (e) {
      emit(TaskError("Tapşırıqlar yüklənərkən xəta: ${e.toString()}"));
    }
  }

  // 2. Yeni Tapşırıq Əlavə Edirik
  Future<void> addTask({
    required String title,
    required String clientName,
    required String priority,
  }) async {
    if (state is TaskLoaded) {
      final newTask = TaskModel(
        id: _uuid.v4(),
        title: title,
        clientName: clientName,
        status: 'todo', // Yeni tapşırıq həmişə 'todo' olaraq başlayır
        priority: priority,
      );

      final box = await Hive.openBox<TaskModel>(_boxName);
      await box.put(newTask.id, newTask);
      await loadTasks();
    }
  }

  // 3. Tapşırığın Statusunu Yeniləyirik (Todo -> Doing -> Done)
  Future<void> updateTaskStatus(String id, String newStatus) async {
    if (state is TaskLoaded) {
      final box = await Hive.openBox<TaskModel>(_boxName);
      final task = box.get(id);

      if (task != null) {
        final updatedTask = TaskModel(
          id: task.id,
          title: task.title,
          clientName: task.clientName,
          status: newStatus,
          priority: task.priority,
        );

        await box.put(id, updatedTask);
        await loadTasks();
      }
    }
  }

  // 4. Tapşırığı Silirik
  Future<void> deleteTask(String id) async {
    try {
      final box = await Hive.openBox<TaskModel>(_boxName);
      await box.delete(id);
      await loadTasks();
    } catch (e) {
      emit(TaskError("Tapşırıq silinərkən xəta baş verdi"));
    }
  }
}
