import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:addmission_app/first_page/main_scaffold.dart';
import 'theme/app_theme.dart'; // Your theme file path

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
      
      // Apply your custom theme here
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Automatically switches based on device
      
      home: MainScaffold(),
    );
  }
}


/* 
  Example usage of theme in your existing pages:

  // In any widget/page, use theme like this:
  
  Text(
    'Your text',
    style: Theme.of(context).textTheme.headlineLarge, // Theme text style
  ),
  
  Container(
    color: AppTheme.primaryColor, // Theme colors
    padding: EdgeInsets.all(AppTheme.paddingM), // Theme spacing
  ),
  
  AppButton(
    text: 'Button Text',
    onPressed: () {},
  ),
  
  AppCard(
    child: YourContent(),
  ),
*/