import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import './services/supabase_service.dart';
import 'core/app_export.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  debugPrint('🚀 App starting, initializing Supabase...');
  try {
    await SupabaseService.instance.initialize();
    if (SupabaseService.instance.isInitialized) {
      debugPrint('✅ Supabase initialized successfully in main()');
    } else {
      debugPrint('⚠️ Supabase initialization returned but isInitialized is false');
    }
  } catch (e) {
    debugPrint('❌ Failed to initialize Supabase in main(): $e');
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'callalo',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          initialRoute: AppRoutes.initial,
          routes: AppRoutes.routes,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            
            return MediaQuery(
              data: mediaQuery.copyWith(textScaler: TextScaler.linear(1.0)),
              child: child!,
            );
          },
        );
      },
    );
  }
}