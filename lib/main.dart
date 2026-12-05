import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/app_colors.dart';
import 'screens/auth/language_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/signup_login_screen.dart';
import 'screens/home/main_nav_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppColors.appBarBg,
    statusBarIconBrightness: Brightness.light,
  ));

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyDt4bFIgWUljrMviy41835yISSmr_q9DZ4',
      appId: '1:966086902438:web:23954def86135be5f8aa67',
      messagingSenderId: '966086902438',
      projectId: 'supremex-27bb2',
      databaseURL: 'https://supremex-27bb2-default-rtdb.asia-southeast1.firebasedatabase.app',
      storageBucket: 'supremex-27bb2.firebasestorage.app',
    ),
  );

  runApp(const SupremeXApp());
}

class SupremeXApp extends StatelessWidget {
  const SupremeXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Supreme X',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Rajdhani',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.appBarBg,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      initialRoute: '/language',
      routes: {
        '/language': (context) => const LanguageScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/auth': (context) => const SignupLoginScreen(),
        '/home': (context) => const MainNavScreen(),
      },
    );
  }
}
