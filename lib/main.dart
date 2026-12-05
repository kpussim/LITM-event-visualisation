import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EventVisualisationApp());
}

class EventVisualisationApp extends StatelessWidget {
  const EventVisualisationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LITM — Love Is The Message',
      debugShowCheckedModeBanner: false,
      theme: LitmTheme.theme,
      home: const AuthGate(),
    );
  }
}