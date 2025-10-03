// lib/pages/contracts_list_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ContractsListPage extends StatelessWidget {
  const ContractsListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final _firestore = FirebaseFirestore.instance;
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Debes iniciar sesión para ver tus contratos.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mis contratos')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('contracts')
            .where('clientId', isEqualTo: currentUser.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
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

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final job = data['details']?['job'] ?? data['job'] ?? 'N/D';
              final workerName = data['workerName'] ?? data['workerId'] ?? 'Trabajador';
              final status = data['status'] ?? 'pending';
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.work, color: Colors.blue),
                  title: Text(job, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Trabajador: $workerName\nEstado: $status\nCreado: ${createdAt ?? ''}'),
                  isThreeLine: true,
                  trailing: ElevatedButton(
                    child: const Text('Ver'),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/contract_detail',
                        arguments: {'contractId': doc.id},
                      );
                    },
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
