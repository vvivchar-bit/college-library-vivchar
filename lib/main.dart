import 'package:material_ui/material_ui.dart';
import 'router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CollegeLibraryApp());
}

class CollegeLibraryApp extends StatelessWidget {
  const CollegeLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Бібліотека коледжу',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD2A063),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF150F20),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF21152A)),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF24172D),
        ),
      ),
    );
  }
}
