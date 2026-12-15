import 'package:material_ui/material_ui.dart';
import 'core/named_routes/app_routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Madam Housekeeping Service Management ',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FC),
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: const Color(0xFF1A237E),
              brightness: Brightness.light,
            ).copyWith(
              primary: const Color(0xFF1A237E),
              secondary: const Color(0xFFFBC02D),
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A237E),
          foregroundColor: Colors.white,
        ),
      ),
      debugShowCheckedModeBanner: false,
      
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
    );
  }
}