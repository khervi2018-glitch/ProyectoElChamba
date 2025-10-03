// lib/features/auth/view/role_router.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/auth_viewmodel.dart';
import '../../../pages/client_home_page.dart';
import '../../../pages/worker_home_page.dart';

class RoleRouter extends StatelessWidget {
  const RoleRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    if (vm.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final user = vm.me;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Usuario no cargado')),
      );
    }

    final role = user.role.toLowerCase();
    return (role == 'trabajador' || role == 'worker')
        ? const WorkerHomePage()
        : const ClientHomePage();
  }
}
