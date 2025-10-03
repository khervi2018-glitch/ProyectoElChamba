import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RatingPage extends StatefulWidget {
  final String workerId;

  const RatingPage({super.key, required this.workerId});

  @override
  State<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  double _rating = 0.0;
  final TextEditingController _commentController = TextEditingController();

  // 🔥 Método para guardar en Firebase
  Future<void> _submitRating() async {
    try {
      await FirebaseFirestore.instance.collection("ratings").add({
        "workerId": widget.workerId,
        "rating": _rating,
        "comment": _commentController.text,
        "timestamp": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⭐ Calificación guardada con éxito")),
      );

      setState(() {
        _rating = 0.0;
        _commentController.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al guardar: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calificar trabajador")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text("Selecciona tu calificación:", style: TextStyle(fontSize: 18)),

            // ⭐ Botones de estrellas
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = index + 1.0;
                    });
                  },
                );
              }),
            ),

            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: "Comentario (opcional)",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _rating > 0 ? _submitRating : null,
              child: const Text("Enviar Calificación"),
            ),
          ],
        ),
      ),
    );
  }
}
