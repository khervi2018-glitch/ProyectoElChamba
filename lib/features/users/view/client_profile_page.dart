import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/routes.dart';

class ClientProfilePage extends StatefulWidget {
  final String? clientId;

  const ClientProfilePage({super.key, required this.clientId});

  @override
  State<ClientProfilePage> createState() => _ClientProfilePageState();
}

class _ClientProfilePageState extends State<ClientProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ✅ Obtiene el promedio de calificación del cliente
  Future<double> _getAverageRating(String id) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection("client_ratings")
          .where("clientId", isEqualTo: id)
          .get();

      if (snap.docs.isEmpty) return 0.0;

      final total = snap.docs.fold<int>(
        0,
        (sum, doc) => sum + (doc.data()["rating"] as int? ?? 0),
      );

      return total / snap.docs.length;
    } catch (e) {
      debugPrint("❌ Error al obtener promedio de calificación: $e");
      return 0.0;
    }
  }

  /// ✅ Redirige al chat
  void _goToChat(Map<String, dynamic> client) {
    if (widget.clientId == null) return;
    Navigator.pushNamed(
      context,
      Routes.chat,
      arguments: {
        "peerId": widget.clientId!,
        "peerName": client["name"] ?? "Cliente",
      },
    );
  }

  /// ✅ Redirige al historial de contratos del cliente
  void _goToContracts() {
    Navigator.pushNamed(context, Routes.clientContracts);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clientId == null || widget.clientId!.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text("Error: ID del cliente no válido."),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Perfil del Cliente")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("users")
            .doc(widget.clientId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
                child: Text("Error al cargar datos: ${snapshot.error}"));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
                child: Text("El cliente no existe o fue eliminado."));
          }

          final userData =
              snapshot.data!.data() as Map<String, dynamic>? ?? {};

          final name = userData["name"] ?? "Cliente desconocido";
          final phone = userData["phone"] ?? "Sin teléfono";
          final address = userData["address"] ?? "Dirección no registrada";

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person,
                          size: 48, color: Colors.indigo),
                      title: Text(
                        name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(address),
                        ],
                      ),
                      trailing: Text(
                        phone,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    const Divider(),

                    // ⭐ Promedio de calificación
                    FutureBuilder<double>(
                      future: _getAverageRating(widget.clientId!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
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

                    const SizedBox(height: 16),
                    const Text(
                      "Opiniones de trabajadores:",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("client_ratings")
                          .where("clientId", isEqualTo: widget.clientId)
                          .orderBy("createdAt", descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError) {
                          return Text(
                              "Error al cargar opiniones: ${snapshot.error}");
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text(
                            "Este cliente aún no tiene calificaciones.",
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
                            final workerId =
                                (data["workerId"] ?? "Trabajador desconocido")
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
                                subtitle: Text("Trabajador: $workerId"),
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.history),
                        label: const Text("Ver contratos"),
                        onPressed: _goToContracts,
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
