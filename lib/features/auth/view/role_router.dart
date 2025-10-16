// 📂 lib/features/auth/view/role_router.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../viewmodel/auth_viewmodel.dart';

// Importa las pantallas principales por rol
import '../../users/view/client_home_page.dart';
import '../../users/view/worker_home_page.dart';
import '../../../core/routes.dart';

/// 🔁 Este widget redirige automáticamente según el rol del usuario autenticado.
/// - Si es cliente → `ClientHomePage`
/// - Si es trabajador → `WorkerHomePage`
/// - Si no hay rol válido → mensaje de error
class RoleRouter extends StatelessWidget {
  const RoleRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    // ⏳ Mientras se carga la información del usuario
    if (vm.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final user = vm.me;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    // 🚫 Sin sesión o sin datos cargados
    if (user == null || firebaseUser == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            '⚠️ Sesión no válida. Vuelve a iniciar sesión.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    final role = (user.role ?? '').toLowerCase();

    // ✅ Redirección según rol
    switch (role) {
      case 'trabajador':
      case 'worker':
        return const WorkerHomePage();

      case 'cliente':
      case 'client':
        return const ClientHomePage();

      default:
        // Rol no reconocido → Fallback
        return Scaffold(
          appBar: AppBar(title: const Text('Rol desconocido')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber, size: 60, color: Colors.orange),
                const SizedBox(height: 16),
                Text(
                  'El rol "${user.role}" no está configurado correctamente.',
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      Routes.login,
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Volver al login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 20),
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }
}
