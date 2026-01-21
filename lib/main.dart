import 'package:blooddonationappclient/provider/auth_provider.dart';
import 'package:blooddonationappclient/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
    url: 'https://rzrtjxqkpdzaqgmbenpp.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ6cnRqeHFrcGR6YXFnbWJlbnBwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcwMTk2NDgsImV4cCI6MjA4MjU5NTY0OH0.ew1ehQAcYbyUdYkSESHpjjtByUVwD3eD1PnEPvlvaWc',
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "LifeBlood",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          primary: Color.fromRGBO(219, 0, 10, 1),
        ),
        appBarTheme: AppBarTheme(
          titleTextStyle: TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color.fromRGBO(219, 0, 10, 1),
            iconColor: Colors.white,
            minimumSize: Size(double.infinity, 50),
          ),
        ),

        useMaterial3: true,
      ),
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
