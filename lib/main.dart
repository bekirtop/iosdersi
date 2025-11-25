import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --- TÜM PROVIDER'LAR BURADA ---
import 'presentation/state/auth_provider.dart';
import 'presentation/state/medication_provider.dart';
import 'presentation/state/side_effect_provider.dart';
import 'presentation/state/message_provider.dart'; // <--- İŞTE BU EKSİK OLABİLİR

// Sayfalar ve Sabitler
import 'presentation/pages/login_page.dart';
import 'core/constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. Auth (Giriş)
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // 2. İlaçlar
        ChangeNotifierProvider(create: (_) => MedicationProvider()),
        
        // 3. Yan Etkiler
        ChangeNotifierProvider(create: (_) => SideEffectProvider()),
        
        // 4. Mesajlaşma (Chat) - HATANIN SEBEBİ BU SATIRIN EKSİKLİĞİ OLABİLİR
        ChangeNotifierProvider(create: (_) => MessageProvider()), 
      ],
      child: MaterialApp(
        title: 'Hasta Takip',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppConstants.primaryColor),
          useMaterial3: true,
        ),
        home: const LoginPage(),
      ),
    );
  }
}