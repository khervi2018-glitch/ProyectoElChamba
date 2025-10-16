import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/routes.dart';

class WorkListPage extends StatefulWidget {
  const WorkListPage({super.key});

  @override
  State<WorkListPage> createState() => _WorkListPageState();
}

class _WorkListPageState extends State<WorkListPage> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  bool _loading = false;

  /// 🔹 Cambiar estado del contrato a "accepted" y asignar trabajador
  Future<void> _acceptContract(String contractId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _loading = true);

    try {
      await _db.collection("contracts").doc(contractId).update({
        "workerId": user.uid,
        "status": "accepted",
        "updatedAt": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Contrato aceptado con éxito ✅")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al aceptar contrato: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// 🎨 Retorna color según estado
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("⚠️ Debes iniciar sesión para ver los trabajos.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Trabajos disponibles"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db
            .collection("contracts")
            .where("status", isEqualTo: "pending")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("🚫 No hay trabajos disponibles en este momento."),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>? ?? {};
              final contractId = docs[index].id;
              final category = data['category'] ?? "Servicio";
              final description = data['description'] ?? "Sin descripción";
              final address = data['address'] ?? "Dirección no especificada";
              final clientId = data['clientId'] ?? "Cliente desconocido";
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 3,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.withOpacity(0.2),
                    child: const Icon(Icons.home_repair_service,
                        color: Colors.orange),
                  ),
                  title: Text(
                    category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Cliente: $clientId"),
                      Text("Dirección: $address"),
                      if (createdAt != null)
                        Text(
                            "Creado: ${createdAt.day}/${createdAt.month}/${createdAt.year}"),
                      const SizedBox(height: 6),
                      Chip(
                        label: const Text("PENDIENTE"),
                        backgroundColor: Colors.orange.withOpacity(0.1),
                        labelStyle: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  trailing: _loading
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text("Aceptar"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async => _acceptContract(contractId),
                        ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      Routes.contractDetail,
                      arguments: {'contractId': contractId},
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
