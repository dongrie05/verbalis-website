2025-09-12T09:40:00Z — Step 1: Initialize Flutter repo and dependencies

Files created/modified:
- pubspec.yaml (add dependencies, SDK range, assets)
- lib/main.dart (Material 3, pt-PT localizations)
- README.md (basic quickstart and CI placeholder)

Notes:
- Flutter 3.35.3 stable, Dart 3.9.2. SDK set to ">=3.9.0 <4.0.0".
  Adjusted to ^3.9.0 per pub recommendation. Pinned intl to ^0.20.2 for SDK pin.

2025-09-12T09:45:00Z — Step 2: Configure analysis options (strict)

Files modified:
- analysis_options.yaml (enable stricter rules, exclude generated code)

Result:
- flutter analyze returns 0 issues by default.

2025-09-12T09:55:00Z — Step 3: Implement models + Hive adapters

Files created/modified:
- lib/core/models/puzzle.dart
- lib/core/models/group.dart
- lib/core/models/history_entry.dart
- lib/core/models/puzzle_meta.dart
- lib/core/models/puzzle_state.dart
- Generated *.g.dart via build_runner

Resumo:
- Modelos com @HiveType e fields; adapters gerados com build_runner.

2025-09-12T10:00:00Z — Step 4: Diacritics normalize

Files created:
- lib/core/utils/diacritics.dart

Resumo:
- Função normalize remove diacríticos e faz lowercase apenas para comparações.

2025-09-12T10:10:00Z — Step 5: Usecases e validators

Files created:
- lib/core/usecases/check_guess.dart
- lib/core/usecases/use_hint.dart
- lib/core/usecases/fetch_daily_puzzle.dart
- lib/core/usecases/validators.dart

Resumo:
- checkGuess com estados (correct/near-miss/wrong), useHint, fetchDailyPuzzle de assets e validadores para estrutura do puzzle.

2025-09-12T10:20:00Z — Step 6: Repository e providers

Files created:
- lib/core/repositories/puzzle_repository.dart
- lib/core/providers/puzzle_controller.dart

Resumo:
- Repositório com cache Hive; provider com StateNotifier, seleção e submissão, init Hive.

2025-09-12T10:35:00Z — Step 7-9: UI, widgets e assets

Files created/modified:
- lib/pages/home_page.dart, daily_page.dart, puzzle_page.dart, history_page.dart, settings_page.dart
- lib/widgets/word_tile.dart, action_bar.dart, mosaic_share.dart
- lib/main.dart (GoRouter + ProviderScope)
- assets/puzzles/pt-PT/* (10 ficheiros, inclui 2025-09-10-ptPT-001.json)

Resumo:
- Esqueleto UI Material 3, navegação, Semantics em WordTile, assets adicionados.

2025-09-12T10:45:00Z — Step 10: Persistência Hive

Files modified:
- lib/core/providers/puzzle_controller.dart

Resumo:
- Guarda progresso e histórico; inicializa progresso ao carregar; atualiza após submissões.

2025-09-12T11:10:00Z — Step 11-13: Comportamentos UI, partilha e i18n

Files created/modified:
- lib/core/services/share_service.dart
- lib/pages/*.dart (uso de i18n e ações de Dica/Partilhar)
- lib/main.dart (AppLocalizations, MaterialApp.router)
- lib/l10n/intl_pt.arb e ficheiros gerados

Resumo:
- Implementado near-miss snackbar, dica única (marca hintUsed), partilha via ShareService, i18n pt-PT.

2025-09-12T11:25:00Z — Step 14-15: Testes e CI

Files created/modified:
- test/** (unit, widget, golden-ish), integration_test/app_flow_test.dart
- .github/workflows/ci.yml

Resumo:
- Todos os testes passam localmente; CI com analyze e test.

