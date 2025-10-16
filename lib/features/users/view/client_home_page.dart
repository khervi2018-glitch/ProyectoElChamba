// 📂 lib/features/users/view/client_home_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/routes.dart';

class ClientHomePage extends StatefulWidget {
  const ClientHomePage({super.key});

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  int pendingCount = 0;
  int acceptedCount = 0;
  int completedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadContractCounts();
  }

  /// 🔹 Cargar resumen de contratos
  Future<void> _loadContractCounts() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final snap = await _db
        .collection('contracts')
        .where('clientId', isEqualTo: user.uid)
        .get();

    int pending = 0, accepted = 0, completed = 0;

    for (var doc in snap.docs) {
      final status = doc['status'] ?? '';
      if (status == 'pending') pending++;
      if (status == 'accepted') accepted++;
      if (status == 'completed') completed++;
    }

    setState(() {
      pendingCount = pending;
      acceptedCount = accepted;
      completedCount = completed;
    });
  }

  /// 🗺 Ir al mapa
  void _goToMap() {
    Navigator.pushNamed(context, Routes.map);
  }

  /// 🔍 Buscar trabajadores
  void _goToSearch() {
    Navigator.pushNamed(context, Routes.search);
  }

  /// 📜 Historial de contratos
  void _goToContracts() {
    Navigator.pushNamed(context, Routes.clientContracts);
  }

  /// 👤 Ver perfil
  void _goToProfile() {
    final user = _auth.currentUser;
    if (user != null) {
      Navigator.pushNamed(context, Routes.clientProfile,
          arguments: {"clientId": user.uid});
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inicio Cliente"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadContractCounts,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text("Inicia sesión nuevamente"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Resumen de contratos",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),

                  // 🟠🔵🟢 Chips de estado
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _statusChip("Pendientes", pendingCount, Colors.orange),
                      _statusChip("Aceptados", acceptedCount, Colors.blue),
                      _statusChip("Finalizados", completedCount, Colors.green),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "Accesos rápidos",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.indigo),
                  ),
                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      _homeButton(
                        icon: Icons.map,
                        label: "Mapa",
                        color: Colors.indigo,
                        onTap: _goToMap,
                      ),
                      _homeButton(
                        icon: Icons.search,
                        label: "Buscar trabajadores",
                        color: Colors.blue,
                        onTap: _goToSearch,
                      ),
                      _homeButton(
                        icon: Icons.assignment,
                        label: "Mis contratos",
                        color: Colors.teal,
                        onTap: _goToContracts,
                      ),
                      _homeButton(
                        icon: Icons.person,
                        label: "Mi perfil",
                        color: Colors.deepPurple,
                        onTap: _goToProfile,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  /// 🎨 Widget chip de estado
  Widget _statusChip(String label, int count, Color color) {
    return Chip(
      backgroundColor: color.withOpacity(0.1),
      label: Text(
        "$label: $count",
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      avatar: CircleAvatar(
        backgroundColor: color,
        radius: 6,
      ),
    );
  }

  /// 🎨 Widget botón de acceso rápido
  Widget _homeButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color.withOpacity(0.5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 38),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
