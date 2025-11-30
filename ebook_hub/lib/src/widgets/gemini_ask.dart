import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class GeminiAsk extends StatelessWidget {
  const GeminiAsk({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      shape: const CircleBorder(),
      backgroundColor: const Color(0xFF6366F1),
      onPressed: () => context.push('/chat'),
      child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
    );
  }
}
