// lib/features/dashboard/dashboard_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../time_tracker/time_model.dart';

// --- Ekranın Vəziyyətləri (States) ---
abstract class DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final double totalEarnings;
  final double totalHours;
  final List<double>
  weeklyEarnings; // Son 7 günün qazanc siyahısı (Qrafik üçün)

  DashboardLoaded({
    required this.totalEarnings,
    required this.totalHours,
    required this.weeklyEarnings,
  });
}

// --- İdarəetmə Mərkəzi (Cubit) ---
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(DashboardLoading());

  Future<void> calculateAnalytics() async {
    try {
      final box = await Hive.openBox<TimeModel>('time_entries_box');
      final entries = box.values.toList();

      double totalEarnings = 0.0;
      double totalMinutes = 0.0;

      // Son 7 gün üçün boş qazanc siyahısı (Bazar ertəsi - Bazar)
      List<double> weekly = List.filled(7, 0.0);
      final now = DateTime.now();

      for (var entry in entries) {
        // Yalnız bitmiş işləri hesablayırıq
        if (entry.endTime != null) {
          totalEarnings += entry.totalEarnings;
          totalMinutes += entry.duration.inMinutes;

          // Əgər iş son 7 gün daxilində görülübsə, həftəlik qrafikə əlavə edirik
          final difference = now.difference(entry.endTime!).inDays;
          if (difference >= 0 && difference < 7) {
            // Həftənin gününə uyğun indeks tapırıq (0: Bazar ertəsi, ..., 6: Bazar)
            int weekdayIndex = entry.endTime!.weekday - 1;
            weekly[weekdayIndex] += entry.totalEarnings;
          }
        }
      }

      emit(
        DashboardLoaded(
          totalEarnings: totalEarnings,
          totalHours: totalMinutes / 60.0,
          weeklyEarnings: weekly,
        ),
      );
    } catch (e) {
      emit(
        DashboardLoaded(
          totalEarnings: 0,
          totalHours: 0,
          weeklyEarnings: List.filled(7, 0.0),
        ),
      );
    }
  }
}
