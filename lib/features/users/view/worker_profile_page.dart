import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/routes.dart';

class WorkerProfilePage extends StatefulWidget {
  final String? workerId;
  const WorkerProfilePage({super.key, required this.workerId});

  @override
  State<WorkerProfilePage> createState() => _WorkerProfilePageState();
}

class _WorkerProfilePageState extends State<WorkerProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 🔹 Obtener promedio de calificaciones
  Future<double> _getAverageRating(String id) async {
    try {
      final snap = await _db
          .collection("worker_ratings")
          .where("workerId", isEqualTo: id)
          .get();

      if (snap.docs.isEmpty) return 0.0;

      final total = snap.docs.fold<int>(
        0,
        (sum, doc) => sum + (doc.data()["rating"] as int? ?? 0),
      );

      return total / snap.docs.length;
    } catch (e) {
      debugPrint("❌ Error al obtener promedio: $e");
      return 0.0;
    }
  }

  /// ✳️ Crear nuevo contrato evitando duplicados
  Future<void> _createContract(Map<String, dynamic> worker) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Debes iniciar sesión para contratar.")),
      );
      return;
    }

    try {
      // Verificar si ya existe un contrato pendiente o activo
      final existing = await _db
          .collection("contracts")
          .where("clientId", isEqualTo: currentUser.uid)
          .where("workerId", isEqualTo: widget.workerId)
          .where("status", whereIn: ["pending", "accepted"])
          .get();

      if (existing.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Ya tienes un contrato activo con este trabajador.")),
        );
        return;
      }

      // Obtener datos del cliente actual
      final clientDoc = await _db.collection("users").doc(currentUser.uid).get();
      final clientData = clientDoc.data() ?? {};

      // Crear contrato
      await _db.collection("contracts").add({
        "clientId": currentUser.uid,
        "clientName": clientData["name"] ?? "Cliente",
        "workerId": widget.workerId,
        "workerName": worker["name"] ?? "Trabajador",
        "category": worker["category"] ?? "Servicio",
        "description": "Contrato generado desde perfil del trabajador",
        "status": "pending",
        "address": clientData["address"] ?? "Sin dirección",
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Solicitud de contrato enviada ✅")),
      );
    } catch (e) {
      debugPrint("❌ Error al crear contrato: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al crear contrato: $e")),
      );
    }
  }

  /// 💬 Ir al chat con el trabajador
  void _goToChat(Map<String, dynamic> worker) {
    Navigator.pushNamed(
      context,
      Routes.chat,
      arguments: {
        "peerId": widget.workerId ?? "",
        "peerName": worker["name"] ?? "Trabajador"
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final workerId = args != null ? args['workerId'] as String? : widget.workerId;

    if (workerId == null || workerId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("Error: ID del trabajador no válido.")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Perfil del Trabajador")),
      body: FutureBuilder<DocumentSnapshot>(
        future: _db.collection("users").doc(workerId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error al cargar datos: ${snapshot.error}"));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
                child: Text("El trabajador no existe o fue eliminado."));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>? ?? {};

          final name = userData["name"] ?? "Trabajador desconocido";
          final category = userData["category"] ?? "Sin categoría";
          final phone = userData["phone"] ?? "Sin teléfono";
          final address = userData["address"] ?? "Sin dirección";

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 2,
                      child: ListTile(
                        leading: const Icon(Icons.person, size: 48, color: Colors.indigo),
                        title: Text(
                          name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(category),
                            Text(address),
                          ],
                        ),
                        trailing: Text(
                          phone,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ⭐ Calificación promedio
                    FutureBuilder<double>(
                      future: _getAverageRating(workerId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final avg = snapshot.data ?? 0.0;
                        return Row(
                          children: [
                            const Text(
                              "Calificación promedio: ",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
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

                    const SizedBox(height: 24),
                    const Text(
                      "Opiniones de clientes:",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    // 📜 Opiniones
                    StreamBuilder<QuerySnapshot>(
                      stream: _db
                          .collection("worker_ratings")
                          .where("workerId", isEqualTo: workerId)
                          .orderBy("createdAt", descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError) {
                          return Text("Error al cargar opiniones: ${snapshot.error}");
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text(
                            "Este trabajador aún no tiene calificaciones.",
                            style: TextStyle(fontStyle: FontStyle.italic),
                          );
                        }

                        final docs = snapshot.data!.docs;

                        return Column(
                          children: docs.map((doc) {
                            final data =
                                doc.data() as Map<String, dynamic>? ?? {};
                            final rating = (data["rating"] ?? 0) as int;
                            final comment =
                                (data["comment"] ?? "Sin comentario") as String;
                            final clientId =
                                (data["clientId"] ?? "Cliente desconocido")
                                    as String;

                            return Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              elevation: 2,
                              margin:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(5, (i) {
                                    return Icon(
                                      i < rating
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                      size: 18,
                                    );
                                  }),
                                ),
                                title: Text(comment),
                                subtitle: Text("Cliente: $clientId"),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // 🧩 Botones inferiores
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.handshake),
                        label: const Text("Contratar"),
                        onPressed: () => _createContract(userData),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text("Chat"),
                        onPressed: () => _goToChat(userData),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.indigo),
                          foregroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
