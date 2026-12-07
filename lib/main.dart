import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'features/home/presentation/home_page.dart';
import 'features/home/presentation/main_page.dart';
import 'features/authentication/presentation/screens/login_page.dart';
import 'features/authentication/presentation/screens/signup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mzkfytiwsdoaikmoiyzw.supabase.co',
    publishableKey: 'sb_publishable_lcYgnongEJYCRNkYUwPXYA_6hDS7BHV',
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Madam Housekeeping Service Management ',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FC),
        colorScheme: ColorScheme.fromSeed(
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
      initialRoute: '/',
      routes: {
        '/': (_) => HomePage(),
        '/signup': (_) => SignUpPage(),
        '/login': (_) => LoginPage(),
      },
    );
  }
}