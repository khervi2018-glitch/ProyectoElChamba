import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/routes.dart';

class WorkerContractsPage extends StatelessWidget {
  const WorkerContractsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("Debes iniciar sesión")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Mis trabajos activos")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("contracts")
            .where("workerId", isEqualTo: currentUser.uid)
            .where('status', whereIn: ['pending', 'accepted'])
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No tienes trabajos activos"));
          }

          final docs = snapshot.data!.docs
            ..sort((a, b) {
              final ta = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
              final tb = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
              return tb.compareTo(ta);
            });

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final contractId = docs[index].id;
              final clientName = data['clientName'] ?? "Cliente";
              final category = data['category'] ?? "Servicio";
              final status = data['status'] ?? 'pending';

              Color statusColor;
              switch (status) {
                case 'pending':
                  statusColor = Colors.orange;
                  break;
                case 'accepted':
                  statusColor = Colors.blue;
                  break;
                default:
                  statusColor = Colors.grey;
              }

              return ListTile(
                leading: const Icon(Icons.work),
                title: Text(category),
                subtitle: Text("Cliente: $clientName"),
                trailing: Chip(
                  label: Text(status.toUpperCase()),
                  backgroundColor: statusColor.withOpacity(0.2),
                  labelStyle: TextStyle(color: statusColor),
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    Routes.contractDetail,
                    arguments: {'contractId': contractId},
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
