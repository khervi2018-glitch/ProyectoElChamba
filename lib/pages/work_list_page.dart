import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_page.dart';
import 'worker_profile_page.dart';

class WorkersListPage extends StatelessWidget {
  const WorkersListPage({super.key});

  Future<void> _openChat(BuildContext context, Map<String, dynamic> worker) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatPage(
          peerId: worker['uid'],
          peerName: worker['name'] ?? "Trabajador",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trabajadores disponibles")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .where("role", isEqualTo: "trabajador")
            .snapshots(),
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
            itemBuilder: (context, index) {
              final worker = workers[index].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.blue),
                  title: Text(worker['name'] ?? 'Sin nombre'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Categoría: ${worker['category'] ?? 'N/A'}"),
                      if (worker['averageRating'] != null)
                        Text("⭐ ${worker['averageRating'].toStringAsFixed(1)}"),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chat, color: Colors.green),
                        onPressed: () => _openChat(context, worker),
                      ),
                      IconButton(
                        icon: const Icon(Icons.info, color: Colors.orange),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  WorkerProfilePage(workerId: worker['uid']),
                            ),
                          );
                        },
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
