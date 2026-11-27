import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:recipe_app/features/auth/auth_gate.dart';
import 'package:recipe_app/features/splash/splash_overlay.dart';
import 'package:recipe_app/shared/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supplied at build time: flutter run --dart-define-from-file=dart_defines.json
  // (copy dart_defines.example.json to get started; the real file is git-ignored).
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing Supabase config. Run with '
      '--dart-define-from-file=dart_defines.json (see README).',
    );
  }

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sweet Treats',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brown),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.latoTextTheme().copyWith(
          titleLarge: GoogleFonts.lato(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            color: AppColors.brown,
          ),
        ),
        cardTheme: CardThemeData(
          shape: ContinuousRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        // Without these, dialogs and sheets fall back to a beige surface
        // derived from the brown seed color.
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.cardWhite,
          surfaceTintColor: Colors.transparent,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.cardWhite,
          modalBackgroundColor: AppColors.cardWhite,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const SplashOverlay(child: AuthGate()),
    );
  }
}
