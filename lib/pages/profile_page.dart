import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final String userId; // 👈 recibe el id del cliente
  const ProfilePage({super.key, required this.userId});

  Future<double> _getAverageRating() async {
    final snap = await FirebaseFirestore.instance
        .collection("client_ratings")
        .where("clientId", isEqualTo: userId)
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
      appBar: AppBar(title: const Text("Perfil del Cliente")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection("users").doc(userId).get(),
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
                title: Text(userData?["name"] ?? "Cliente"),
                subtitle: Text(userData?["address"] ?? "Sin dirección"),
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
              const Text("Opiniones de trabajadores:",
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),

              const SizedBox(height: 8),

              // Listado de calificaciones
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("client_ratings")
                    .where("clientId", isEqualTo: userId)
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.data!.docs.isEmpty) {
                    return const Text("Este cliente aún no tiene calificaciones.");
                  }

                  return Column(
                    children: snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final rating = data["rating"] ?? 0;
                      final comment = data["comment"] ?? "";
                      final workerId = data["workerId"] ?? "";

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
                          subtitle: Text("Trabajador: $workerId"),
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
