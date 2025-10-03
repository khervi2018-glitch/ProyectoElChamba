import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import 'profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Inicio")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Bienvenido a la app 👋"),
            const SizedBox(height: 20),

            // 👤 Ir al perfil con el userId del usuario actual
            ElevatedButton(
              onPressed: () {
                if (currentUser != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(userId: currentUser.uid),
                    ),
                  );
                }
              },
              child: const Text("Mi Perfil"),
            ),

            // 🚪 Cerrar sesión
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              child: const Text("Cerrar sesión"),
            ),

            // 📋 Lista de contratos (usa tu ruta configurada)
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/contracts');
              },
              child: const Text("Lista"),
            ),

            // 🔍 Contratos de cliente de prueba
            ElevatedButton(
              onPressed: () {
                if (currentUser != null) {
                  Navigator.pushNamed(
                    context,
                    '/client_contracts',
                    arguments: {'clientId': currentUser.uid},
                  );
                }
              },
              child: const Text("prueba2"),
            ),
          ],
        ),
      ),
    );
  }
}
