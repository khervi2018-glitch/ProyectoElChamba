import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/ratings/repository/ratings_repository.dart';

class RatingPage extends StatefulWidget {
  final String workerId;
  const RatingPage({super.key, required this.workerId});

  @override
  State<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  int _stars = 5;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final me = FirebaseAuth.instance.currentUser?.uid;
    if (me == null) return;
    setState(() => _loading = true);
    try {
      await RatingsRepository().rateWorker(
        workerId: widget.workerId,
        clientId: me,
        stars: _stars,
        comment: _commentCtrl.text.trim().isEmpty ? null : _commentCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gracias por tu calificación')));
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo guardar la calificación')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calificar trabajador')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Elige una calificación'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: List.generate(5, (i) {
                final value = i + 1;
                return ChoiceChip(
                  label: Text('$value ★'),
                  selected: _stars == value,
                  onSelected: (_) => setState(() => _stars = value),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Comentario (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _save,
                icon: const Icon(Icons.save),
                label: _loading
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Guardar'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
