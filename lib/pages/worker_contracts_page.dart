// lib/pages/worker_contracts_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WorkerContractsPage extends StatelessWidget {
  const WorkerContractsPage({Key? key}) : super(key: key);

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
      case 'in_progress':
        return Colors.blue;
      case 'on_the_way':
      case 'en_camino':
        return Colors.indigo;
      case 'arrived':
      case 'llegado':
        return Colors.green;
      case 'completed':
      case 'done':
        return Colors.greenAccent;
      case 'cancelled':
      case 'canceled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatTimestamp(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Debes iniciar sesión para ver tus contratos.')),
      );
    }

    final firestore = FirebaseFirestore.instance;
    final stream = firestore
        .collection('contracts')
        .where('workerId', isEqualTo: currentUser.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Contratos asignados')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No tienes contratos todavía.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              final details = (data['details'] is Map) ? Map<String, dynamic>.from(data['details']) : <String, dynamic>{};
              final job = details['job'] ?? data['job'] ?? 'Servicio';
              final clientName = data['clientName'] ?? data['clientId'] ?? 'Cliente';
              final status = (data['status'] ?? 'pending').toString();
              final createdAt = _formatTimestamp(data['createdAt'] as Timestamp?);

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  leading: CircleAvatar(
                    backgroundColor: _statusColor(status),
                    child: Text(clientName.isNotEmpty ? clientName[0].toUpperCase() : 'C'),
                  ),
                  title: Text(job, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Cliente: $clientName'),
                      const SizedBox(height: 2),
                      Text('Creado: $createdAt'),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(
                        label: Text(status, style: const TextStyle(color: Colors.white)),
                        backgroundColor: _statusColor(status),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/contract_detail',
                              arguments: {'contractId': doc.id},
                            );
                          },
                          child: const Text('Ver'),
                        ),
                      ),
                    ],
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
