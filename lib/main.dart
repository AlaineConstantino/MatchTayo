import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login.dart';
import 'display.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool isInitialized = false;
  String? errorMsg;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    isInitialized = true;
  } catch (e) {
    errorMsg = e.toString();
  }
  runApp(MatchTayoApp(isInitialized: isInitialized, error: errorMsg));
}

class MatchTayoApp extends StatelessWidget {
  final bool isInitialized;
  final String? error;
  
  const MatchTayoApp({super.key, required this.isInitialized, this.error});

  // Theme Colors
  static const Color rose = Color(0xFFE8476A);
  static const Color coral = Color(0xFFFF7B6E);
  static const Color cream = Color(0xFFFFFBF7);
  static const Color dark = Color(0xFF1A1A2E);

  @override
  Widget build(BuildContext context) {
    if (!isInitialized) {
      return MaterialApp(
        home: Scaffold(
          body: Center(child: Text("Firebase Initialization Failed: $error")),
        ),
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MatchTayo',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: rose,
          primary: rose,
          secondary: coral,
          surface: Colors.white,
          background: cream,
          onBackground: dark,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: dark, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: dark),
          bodyMedium: TextStyle(color: dark),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: rose,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: rose),
              ),
            );
          }
          return snapshot.hasData ? const DiscoveryPage() : const LoginPage();
        },
      ),
    );
  }
}
