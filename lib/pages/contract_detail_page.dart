import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ContractDetailPage extends StatefulWidget {
  final String contractId;
  const ContractDetailPage({super.key, required this.contractId});

  @override
  State<ContractDetailPage> createState() => _ContractDetailPageState();
}

class _ContractDetailPageState extends State<ContractDetailPage> {
  final _db = FirebaseFirestore.instance;
  Map<String, dynamic>? _contract;
  Map<String, dynamic>? _client;
  bool _loading = true;

  // ⭐ control de calificación
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool _savingRating = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final cDoc =
          await _db.collection("contracts").doc(widget.contractId).get();
      if (!cDoc.exists) return;
      _contract = cDoc.data();

      final clientId = _contract?['clientId'];
      if (clientId != null) {
        final clientDoc = await _db.collection("users").doc(clientId).get();
        _client = clientDoc.data();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al cargar contrato: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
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

  Color _statusColor(String? status) {
    switch (status) {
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

  Future<void> _updateStatus(String newStatus) async {
    try {
      await _db.collection("contracts").doc(widget.contractId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      setState(() {
        _contract?['status'] = newStatus;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Estado actualizado a ${_statusLabel(newStatus)}")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al actualizar: $e")),
        );
      }
    }
  }

  Future<void> _saveRating() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona una calificación")),
      );
      return;
    }

    try {
      setState(() => _savingRating = true);
      await _db.collection("client_ratings").add({
        "contractId": widget.contractId,
        "clientId": _contract?['clientId'],
        "workerId": _contract?['workerId'],
        "rating": _rating,
        "comment": _commentController.text.trim(),
        "createdAt": FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Calificación guardada")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al guardar calificación: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _savingRating = false);
    }
  }

  void _goToChat() {
    Navigator.pushNamed(context, "/chat", arguments: {
      "peerId": _contract?['clientId'],
      "peerName": _client?['name'] ?? "Cliente",
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_contract == null) {
      return const Scaffold(body: Center(child: Text("Contrato no encontrado")));
    }

    final status = _contract?['status'];
    final chip = Chip(
      label: Text(_statusLabel(status)),
      backgroundColor: _statusColor(status).withOpacity(0.2),
      labelStyle: TextStyle(
          color: _statusColor(status), fontWeight: FontWeight.bold),
      side: BorderSide(color: _statusColor(status)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Detalle del contrato")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(_client?['name'] ?? "Cliente desconocido"),
              subtitle: Text(_client?['address'] ?? "Sin dirección"),
              trailing: Text(_client?['phone'] ?? ""),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.home_repair_service),
              title: Text(_contract?['category'] ?? "Servicio"),
              subtitle: Text("Estado: ${_statusLabel(status)}"),
              trailing: chip,
            ),
            const SizedBox(height: 16),
            _buildActions(status),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(String? status) {
    switch (status) {
      case 'pending':
        return Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _updateStatus("accepted"),
                icon: const Icon(Icons.check),
                label: const Text("Aceptar"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _updateStatus("rejected"),
                icon: const Icon(Icons.close),
                label: const Text("Rechazar"),
              ),
            ),
          ],
        );

      case 'accepted':
        return Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _goToChat,
                icon: const Icon(Icons.chat),
                label: const Text("Ir al chat"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _updateStatus("completed"),
                icon: const Icon(Icons.flag),
                label: const Text("Finalizar"),
              ),
            ),
          ],
        );

      case 'completed':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Contrato finalizado. Califica al cliente:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Estrellas
            Row(
              children: List.generate(5, (i) {
                final starIndex = i + 1;
                return IconButton(
                  icon: Icon(
                    _rating >= starIndex ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() => _rating = starIndex);
                  },
                );
              }),
            ),
            const SizedBox(height: 8),

            // Comentario
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: "Escribe un comentario...",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),

            // Guardar
            ElevatedButton.icon(
              onPressed: _savingRating ? null : _saveRating,
              icon: const Icon(Icons.save),
              label: _savingRating
                  ? const Text("Guardando...")
                  : const Text("Guardar calificación"),
            ),
          ],
        );

      case 'rejected':
        return const Text(
          "Contrato rechazado.",
          style: TextStyle(fontStyle: FontStyle.italic),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
