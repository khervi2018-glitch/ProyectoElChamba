import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/contracts/viewmodel/contracts_viewmodels.dart';
import '../features/contracts/model/contract.dart';

class ClientContractsPage extends StatefulWidget {
  const ClientContractsPage({super.key});

  @override
  State<ClientContractsPage> createState() => _ClientContractsPageState();
}

class _ClientContractsPageState extends State<ClientContractsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ClientContractsViewModel>().listenMyContracts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClientContractsViewModel>();
    final items = vm.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis contratos (Cliente)')),
      body: items.isEmpty
          ? const Center(child: Text('Sin contratos'))
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final Contract c = items[i];
                return ListTile(
                  leading: const Icon(Icons.assignment),
                  title: Text('Estado: ${c.status}'),
                  subtitle: Text('Worker: ${c.workerId}\n${c.createdAt}'),
                  onTap: () {
                    Navigator.pushNamed(context, '/contract_detail', arguments: {'contractId': c.id});
                  },
                );
              },
            ),
    );
  }
}
