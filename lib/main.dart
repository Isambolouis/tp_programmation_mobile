import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/signup_page.dart';
import 'screens/signin_page.dart';
import 'screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Log platform and project id for debugging
    // ignore: avoid_print
    print(
        'Firebase initialized on platform: ${DefaultFirebaseOptions.currentPlatform.projectId}');
  } catch (e) {
    // Firebase not configured yet for the current platform
    // We'll continue so the app can still run for development
    // Use logs to debug later
    // ignore: avoid_print
    print('Firebase.init error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: SignUpPage.routeName,
      routes: {
        SignUpPage.routeName: (_) => const SignUpPage(),
        SignInPage.routeName: (_) => const SignInPage(),
        HomePage.routeName: (_) => const HomePage(),
      },
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Poppins',
      ),
    );
  }
}
