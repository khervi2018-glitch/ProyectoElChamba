// 📂 lib/features/contracts/view/contract_detail_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/routes.dart';

class ContractDetailPage extends StatefulWidget {
  final String contractId;
  const ContractDetailPage({super.key, required this.contractId});

  @override
  State<ContractDetailPage> createState() => _ContractDetailPageState();
}

class _ContractDetailPageState extends State<ContractDetailPage> {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  bool _saving = false;
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();

  /// 🎨 Color según estado
  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.teal;
    }
  }

  /// 🏷️ Texto legible
  String _statusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return "Pendiente";
      case 'accepted':
        return "Aceptado";
      case 'completed':
        return "Finalizado";
      case 'rejected':
        return "Rechazado";
      case 'cancelled':
        return "Cancelado";
      default:
        return "Desconocido";
    }
  }

  /// 💬 Ir al chat
  void _goToChat(String peerId, String peerName) {
    Navigator.pushNamed(
      context,
      Routes.chat,
      arguments: {"peerId": peerId, "peerName": peerName},
    );
  }

  /// 🔁 Actualizar estado del contrato
  Future<void> _updateStatus(String newStatus) async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      await _db.collection("contracts").doc(widget.contractId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Estado actualizado a ${_statusLabel(newStatus)}")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error al actualizar: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  /// ⭐ Guardar calificación
  Future<void> _saveRating(String role, Map<String, dynamic> contract) async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona una calificación ⭐")),
      );
      return;
    }

    try {
      setState(() => _saving = true);
      final collection = (role == "worker") ? "client_ratings" : "worker_ratings";

      await _db.collection(collection).add({
        "contractId": widget.contractId,
        "clientId": contract['clientId'],
        "workerId": contract['workerId'],
        "rating": _rating,
        "comment": _commentController.text.trim(),
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Calificación guardada correctamente.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error al guardar calificación: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle del contrato"),
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _db.collection("contracts").doc(widget.contractId).snapshots(),
        builder: (context, contractSnap) {
          if (contractSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!contractSnap.hasData || !contractSnap.data!.exists) {
            return const Center(child: Text("Contrato no encontrado."));
          }

          final contract =
              contractSnap.data!.data() as Map<String, dynamic>? ?? {};
          final status = contract['status'] ?? "desconocido";
          final color = _statusColor(status);

          final isWorker = currentUser?.uid == contract['workerId'];
          final clientId = contract['clientId'];
          final workerId = contract['workerId'];

          // 🔹 Streams en tiempo real de usuarios asociados
          final clientStream =
              _db.collection("users").doc(clientId).snapshots();
          final workerStream =
              _db.collection("users").doc(workerId).snapshots();

          return StreamBuilder<DocumentSnapshot>(
            stream: isWorker ? clientStream : workerStream,
            builder: (context, userSnap) {
              if (userSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final userData = userSnap.data?.data() as Map<String, dynamic>? ?? {};
              final name = userData['name'] ?? (isWorker ? "Cliente" : "Trabajador");
              final phone = userData['phone'] ?? "Sin teléfono";
              final address = userData['address'] ?? "Sin dirección";
              final category = contract['category'] ?? "Servicio";

              return Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    _infoCard(
                      icon: isWorker ? Icons.person : Icons.handyman,
                      title: name,
                      subtitle: isWorker ? address : category,
                      trailing: phone,
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.description),
                      title: Text(category),
                      subtitle:
                          Text(contract['description'] ?? "Sin descripción"),
                      trailing: Chip(
                        label: Text(_statusLabel(status)),
                        backgroundColor: color.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildActions(isWorker, status, contract, userData),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 🧩 Tarjeta de información
  Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String trailing,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Text(trailing),
      ),
    );
  }

  /// ⚙️ Acciones dinámicas con actualización en vivo
  Widget _buildActions(bool isWorker, String? status,
      Map<String, dynamic> contract, Map<String, dynamic> userData) {
    if (isWorker) {
      switch (status) {
        case 'pending':
          return Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _updateStatus("accepted"),
                  icon: const Icon(Icons.check),
                  label: const Text("Aceptar"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _updateStatus("rejected"),
                  icon: const Icon(Icons.close),
                  label: const Text("Rechazar"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          );

        case 'accepted':
          return Column(
            children: [
              ElevatedButton.icon(
                onPressed: () =>
                    _goToChat(contract['clientId'], userData['name'] ?? "Cliente"),
                icon: const Icon(Icons.chat),
                label: const Text("Ir al chat"),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => _updateStatus("completed"),
                icon: const Icon(Icons.flag),
                label: const Text("Finalizar trabajo"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          );

        case 'completed':
          return _ratingForm("worker", contract);
      }
    } else {
      // 👤 Cliente
      switch (status) {
        case 'accepted':
          return ElevatedButton.icon(
            onPressed: () =>
                _goToChat(contract['workerId'], userData['name'] ?? "Trabajador"),
            icon: const Icon(Icons.chat),
            label: const Text("Chatear con trabajador"),
          );
        case 'completed':
          return _ratingForm("client", contract);
      }
    }
    return const SizedBox.shrink();
  }

  /// ⭐ Formulario de calificación
  Widget _ratingForm(String role, Map<String, dynamic> contract) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          role == "worker"
              ? "Contrato finalizado. Califica al cliente:"
              : "Contrato finalizado. Califica al trabajador:",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(5, (i) {
            final starIndex = i + 1;
            return IconButton(
              icon: Icon(
                _rating >= starIndex ? Icons.star : Icons.star_border,
                color: Colors.amber,
              ),
              onPressed: () => setState(() => _rating = starIndex),
            );
          }),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _commentController,
          decoration: const InputDecoration(
            hintText: "Escribe un comentario...",
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _saving ? null : () => _saveRating(role, contract),
          icon: const Icon(Icons.save),
          label:
              _saving ? const Text("Guardando...") : const Text("Guardar calificación"),
        ),
      ],
    );
  }
}
