import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// --- TÜM PROVIDER'LAR BURADA ---
import 'presentation/state/auth_provider.dart';
import 'presentation/state/medication_provider.dart';
import 'presentation/state/side_effect_provider.dart';
import 'presentation/state/message_provider.dart';

// Sayfalar ve Theme
import 'presentation/pages/login_page.dart';
import 'core/app_theme.dart';

void main() {
  // System UI Overlay Styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MedicationProvider()),
        ChangeNotifierProvider(create: (_) => SideEffectProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()), 
      ],
      child: MaterialApp(
        title: 'Hasta Takip Sistemi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const LoginPage(),
      ),
    );
  }
}