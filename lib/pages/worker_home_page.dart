import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/viewmodel/auth_viewmodel.dart';

class WorkerHomePage extends StatelessWidget {
  const WorkerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio Trabajador'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthViewModel>().logout();
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Bienvenido, ${vm.me?.name ?? ''}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/workerContracts');
              },
              icon: const Icon(Icons.assignment_ind),
              label: const Text('Mis contratos (Trabajador)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/workerContracts');
              },
              icon: const Icon(Icons.history),
              label: const Text('Historial de contratos'),
            ),
          ],
        ),
      ),
    );
  }
}
