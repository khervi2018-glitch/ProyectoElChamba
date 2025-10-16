import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/routes.dart';

class SearchPage extends StatelessWidget {
  final String category;
  const SearchPage({super.key, required this.category});

  // 🔎 Stream de trabajadores por categoría
  Stream<QuerySnapshot> _getWorkersByCategory() {
    final normalized = category.trim().toLowerCase(); // 🔹 Unificamos formato
    return FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'worker')
        .where('category', isEqualTo: normalized)
        .snapshots();
  }

  String _getContractStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return "Pendiente";
      case 'accepted':
        return "Aceptado";
      case 'completed':
        return "Finalizado";
      case 'rejected':
        return "Rechazado";
      default:
        return "Desconocido";
    }
  }

  Future<String> _getLastContractStatus(String clientId, String workerId) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('contracts')
          .where('clientId', isEqualTo: clientId)
          .where('workerId', isEqualTo: workerId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return "Sin contratos previos";
      final data = query.docs.first.data();
      return _getContractStatusLabel(data['status'] ?? 'unknown');
    } catch (_) {
      return "Error al cargar estado";
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("Debes iniciar sesión para continuar.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Trabajadores de ${category[0].toUpperCase()}${category.substring(1)}'),
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getWorkersByCategory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No hay trabajadores disponibles"));
          }

          final workers = snapshot.data!.docs;

          return ListView.builder(
            itemCount: workers.length,
            itemBuilder: (context, i) {
              final worker = workers[i].data() as Map<String, dynamic>;
              final workerId = workers[i].id;
              final name = (worker['name'] ?? 'Trabajador sin nombre') as String;
              final category = (worker['category'] ?? 'sin categoría') as String;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category[0].toUpperCase() + category.substring(1)),
                      FutureBuilder<String>(
                        future: _getLastContractStatus(currentUser.uid, workerId),
                        builder: (context, snapshot) {
                          final lastStatus = snapshot.data ?? "Cargando...";
                          return Text(
                            "Último estado: $lastStatus",
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 13,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        Routes.workerProfile,
                        arguments: {'workerId': workerId},
                      );
                    },
                    child: const Text("Ver perfil"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
