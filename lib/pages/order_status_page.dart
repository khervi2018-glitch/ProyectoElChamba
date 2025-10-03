import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderStatusPage extends StatelessWidget {
  final String orderId;
  const OrderStatusPage({super.key, required this.orderId});

  Future<void> _update(String status) async {
    await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final docRef = FirebaseFirestore.instance.collection('orders').doc(orderId);
    return Scaffold(
      appBar: AppBar(title: const Text('Estado del Servicio')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: docRef.snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!.data() ?? {};
          final status = data['status'] as String? ?? 'pendiente';

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Estado actual'),
                  subtitle: Text(status.toUpperCase()),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(onPressed: () => _update('pendiente'), child: const Text('Pendiente')),
                    ElevatedButton(onPressed: () => _update('en_camino'), child: const Text('En camino')),
                    ElevatedButton(onPressed: () => _update('llegado'), child: const Text('Llegado')),
                    ElevatedButton(
                      onPressed: () => _update('cancelado'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Cancelar'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('** En un sprint siguiente puedes restringir quién puede cambiar estados (trabajador/cliente) **'),
              ],
            ),
          );
        },
      ),
    );
  }
}
