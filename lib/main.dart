//Jethro Lyle E. Carcedo

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  await Supabase.initialize(
    url: 'https://mnohleknhmgnuxyajqeu.supabase.co', // Paste from Supabase Project Settings > API
    anonKey: 'sb_publishable_tOLDLLdgLb_osjRo8505gg_0aAqWs5R', // Paste from Supabase Project Settings > API
  );

  runApp(const MarketApp());
}

class MarketApp extends StatelessWidget {
  const MarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Market Pricing',
      debugShowCheckedModeBanner: false, // Removes the little "DEBUG" banner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      
      home: const LoginScreen(), 
    );
  }
}