import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SearchPage extends StatelessWidget {
  final String category;
  const SearchPage({super.key, required this.category});

  // 🔎 obtener stream de trabajadores según categoría
  Stream<QuerySnapshot> _getWorkersByCategory() {
    return FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'worker')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // 📌 obtener estado legible de contrato
  String _getContractStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return "Pendiente";
      case 'accepted':
        return "Aceptado";
      case 'finished':
        return "Finalizado";
      default:
        return "Desconocido";
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Trabajadores de $category'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getWorkersByCategory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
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

              return FutureBuilder<QuerySnapshot>(
                // 📌 revisar contratos entre cliente actual y este trabajador
                future: FirebaseFirestore.instance
                    .collection('contracts')
                    .where('clientId', isEqualTo: currentUser?.uid)
                    .where('workerId', isEqualTo: workerId)
                    .orderBy('createdAt', descending: true)
                    .limit(1)
                    .get(),
                builder: (context, contractSnapshot) {
                  String lastStatus = "Sin contratos previos";

                  if (contractSnapshot.hasData &&
                      contractSnapshot.data!.docs.isNotEmpty) {
                    final contractData = contractSnapshot.data!.docs.first
                        .data() as Map<String, dynamic>;
                    lastStatus = _getContractStatusLabel(contractData['status']);
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                      title: Text(worker['name'] ?? 'Sin nombre'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(worker['category'] ?? ''),
                          Text(
                            "Último estado: $lastStatus",
                            style: const TextStyle(
                                fontStyle: FontStyle.italic, fontSize: 13),
                          ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/worker_profile',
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
          );
        },
      ),
    );
  }
}
