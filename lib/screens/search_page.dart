import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late GoogleMapController mapController;

  // Punto inicial (ejemplo: Plaza Mayor de Lima)
  final LatLng _center = const LatLng(-12.046374, -77.042793);

  // Controlador del buscador
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buscar trabajadores"),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // 🔍 Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Ej: limpieza, niñera, jardinero...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 📍 Mapa
          Expanded(
            flex: 2,
            child: GoogleMap(
              onMapCreated: (GoogleMapController controller) {
                mapController = controller;
              },
              initialCameraPosition: CameraPosition(
                target: _center,
                zoom: 13.0,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId("default"),
                  position: _center,
                  infoWindow: const InfoWindow(
                    title: "Ejemplo trabajador",
                    snippet: "Servicio: Limpieza",
                  ),
                ),
              },
            ),
          ),

          // 📋 Lista de resultados (por ahora estática)
          Expanded(
            flex: 1,
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.person),
                  title: Text("Ana Pérez"),
                  subtitle: Text("Servicio: Limpieza - 2km"),
                ),
                ListTile(
                  leading: Icon(Icons.person),
                  title: Text("Carlos Gómez"),
                  subtitle: Text("Servicio: Jardinería - 4km"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
