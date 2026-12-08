import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() { WidgetsFlutterBinding.ensureInitialized(); runApp(const IptvBatistaApp()); }
class IptvBatistaApp extends StatelessWidget {
  const IptvBatistaApp({super.key});
  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF8B5CF6);
    return MaterialApp(title: 'IPTV BATISTA', debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF09090D), colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark, surface: const Color(0xFF171720)), inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder())),
      home: const LoginScreen());
  }
}
