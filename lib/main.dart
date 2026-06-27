import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'config/global_state.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BengkelAsiaMotorApp());
}

class BengkelAsiaMotorApp extends StatelessWidget {
  const BengkelAsiaMotorApp({super.key});

  Future<void> _initDatabase() async {
    String? directoryPath;
    if (!kIsWeb) {
      final dir = await getApplicationDocumentsDirectory();
      directoryPath = dir.path;
    }
    await initIsar(directoryPath);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bengkel Asia Motor Pro',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Sans-Serif',
        scaffoldBackgroundColor: const Color(0xfff8fafc),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff0f172a),
          primary: const Color(0xff1e293b),
          secondary: const Color(0xff0d9488),
          surface: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xffe2e8f0), width: 1),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: SplashScreen(
        onInit: _initDatabase,
        nextScreen: const LoginScreen(),
      ),
    );
  }
}