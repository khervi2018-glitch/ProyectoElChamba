// lib/features/auth/view/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../viewmodel/auth_viewmodel.dart';
import '../../../pages/login_page.dart';
import '../view/role_router.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Si no hay usuario logueado → Login
        if (!snap.hasData) return const LoginPage();

        // Si hay usuario logueado → cargar perfil
        final vm = context.watch<AuthViewModel>();

        // ⚡ cargar perfil después del primer frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (vm.me == null && !vm.loading) {
            context.read<AuthViewModel>().loadCurrentUser();
          }
        });

        // Mostrar loader mientras carga
        if (vm.loading || vm.me == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Cuando ya cargó el perfil → RoleRouter
        return const RoleRouter();
      },
    );
  }
}
