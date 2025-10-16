import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/rating_model.dart';

class RatingPage extends StatelessWidget {
  final String userId; // Puede ser trabajador o cliente
  const RatingPage({super.key, required this.userId});

  /// 🔍 Detecta si es trabajador o cliente según la data de Firestore
  Future<String> _detectRole(String userId) async {
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    if (!userDoc.exists) return 'worker'; // fallback
    final role = userDoc.data()?['role']?.toString().toLowerCase() ?? 'worker';
    return (role == 'cliente' || role == 'client') ? 'client' : 'worker';
  }

  /// 📡 Devuelve stream de calificaciones dependiendo del rol
  Stream<List<RatingModel>> _getRatings(String role) {
    final collection =
        (role == 'worker') ? 'worker_ratings' : 'client_ratings';
    final field = (role == 'worker') ? 'workerId' : 'clientId';

    return FirebaseFirestore.instance
        .collection(collection)
        .where(field, isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                RatingModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  double _average(List<RatingModel> ratings) {
    if (ratings.isEmpty) return 0.0;
    final total = ratings.fold<int>(0, (sum, r) => sum + r.score);
    return total / ratings.length;
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final isOwnProfile = currentUser?.uid == userId;

    return FutureBuilder<String>(
      future: _detectRole(userId),
      builder: (context, roleSnap) {
        if (!roleSnap.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final role = roleSnap.data!;
        final isWorker = role == 'worker';
        final title = isOwnProfile
            ? "Mis calificaciones"
            : isWorker
                ? "Calificaciones del trabajador"
                : "Calificaciones del cliente";

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            backgroundColor: Colors.indigo,
          ),
          body: StreamBuilder<List<RatingModel>>(
            stream: _getRatings(role),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              final ratings = snapshot.data ?? [];

              if (ratings.isEmpty) {
                return const Center(
                  child: Text("Aún no hay calificaciones registradas."),
                );
              }

              final avg = _average(ratings);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ⭐ Promedio general
                  Card(
                    color: Colors.indigo.shade50,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 20),
                      child: Column(
                        children: [
                          const Text("Calificación promedio",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              return Icon(
                                i < avg ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 28,
                              );
                            }),
                          ),
                          const SizedBox(height: 6),
                          Text("${avg.toStringAsFixed(1)} / 5",
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🗒️ Lista de reseñas individuales
                  ...ratings.map((r) {
                    final reviewer = isWorker
                        ? "Cliente: ${r.clientId}"
                        : "Trabajador: ${r.workerId}";
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 2,
                      child: ListTile(
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(5, (i) {
                            return Icon(
                              i < r.score ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 20,
                            );
                          }),
                        ),
                        title: Text(r.comment?.isNotEmpty == true
                            ? r.comment!
                            : "Sin comentario"),
                        subtitle: Text(reviewer,
                            style: const TextStyle(fontSize: 13)),
                        trailing: Text(
                          "${r.createdAt.day}/${r.createdAt.month}/${r.createdAt.year}",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
