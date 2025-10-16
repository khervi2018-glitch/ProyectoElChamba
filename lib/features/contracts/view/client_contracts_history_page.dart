// 📂 lib/features/contracts/view/client_contracts_history_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/routes.dart';

class ClientContractsHistoryPage extends StatelessWidget {
  const ClientContractsHistoryPage({super.key});

  /// 🧠 Obtiene contratos del cliente autenticado
  Stream<QuerySnapshot> _getClientContracts() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection("contracts")
        .where("clientId", isEqualTo: user.uid)
        .snapshots();
  }

  /// 🔹 Traduce el estado a texto legible
  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return "Pendiente";
      case "accepted":
        return "Aceptado";
      case "completed":
        return "Finalizado";
      case "rejected":
        return "Rechazado";
      default:
        return "Desconocido";
    }
  }

  /// 🎨 Asigna color visual al estado
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "accepted":
        return Colors.blue;
      case "completed":
        return Colors.green;
      case "rejected":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("Debes iniciar sesión para ver tus contratos.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Historial de mis contratos"),
        backgroundColor: Colors.teal,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getClientContracts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Aún no tienes contratos registrados."));
          }

          // 🔹 Orden localmente (por si createdAt es nulo)
          final contracts = snapshot.data!.docs
            ..sort((a, b) {
              final ta = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
              final tb = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
              return tb.compareTo(ta);
            });

          return ListView.builder(
            itemCount: contracts.length,
            itemBuilder: (context, i) {
              final data = contracts[i].data() as Map<String, dynamic>;
              final contractId = contracts[i].id;
              final status = (data['status'] ?? 'desconocido').toString();
              final workerName = (data['workerName'] ?? 'Trabajador').toString();
              final category = (data['category'] ?? 'Servicio').toString();
              final address = (data['address'] ?? 'Sin dirección').toString();
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

              final formattedDate = createdAt != null
                  ? "${createdAt.day}/${createdAt.month}/${createdAt.year}"
                  : "Sin fecha";

              final color = _statusColor(status);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.15),
                    child: const Icon(Icons.person, color: Colors.teal),
                  ),
                  title: Text(
                    workerName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category),
                      Text(
                        address,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      Text(
                        "Fecha: $formattedDate",
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(_statusLabel(status)),
                    backgroundColor: color.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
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
