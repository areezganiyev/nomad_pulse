// lib/features/time_tracker/time_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'time_model.dart';

// --- Ekranın Vəziyyətləri (States) ---
abstract class TimeState {}

class TimeLoading extends TimeState {}

class TimeLoaded extends TimeState {
  final List<TimeModel> entries;
  final TimeModel? activeEntry; // Hal-hazırda işləyən canlı taymer

  TimeLoaded({required this.entries, this.activeEntry});
}

class TimeError extends TimeState {
  final String message;
  TimeError(this.message);
}

// --- İdarəetmə Mərkəzi (Cubit) ---
class TimeCubit extends Cubit<TimeState> {
  final _uuid = const Uuid();
  final String _boxName = 'time_entries_box';

  TimeCubit() : super(TimeLoading());

  // 1. Bazadakı bütün məlumatları oxuyuruq
  Future<void> loadEntries() async {
    try {
      final box = await Hive.openBox<TimeModel>(_boxName);
      final entries = box.values.toList();

      // Sonu qeyd olunmamış (hələ də işləyən) aktiv taymeri tapırıq
      final active = entries.cast<TimeModel?>().firstWhere(
        (e) => e?.endTime == null,
        orElse: () => null,
      );

      emit(TimeLoaded(entries: entries, activeEntry: active));
    } catch (e) {
      emit(TimeError("Məlumatlar yüklənərkən xəta baş verdi: ${e.toString()}"));
    }
  }

  // 2. Taymeri Başlatmaq
  Future<void> startTimer({
    required String projectName,
    required String taskDescription,
    required double hourlyRate,
  }) async {
    if (state is TimeLoaded) {
      final currentState = state as TimeLoaded;
      if (currentState.activeEntry != null)
        return; // Əgər aktiv taymer varsa, yenisini başlatma

      final newEntry = TimeModel(
        id: _uuid.v4(),
        projectName: projectName,
        taskDescription: taskDescription,
        startTime: DateTime.now(),
        hourlyRate: hourlyRate,
      );

      final box = await Hive.openBox<TimeModel>(_boxName);
      await box.put(newEntry.id, newEntry);
      await loadEntries(); // Ekranda yenilənməsi üçün təkrar yükləyirik
    }
  }

  // 3. Taymeri Dayandırmaq
  Future<void> stopTimer() async {
    if (state is TimeLoaded) {
      final currentState = state as TimeLoaded;
      final active = currentState.activeEntry;

      if (active != null) {
        final updatedEntry = TimeModel(
          id: active.id,
          projectName: active.projectName,
          taskDescription: active.taskDescription,
          startTime: active.startTime,
          endTime: DateTime.now(), // Bitmə vaxtını cari zaman edirik
          hourlyRate: active.hourlyRate,
        );

        final box = await Hive.openBox<TimeModel>(_boxName);
        await box.put(active.id, updatedEntry);
        await loadEntries();
      }
    }
  }

  // 4. Qeydi Silmək
  Future<void> deleteEntry(String id) async {
    try {
      final box = await Hive.openBox<TimeModel>(_boxName);
      await box.delete(id);
      await loadEntries();
    } catch (e) {
      emit(TimeError("Silinmə zamanı xəta baş verdi"));
    }
  }
}
