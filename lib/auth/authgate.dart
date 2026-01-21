// import 'package:blooddonationappclient/auth/login.dart';
// import 'package:blooddonationappclient/home_page.dart';
// import 'package:blooddonationappclient/provider/auth_provider.dart';
// import 'package:blooddonationappclient/splash/splash_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class Authgate extends StatelessWidget {
//   const Authgate({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();
//     if (auth.loading) {
//       return SplashScreen();
//     } else if (auth.user == null) {
//       return Login();
//     }
//     return HomePage();
//   }
// }
