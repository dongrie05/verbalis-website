import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/core/usecases/check_guess.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.homeDaily)),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton(
                  onPressed: () {
                    final result = ref
                        .read(puzzleControllerProvider.notifier)
                        .submitSelection();
                    if (result.status == CheckStatus.nearMiss) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(t.nearMiss)),
                      );
                    }
                  },
                  child: Text(t.submit),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    final hint = s.puzzle.hints.isNotEmpty ? s.puzzle.hints.first : '';
                    if (hint.isNotEmpty) {
                      ref.read(puzzleControllerProvider.notifier).markHintUsed();
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('${t.hint}: $hint')));
                    }
                  },
                  child: Text(t.hint),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: t.share,
                  onPressed: () async {
                    final share = ref.read(shareServiceProvider);
                    await ref.read(puzzleControllerProvider.notifier).shareResult(share);
                  },
                  icon: const Icon(Icons.share),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}


