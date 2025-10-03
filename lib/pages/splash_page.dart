import 'dart:async';
import 'package:flutter/material.dart';
import '../features/auth/view/auth_gate.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Espera 2 segundos y luego navega al AuthGate
    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthGate()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // fondo (puedes cambiarlo)
      body: Center(
        child: SizedBox.expand(
          child: Image.asset(
            "assets/Logo_ElChamba.png",
            fit: BoxFit.contain, // hace que ocupe toda la pantalla
          ),
        ),
      ),
    );
  }
}
