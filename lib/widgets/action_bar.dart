import 'package:flutter/material.dart';

class ActionBar extends StatelessWidget {
  final VoidCallback onSubmit;
  final VoidCallback onHint;
  final bool canSubmit;

  const ActionBar({super.key, required this.onSubmit, required this.onHint, required this.canSubmit});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton(
          onPressed: canSubmit ? onSubmit : null,
          child: const Text('Submeter'),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: onHint,
          child: const Text('Dica'),
        ),
      ],
    );
  }
}


