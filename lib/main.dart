import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/dashboard_screen.dart';
import 'services/task_service.dart';
import 'services/pomodoro_service.dart';
import 'services/motivational_service.dart';
import 'services/sticky_note_service.dart';
import 'services/countdown_service.dart';
import 'services/statistics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StatisticsService()),
        ChangeNotifierProvider(create: (_) => TaskService()),
        ChangeNotifierProvider(create: (_) => PomodoroService()),
        ChangeNotifierProvider(create: (_) => MotivationalService()),
        ChangeNotifierProvider(create: (_) => StickyNoteService()),
        ChangeNotifierProvider(create: (_) => CountdownService()),
      ],
      child: MaterialApp(
        title: 'Productivity App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
          useMaterial3: true,
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}