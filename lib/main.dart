import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_page.dart';
import 'login_page.dart';

//import 'signup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mzkfytiwsdoaikmoiyzw.supabase.co',
    publishableKey: 'sb_publishable_lcYgnongEJYCRNkYUwPXYA_6hDS7BHV',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Madam Housekeeping Service Management ',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8BBD0),
        primaryColor: Colors.white,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (_) => HomePage(),
        //'/signup': (_) => SignUpPage(),
        '/login': (_) => LoginPage(),
      },
    );
  }
}
