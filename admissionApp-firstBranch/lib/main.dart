import 'package:addmission_app/first_page/home.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:addmission_app/first_page/main_scaffold.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyD1pC3g2PtyPNM57nKS5O_jRLNaPmcrR2M",
      appId: "1:908273201460:android:4131b49b05060911907561",
      messagingSenderId: "908273201460",
      projectId: "addmission-app-71551",
    ),
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme, // ✨ ONE LINE - Yellow & White theme applied to entire app!
      home: MainScaffold(),
    );
  }
}