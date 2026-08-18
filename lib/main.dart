import 'package:flutter/material.dart';
import 'app/theme/app_theme.dart';
import 'app/services/supabase_service.dart';
import 'features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const PaintShopApp());
}

/// Root widget for the PaintShop application.
class PaintShopApp extends StatelessWidget {
  const PaintShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PaintShop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
