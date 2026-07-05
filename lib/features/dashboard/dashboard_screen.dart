// lib/features/dashboard/dashboard_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dashboard_cubit.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().calculateAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), // Premium Tünd Fon
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        title: const Text(
          'ANALYTICS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white.withOpacity(0.08), height: 1.0),
        ),
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final data = state as DashboardLoaded;

          final maxEarning = data.weeklyEarnings.isNotEmpty
              ? data.weeklyEarnings.reduce((a, b) => a > b ? a : b)
              : 0.0;
          final chartMaxY = maxEarning == 0
              ? 100.0
              : maxEarning + (maxEarning * 0.2);

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- 1. RESPONSIVE STATİSTİKA KARTLARI ---
                  Wrap(
                    spacing: 16.0,
                    runSpacing: 16.0,
                    children: [
                      _buildResponsiveCard(
                        title: 'TOTAL REVENUE',
                        value: '\$${data.totalEarnings.toStringAsFixed(2)}',
                        screenWidth: screenWidth,
                        isTablet: isTablet,
                        isPrimary: true,
                      ),
                      _buildResponsiveCard(
                        title: 'HOURS TRACKED',
                        value: '${data.totalHours.toStringAsFixed(1)} h',
                        screenWidth: screenWidth,
                        isTablet: isTablet,
                        isPrimary: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // --- 2. QRAFİK BAŞLIĞI ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'WEEKLY PERFORMANCE',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: Colors.white70,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '7D',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // --- 3. MONOCHROME BAR CHART ---
                  Container(
                    height: isTablet ? 400 : 280,
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121212),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: chartMaxY,
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => Colors.white,
                            // XƏTANIN HƏLLİ: int yerinə BorderRadius.all istifadə edirik
                            tooltipBorderRadius: const BorderRadius.all(
                              Radius.circular(4),
                            ),
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                '\$${rod.toY.toStringAsFixed(0)}',
                                const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = [
                                  'Mon',
                                  'Tue',
                                  'Wed',
                                  'Thu',
                                  'Fri',
                                  'Sat',
                                  'Sun',
                                ];
                                if (value.toInt() >= 0 &&
                                    value.toInt() < days.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 10.0),
                                    child: Text(
                                      days[value.toInt()].toUpperCase(),
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.4),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: false),
                        barGroups: List.generate(7, (index) {
                          final isToday = DateTime.now().weekday - 1 == index;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: data.weeklyEarnings[index],
                                color: isToday
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.25),
                                width: isTablet ? 24 : 14,
                                // DÜZƏLİŞ: Sütunların kənarlarını da formal şəkildə obyekt olaraq veririk
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(4),
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: chartMaxY,
                                  color: Colors.white.withOpacity(0.02),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResponsiveCard({
    required String title,
    required String value,
    required double screenWidth,
    required bool isTablet,
    required bool isPrimary,
  }) {
    final cardWidth = isTablet ? (screenWidth - 56) / 2 : (screenWidth - 40);

    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: isPrimary ? Colors.white : const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPrimary
              ? Colors.transparent
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: isPrimary ? Colors.black54 : Colors.white38,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: isPrimary ? Colors.black : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
