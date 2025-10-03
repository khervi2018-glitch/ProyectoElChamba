import 'package:flutter/material.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  final List<Map<String, dynamic>> _categories = const [
    {'name': 'Limpieza', 'icon': Icons.cleaning_services},
    {'name': 'Plomería', 'icon': Icons.water_damage},
    {'name': 'Electricidad', 'icon': Icons.electrical_services},
    {'name': 'Pintura', 'icon': Icons.format_paint},
    {'name': 'Carpintería', 'icon': Icons.home_repair_service},
    // 👇 Nuevas categorías
    {'name': 'Técnico en soporte TI', 'icon': Icons.support_agent},
    {'name': 'Técnico de computadoras', 'icon': Icons.computer},
    {'name': 'Técnico informático', 'icon': Icons.memory},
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
                      '/search',
                      arguments: {'category': cat['name']},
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
                          cat['name'],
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
