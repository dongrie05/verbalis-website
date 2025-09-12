import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verbalis')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => context.go('/daily'),
              child: const Text('Jogo diário'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.go('/history'),
              child: const Text('Histórico'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/settings'),
              child: const Text('Definições'),
            ),
          ],
        ),
      ),
    );
  }
}


