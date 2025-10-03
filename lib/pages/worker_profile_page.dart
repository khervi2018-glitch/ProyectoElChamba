import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WorkerProfilePage extends StatelessWidget {
  final String workerId; // 👈 recibe el id del trabajador
  const WorkerProfilePage({super.key, required this.workerId});

  Future<double> _getAverageRating() async {
    final snap = await FirebaseFirestore.instance
        .collection("worker_ratings") // 👈 colección distinta a client_ratings
        .where("workerId", isEqualTo: workerId)
        .get();

    if (snap.docs.isEmpty) return 0.0;

    final total = snap.docs.fold<int>(
      0,
      (sum, doc) => sum + (doc["rating"] as int? ?? 0),
    );

    return total / snap.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Perfil del Trabajador")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection("users").doc(workerId).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>?;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                leading: const Icon(Icons.person, size: 40),
                title: Text(userData?["name"] ?? "Trabajador"),
                subtitle: Text(userData?["category"] ?? "Categoría no definida"),
                trailing: Text(userData?["phone"] ?? ""),
              ),
              const Divider(),

              // ⭐ Promedio de calificación
              FutureBuilder<double>(
                future: _getAverageRating(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final avg = snapshot.data!;
                  return Row(
                    children: [
                      Text("Calificación promedio: ",
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      ...List.generate(5, (i) {
                        return Icon(
                          i < avg ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        );
                      }),
                      Text(" (${avg.toStringAsFixed(1)})"),
                    ],
                  );
                },
              ),

              const SizedBox(height: 16),
              const Text("Opiniones de clientes:",
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),

              const SizedBox(height: 8),

              // Listado de calificaciones
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("worker_ratings")
                    .where("workerId", isEqualTo: workerId)
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.data!.docs.isEmpty) {
                    return const Text("Este trabajador aún no tiene calificaciones.");
                  }

                  return Column(
                    children: snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final rating = data["rating"] ?? 0;
                      final comment = data["comment"] ?? "";
                      final clientId = data["clientId"] ?? "";

                      return Card(
                        child: ListTile(
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (i) {
                              return Icon(
                                i < rating ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 18,
                              );
                            }),
                          ),
                          title: Text(comment.isNotEmpty
                              ? comment
                              : "Sin comentario"),
                          subtitle: Text("Cliente: $clientId"),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
