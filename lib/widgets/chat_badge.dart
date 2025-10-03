import 'package:flutter/material.dart';

class ChatBadge extends StatelessWidget {
  final int count;
  final VoidCallback onPressed;
  final String label;

  const ChatBadge({
    super.key,
    required this.count,
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ElevatedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.chat),
          label: Text(label),
        ),
        if (count > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
