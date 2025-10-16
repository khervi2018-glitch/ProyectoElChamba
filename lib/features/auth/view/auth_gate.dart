// 📂 lib/features/auth/view/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../viewmodel/auth_viewmodel.dart';
import '../view/role_router.dart';
import 'login_page.dart';

/// 🚪 AuthGate: Puerta de autenticación
/// - Escucha los cambios en el estado de FirebaseAuth.
/// - Si no hay sesión → muestra LoginPage.
/// - Si hay sesión → carga los datos del usuario desde Firestore.
/// - Cuando los datos están listos → redirige a RoleRouter.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        // ⏳ Mientras se conecta a Firebase
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // 🚫 Si no hay usuario logueado → LoginPage
        if (!snap.hasData) return const LoginPage();

        // ✅ Si hay sesión activa
        final authVM = context.watch<AuthViewModel>();

        // ⚙️ Cargar perfil solo una vez (si no está cargando y no hay datos)
        if (!authVM.loading && authVM.me == null) {
          Future.microtask(() => authVM.loadCurrentUser());
        }

        // ⏳ Mientras carga los datos del perfil
        if (authVM.loading || authVM.me == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 🚀 Usuario autenticado y perfil cargado → Enviar a RoleRouter
        return const RoleRouter();
      },
    );
  }
}
