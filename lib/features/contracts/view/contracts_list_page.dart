import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/routes.dart';

class ContractsListPage extends StatefulWidget {
  const ContractsListPage({super.key});

  @override
  State<ContractsListPage> createState() => _ContractsListPageState();
}

class _ContractsListPageState extends State<ContractsListPage> {
  String _selectedStatus = "todos";

  /// 🧩 Obtener contratos según filtro de estado
  Stream<QuerySnapshot> _getContractsStream() {
    final collection = FirebaseFirestore.instance
        .collection("contracts")
        .orderBy("createdAt", descending: true);

    if (_selectedStatus == "todos") {
      return collection.snapshots();
    } else {
      return collection
          .where("status", isEqualTo: _selectedStatus)
          .snapshots();
    }
  }

  /// 🎨 Mapeo de estados legibles
  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return "Pendiente";
      case "accepted":
        return "Aceptado";
      case "completed":
        return "Finalizado";
      case "rejected":
        return "Rechazado";
      default:
        return "Desconocido";
    }
  }

  /// 🎨 Color por estado
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "accepted":
        return Colors.blue;
      case "completed":
        return Colors.green;
      case "rejected":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// 🧮 Opciones de filtro de estado
  final List<Map<String, dynamic>> _filters = const [
    {"label": "Todos", "value": "todos"},
    {"label": "Pendientes", "value": "pending"},
    {"label": "Aceptados", "value": "accepted"},
    {"label": "Finalizados", "value": "completed"},
    {"label": "Rechazados", "value": "rejected"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de Contratos"),
        backgroundColor: Colors.indigo,
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedStatus,
            icon: const Icon(Icons.filter_alt),
            onSelected: (value) {
              setState(() {
                _selectedStatus = value;
              });
            },
            itemBuilder: (context) {
              return _filters
                  .map((filter) => PopupMenuItem<String>(
                        value: filter["value"],
                        child: Text(filter["label"]),
                      ))
                  .toList();
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getContractsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No se encontraron contratos."));
          }

          final contracts = snapshot.data!.docs;

          return ListView.builder(
            itemCount: contracts.length,
            itemBuilder: (context, i) {
              final data = contracts[i].data() as Map<String, dynamic>;
              final id = contracts[i].id;
              final clientName = data['clientName'] ?? 'Cliente desconocido';
              final workerName = data['workerName'] ?? 'Trabajador desconocido';
              final category = data['category'] ?? 'Servicio';
              final status = data['status'] ?? 'Desconocido';

              final timestamp = data['createdAt'];
              final createdAt = timestamp is Timestamp
                  ? timestamp.toDate()
                  : DateTime.now();

              return Card(
                elevation: 2,
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Icon(Icons.assignment, color: _statusColor(status)),
                  title: Text(
                    "$clientName → $workerName",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "$category\n${_statusLabel(status)} | ${createdAt.day}/${createdAt.month}/${createdAt.year}",
                  ),
                  trailing: Chip(
                    label: Text(_statusLabel(status)),
                    backgroundColor: _statusColor(status).withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      Routes.contractDetail,
                      arguments: {'contractId': id},
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
