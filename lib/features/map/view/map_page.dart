import 'package:flutter/material.dart';
import '../../../core/routes.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  // 🔹 Todas las categorías en minúsculas para coincidir con Firestore
  final List<Map<String, dynamic>> _categories = const [
    {'name': 'limpieza', 'icon': Icons.cleaning_services},
    {'name': 'plomería', 'icon': Icons.water_damage},
    {'name': 'electricidad', 'icon': Icons.electrical_services},
    {'name': 'pintura', 'icon': Icons.format_paint},
    {'name': 'carpintería', 'icon': Icons.home_repair_service},
    {'name': 'técnico en soporte ti', 'icon': Icons.support_agent},
    {'name': 'técnico de computadoras', 'icon': Icons.computer},
    {'name': 'técnico informático', 'icon': Icons.memory},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de categorías')),
      body: Column(
        children: [
          const SizedBox(height: 16),
          const Text(
            'Selecciona una categoría:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, i) {
                final cat = _categories[i];
                return InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      Routes.search,
                      arguments: {'category': cat['name']}, // 👈 En minúscula
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.teal.shade50,
                      border: Border.all(color: Colors.teal, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat['icon'], size: 40, color: Colors.teal),
                        const SizedBox(height: 8),
                        Text(
                          // 👇 Mostramos con mayúscula inicial para estética
                          cat['name'][0].toUpperCase() + cat['name'].substring(1),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
