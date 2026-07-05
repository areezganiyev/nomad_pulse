// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Modul 1
import 'features/time_tracker/time_cubit.dart';
import 'features/time_tracker/time_model.dart';
import 'features/time_tracker/time_tracker_screen.dart';

// Modul 2
import 'features/task_manager/task_cubit.dart';
import 'features/task_manager/task_model.dart';
import 'features/task_manager/task_screen.dart';

// Modul 3
import 'features/dashboard/dashboard_cubit.dart';
import 'features/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive bazasını başladırıq
  await Hive.initFlutter();

  // Modellərimizin adapterlərini qeydiyyatdan keçiririk
  Hive.registerAdapter(TimeModelAdapter());
  Hive.registerAdapter(TaskModelAdapter());

  runApp(const NomadPulseApp());
}

class NomadPulseApp extends StatelessWidget {
  const NomadPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TimeCubit>(create: (context) => TimeCubit()),
        BlocProvider<TaskCubit>(create: (context) => TaskCubit()),
        BlocProvider<DashboardCubit>(create: (context) => DashboardCubit()),
      ],
      child: MaterialApp(
        title: 'NomadPulse',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          // --- PREMİUM SİYAH-BƏYAZ TEMA KONFİQURASİYASI ---
          scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Saf qara fon
          colorScheme: const ColorScheme.dark(
            primary: Colors.white, // Əsas vurğular ağ rəngdə
            secondary: Colors.white70,
            surface: const Color(0xFF121212), // Komponent fonları mat qara
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0A0A0A),
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF121212),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white),
            ),
            filled: true,
            fillColor: const Color(0xFF121212),
            labelStyle: const TextStyle(color: Colors.white60),
          ),
          // Alt menyunun minimalist dizaynı
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: const Color(0xFF0A0A0A),
            indicatorColor: Colors.white.withOpacity(0.1),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: Colors.white);
              }
              return IconThemeData(color: Colors.white.withOpacity(0.4));
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                );
              }
              return TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 12,
              );
            }),
          ),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const TimeTrackerScreen(),
    const TaskScreen(),
    const DashboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        // Alt menyunun yuxarı hissəsinə incə bir xətt əlavə edirik
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1.0),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          elevation: 0,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'Tracker',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Analytics',
            ),
          ],
        ),
      ),
    );
  }
}
