// lib/features/time_tracker/time_tracker_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'time_cubit.dart';
import 'time_model.dart';

class TimeTrackerScreen extends StatefulWidget {
  const TimeTrackerScreen({super.key});

  @override
  State<TimeTrackerScreen> createState() => _TimeTrackerScreenState();
}

class _TimeTrackerScreenState extends State<TimeTrackerScreen> {
  final _projectController = TextEditingController();
  final _descController = TextEditingController();
  final _rateController = TextEditingController();

  Timer? _ticker;
  Duration _elapsedTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    context.read<TimeCubit>().loadEntries();
  }

  // Canlı saniyələrin ekranda artması üçün taymer funksiyası
  void _startTicker(DateTime startTime) {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedTime = DateTime.now().difference(startTime);
      });
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _projectController.dispose();
    _descController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NomadPulse • Time Tracker',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<TimeCubit, TimeState>(
        listener: (context, state) {
          if (state is TimeLoaded && state.activeEntry != null) {
            _startTicker(state.activeEntry!.startTime);
          } else {
            _ticker?.cancel();
            _elapsedTime = Duration.zero;
          }
        },
        builder: (context, state) {
          if (state is TimeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TimeError) {
            return Center(child: Text(state.message));
          } else if (state is TimeLoaded) {
            final isActive = state.activeEntry != null;

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- 1. AKTİV TAYMER VƏ GİRİŞ PANELİ ---
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          if (isActive) ...[
                            Text(
                              state.activeEntry!.projectName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatDuration(_elapsedTime),
                              style: const TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  context.read<TimeCubit>().stopTimer(),
                              icon: const Icon(Icons.stop),
                              label: const Text('Stop Tracking'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ] else ...[
                            TextField(
                              controller: _projectController,
                              decoration: const InputDecoration(
                                labelText: 'Project Name',
                              ),
                            ),
                            TextField(
                              controller: _descController,
                              decoration: const InputDecoration(
                                labelText: 'Task Description',
                              ),
                            ),
                            TextField(
                              controller: _rateController,
                              decoration: const InputDecoration(
                                labelText: 'Hourly Rate (\$)',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                if (_projectController.text.isNotEmpty &&
                                    _rateController.text.isNotEmpty) {
                                  context.read<TimeCubit>().startTimer(
                                    projectName: _projectController.text,
                                    taskDescription: _descController.text,
                                    hourlyRate:
                                        double.tryParse(_rateController.text) ??
                                        0.0,
                                  );
                                  _projectController.clear();
                                  _descController.clear();
                                  _rateController.clear();
                                }
                              },
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Start Tracking'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- 2. TARİXÇƏ (HISTORY) BAŞLIĞI ---
                  const Text(
                    'Recent Logs',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // --- 3. KEÇMİŞ İŞLƏRİN SİYAHISI ---
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.entries.length,
                      itemBuilder: (context, index) {
                        final entry = state.entries[index];
                        if (entry.endTime == null)
                          return const SizedBox.shrink(); // Aktiv olanı burada göstərmirik

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(
                              entry.projectName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${entry.taskDescription}\n${DateFormat('dd MMM yyyy').format(entry.startTime)}',
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${entry.totalEarnings.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  _formatDuration(entry.duration),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            leading: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => context
                                  .read<TimeCubit>()
                                  .deleteEntry(entry.id),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
