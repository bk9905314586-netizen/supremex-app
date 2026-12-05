import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/app_colors.dart';
import 'screens/auth/language_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/home/main_nav_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDummyKeyReplaceIfNeeded",
      appId: "1:100000000000:android:supremex27bb2",
      messagingSenderId: "100000000000",
      projectId: "supremex-27bb2",
      databaseURL: "https://supremex-27bb2-default-rtdb.asia-southeast1.firebasedatabase.app",
    ),
  );
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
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
        scaffoldBackgroundColor: kBgBlack,
        primaryColor: kAccentPurple,
        fontFamily: 'Roboto',
      ),
      home: const SplashGateScreen(),
    );
  }
}

class SplashGateScreen extends StatefulWidget {
  const SplashGateScreen({super.key});

  @override
  State<SplashGateScreen> createState() => _SplashGateScreenState();
}

class _SplashGateScreenState extends State<SplashGateScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUid = prefs.getString('user_uid');
    final langDone = prefs.getBool('lang_done') ?? false;
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    if (savedUid != null && savedUid.isNotEmpty) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainDashboard(uid: savedUid)));
    } else if (!langDone) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnboardingSliderScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      body: Center(
        child: ClipOval(child: Image.asset(kDefaultLogoAsset, width: 90, height: 90, fit: BoxFit.cover)),
      ),
    );
  }
}
