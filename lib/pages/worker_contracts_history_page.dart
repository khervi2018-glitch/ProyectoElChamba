import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/contracts/viewmodel/contracts_viewmodels.dart';
import '../features/contracts/model/contract.dart';

class WorkerContractsHistoryPage extends StatefulWidget {
  const WorkerContractsHistoryPage({super.key});

  @override
  State<WorkerContractsHistoryPage> createState() => _WorkerContractsHistoryPageState();
}

class _WorkerContractsHistoryPageState extends State<WorkerContractsHistoryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<WorkerContractsViewModel>().listenMyContracts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WorkerContractsViewModel>();
    final items = vm.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis contratos (Trabajador)')),
      body: items.isEmpty
          ? const Center(child: Text('Sin contratos'))
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final Contract c = items[i];
                return ListTile(
                  leading: const Icon(Icons.assignment_ind),
                  title: Text('Estado: ${c.status}'),
                  subtitle: Text('Cliente: ${c.clientId}\n${c.createdAt}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      context.read<WorkerContractsViewModel>().setStatus(c.id, v);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'active', child: Text('Marcar activo')),
                      PopupMenuItem(value: 'completed', child: Text('Marcar completado')),
                      PopupMenuItem(value: 'cancelled', child: Text('Cancelar')),
                    ],
                  ),
                  onTap: () {
                    //Navigator.pushNamed(context, '/contract_detail', arguments: {'contractId': c.id});
                    Navigator.pushNamed(
                      context,
                      '/contractDetail',
                      arguments: {'contractId': c.id},   //doc
                    );
                  },
                );
              },
            ),
    );
  }
}
