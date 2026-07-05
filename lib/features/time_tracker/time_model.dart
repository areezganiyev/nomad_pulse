// lib/features/time_tracker/time_model.dart

import 'package:hive/hive.dart';

part 'time_model.g.dart';

@HiveType(typeId: 0)
class TimeModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String projectName;

  @HiveField(2)
  final String taskDescription;

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  final DateTime? endTime;

  @HiveField(5)
  final double hourlyRate;

  TimeModel({
    required this.id,
    required this.projectName,
    required this.taskDescription,
    required this.startTime,
    this.endTime,
    required this.hourlyRate,
  });

  // İşin ümumi müddətini hesablamaq üçün (Duration)
  Duration get duration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime);
  }

  // Bu işdən qazanılan ümumi məbləğ (Saat * Tarif)
  double get totalEarnings {
    if (endTime == null) return 0.0;
    final hours = duration.inMinutes / 60.0;
    return hours * hourlyRate;
  }
}
