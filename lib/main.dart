import 'package:flutter/material.dart';
import 'package:muslim_app/repository/favorite_repository.dart';
import 'package:muslim_app/services/gemini_service.dart';
import 'package:muslim_app/services/kiblat_service.dart';
import 'package:muslim_app/view/kiblat_page.dart';
import 'package:muslim_app/viewmodel/asmaul_husna_view_model.dart';
import 'package:muslim_app/viewmodel/favorite_view_model.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'view/login_page.dart';
import 'home_navigation.dart';
import 'repository/doa_repository.dart';
import 'repository/surat_repository.dart';
import 'repository/shalat_repository.dart';
import 'repository/kiblat_repository.dart';
import 'repository/chat_repository.dart';
import 'viewmodel/doa_view_model.dart';
import 'viewmodel/surat_view_model.dart';
import 'viewmodel/shalat_view_model.dart';
import 'viewmodel/kiblat_view_model.dart';
import 'viewmodel/catatan_ramadhan_view_model.dart';
import 'viewmodel/auth_view_model.dart';
import 'viewmodel/chat_view_model.dart';
import 'services/gemini_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mzfihlrvwchixnhkoupv.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im16ZmlobHJ2d2NoaXhuaGtvdXB2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzAyMzA5NjQsImV4cCI6MjA4NTgwNjk2NH0.seykmBBszGL6zc-udTgsvH-uMuZ6uzS6kqh1q4gVLsk',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    return MultiProvider(
      providers: [
        // ===== GEMINI & CHAT =====
        Provider<GeminiService>(
          create: (_) =>
              GeminiService(apiKey: 'AIzaSyBAE00Nh8wGlBWnv5Fe-jnwXPuYtgEOTYQ'),
        ),
        Provider<ChatRepository>(
          create: (context) => ChatRepository(context.read<GeminiService>()),
        ),
        ChangeNotifierProvider<ChatViewModel>(
          create: (context) => ChatViewModel(context.read<ChatRepository>()),
        ),

        // ===== DOA =====
        Provider<DoaRepository>(create: (_) => DoaRepository()),
        ChangeNotifierProvider<DoaViewModel>(
          create: (context) => DoaViewModel(context.read<DoaRepository>()),
        ),

        // ===== SURAT =====
        Provider<SuratRepository>(create: (_) => SuratRepository()),
        ChangeNotifierProvider<SuratViewModel>(
          create: (context) => SuratViewModel(context.read<SuratRepository>()),
        ),

        // ===== SHALAT =====
        Provider<ShalatRepository>(create: (_) => ShalatRepository()),
        ChangeNotifierProvider<ShalatViewModel>(
          create: (context) =>
              ShalatViewModel(context.read<ShalatRepository>()),
        ),

        // ===== KIBLAT =====
        // Repository
        Provider<QiblaRepository>(create: (_) => QiblaRepository()),
        // Service (dengan dispose)
        Provider<CompassService>(
          create: (_) => CompassService(),
          dispose: (_, service) => service.dispose(),
        ),

        Provider(create: (_) => FavoriteRepository()),
        ChangeNotifierProvider(
          create: (context) =>
              FavoriteViewModel(context.read<FavoriteRepository>()),
        ),

        // ViewModel
        ChangeNotifierProvider<QiblaViewModel>(
          create: (context) => QiblaViewModel(),
        ),

        // ===== CATATAN RAMADHAN =====
        ChangeNotifierProvider<RamadhanViewModel>(
          create: (_) => RamadhanViewModel(),
        ),

        ChangeNotifierProvider(create: (_) => AsmaulHusnaViewModel()),

        // ===== AUTH =====
        ChangeNotifierProvider<AuthViewModel>(create: (_) => AuthViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Muslim App',
        theme: _buildTheme(),
        home: session != null ? const HomeNavigation() : const LoginPage(),
        routes: _buildRoutes(),
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      primaryColor: const Color(0xFF1B5E20),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF1B5E20),
        secondary: Color(0xFF2E7D32),
        surface: Color(0xFFF8FDFF),
      ),
      scaffoldBackgroundColor: const Color(0xFFF8FDFF),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 45),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1B5E20), width: 2),
        ),
      ),
    );
  }

  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      '/kiblat': (context) => const QiblaView(),
      // Tambahkan route lain jika diperlukan
    };
  }
}
