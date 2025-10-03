import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/viewmodel/auth_viewmodel.dart';

class ClientHomePage extends StatelessWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio Cliente'),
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
                Navigator.pushNamed(context, '/map');
              },
              icon: const Icon(Icons.map),
              label: const Text('Buscar trabajadores (Mapa)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/clientContracts');
              },
              icon: const Icon(Icons.assignment),
              label: const Text('Mis contratos'),
            ),
          ],
        ),
      ),
    );
  }
}
