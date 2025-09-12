import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/core/usecases/check_guess.dart';

class DailyPage extends ConsumerStatefulWidget {
  const DailyPage({super.key});

  @override
  ConsumerState<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends ConsumerState<DailyPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(puzzleControllerProvider.notifier).loadDaily(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(puzzleControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Jogo diário')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (s) => Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: s.puzzle.words
                  .map((w) => FilterChip(
                        selected: s.selected.contains(w),
                        onSelected: (_) => ref
                            .read(puzzleControllerProvider.notifier)
                            .toggleSelection(w),
                        label: Text(w),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final result =
                    ref.read(puzzleControllerProvider.notifier).submitSelection();
                if (result.status == CheckStatus.nearMiss) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Quase! 3/4 corretas.')),
                  );
                }
              },
              child: const Text('Submeter'),
            ),
          ],
        ),
      ),
    );
  }
}


