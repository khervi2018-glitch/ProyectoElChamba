import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/users/viewmodel/users_viewmodels.dart';
import '../features/auth/model/app_user.dart';

class SearchPage extends StatefulWidget {
  final String? category;
  const SearchPage({super.key, this.category});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _queryCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Carga inicial por categoría (si vino desde el mapa u otra vista)
    Future.microtask(() {
      context.read<UsersViewModel>()
        .searchWorkers(category: widget.category, query: null);
    });
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  void _onSearch() {
    context.read<UsersViewModel>()
      .searchWorkers(category: widget.category, query: _queryCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UsersViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar trabajadores'),
        actions: [
          if (widget.category != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text('Cat: ${widget.category}', style: const TextStyle(fontSize: 12)),
              ),
            )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _queryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre o categoría',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _onSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _onSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar'),
                ),
              ],
            ),
          ),
          if (vm.loading) const LinearProgressIndicator(),
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(vm.error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: vm.workers.isEmpty && !vm.loading
                ? const Center(child: Text('Sin resultados'))
                : ListView.separated(
                    itemCount: vm.workers.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final AppUser w = vm.workers[i];
                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.work)),
                        title: Text(w.name),
                        subtitle: Text('${w.category ?? 'Sin categoría'} · ⭐ ${w.averageRating?.toStringAsFixed(1) ?? '0.0'}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/workerProfile',
                            arguments: {'worker': {
                              'uid': w.uid,
                              'name': w.name,
                              'email': w.email,
                              'phone': w.phone,
                              'role': w.role,
                              'category': w.category,
                              'averageRating': w.averageRating,
                            }},
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
