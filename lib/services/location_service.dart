import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:location/location.dart';

class LocationService {
  final Location _location = Location();
  StreamSubscription<LocationData>? _locationSubscription;

  Future<void> startTracking() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Pedir permisos de ubicación
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) return;
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    // Escuchar cambios de ubicación en tiempo real
    _locationSubscription = _location.onLocationChanged.listen((locationData) async {
      if (locationData.latitude != null && locationData.longitude != null) {
        await FirebaseFirestore.instance.collection('locations').doc(user.uid).set({
          'lat': locationData.latitude,
          'lng': locationData.longitude,
          'workerName': user.displayName ?? 'Trabajador',
          'timestamp': FieldValue.serverTimestamp(), // Guardar la última actualización
        }, SetOptions(merge: true));
      }
    });
  }

  Future<void> stopTracking() async {
    await _locationSubscription?.cancel();
    _locationSubscription = null;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('locations').doc(user.uid).update({
        'timestamp': FieldValue.serverTimestamp(), // última marca antes de desconectarse
      });
    }
  }
}
