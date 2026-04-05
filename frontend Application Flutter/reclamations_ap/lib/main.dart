import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const ReclamationsApp());
}

class ReclamationsApp extends StatelessWidget {
  const ReclamationsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Réclamations MJL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.text,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 15),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          hintStyle: const TextStyle(
            color: AppColors.textLight,
            fontSize: 14,
            fontFamily: 'Poppins',
          ),
          labelStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ── Couleurs globales ──────────────────────────────────────────────────
class AppColors {
  static const primary = Color(0xFF00A86B);
  static const primaryDark = Color(0xFF007A4D);
  static const primaryLight = Color(0xFFE6F7F1);
  static const primaryLighter = Color(0xFFF0FBF7);

  static const text = Color(0xFF1A1F2E);
  static const textMuted = Color(0xFF4A5568);
  static const textLight = Color(0xFF718096);

  static const bg = Color(0xFFF7F9FC);
  static const white = Colors.white;
  static const border = Color(0xFFE2E8F0);
  static const borderDark = Color(0xFFCBD5E0);

  static const error = Color(0xFFE53E3E);
  static const errorLight = Color(0xFFFFF5F5);
  static const warning = Color(0xFFD69E2E);
  static const warningLight = Color(0xFFFFFBEB);
  static const info = Color(0xFF3182CE);
  static const infoLight = Color(0xFFEBF8FF);

  static const dark = Color(0xFF0D1117);
  static const dark2 = Color(0xFF161B22);
  static const dark3 = Color(0xFF21262D);
}
