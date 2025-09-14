import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/history_entry.dart';
import 'package:verbalis/core/models/puzzle.dart';
import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/core/repositories/puzzle_repository.dart';
import 'package:verbalis/core/services/share_service.dart';
import 'package:verbalis/core/usecases/check_guess.dart';

final hiveInitProvider = FutureProvider<void>((ref) async {
  await Hive.initFlutter();
  Hive
    ..registerAdapter(PuzzleAdapter())
    ..registerAdapter(GroupAdapter())
    ..registerAdapter(PuzzleProgressAdapter())
    ..registerAdapter(HistoryEntryAdapter());
  await Hive.openBox<Puzzle>(PuzzleRepository.puzzlesBoxName);
  await Hive.openBox<PuzzleProgress>(PuzzleRepository.progressBoxName);
  await Hive.openBox<HistoryEntry>(PuzzleRepository.historyBoxName);
  return;
});

final puzzleRepositoryProvider = Provider<PuzzleRepository>((ref) {
  return PuzzleRepository();
});

final shareServiceProvider = Provider<ShareService>((ref) {
  return SharePlusShareService();
});

class PuzzleController extends StateNotifier<AsyncValue<PuzzleState>> {
  PuzzleController(this._repo, this._ref) : super(const AsyncValue.loading());

  final PuzzleRepository _repo;
  final Ref _ref;

  Future<void> loadDaily(DateTime now) async {
    state = const AsyncValue.loading();
    try {
      final puzzle = await _repo.getDaily(now);
      final existing = _repo.getProgress(puzzle.id);
      final initialState = PuzzleState(
        puzzle: puzzle,
        selected: existing?.selectedWords ?? const [],
        groups: puzzle.groups,
        resolvedGroupIndexes: existing?.groupsResolved ?? const [],
        hintUsed: existing?.hintUsed ?? false,
        errors: existing?.errors ?? 0,
        wordGrid: List<String>.from(puzzle.words)..shuffle(),
      );
      state = AsyncValue.data(initialState);
      if (existing == null) {
        await _repo.saveProgress(PuzzleProgress(
          puzzleId: puzzle.id,
          groupsResolved: const [],
          errors: 0,
          hintUsed: false,
          startTime: DateTime.now(),
          selectedWords: const [],
        ));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadLevel(int level) async {
    state = const AsyncValue.loading();
    try {
      // Generate puzzle for specific level
      final puzzle = await _generateLevelPuzzle(level);
      final existing = _repo.getProgress(puzzle.id);
      final initialState = PuzzleState(
        puzzle: puzzle,
        selected: existing?.selectedWords ?? const [],
        groups: puzzle.groups,
        resolvedGroupIndexes: existing?.groupsResolved ?? const [],
        hintUsed: existing?.hintUsed ?? false,
        errors: existing?.errors ?? 0,
        wordGrid: List<String>.from(puzzle.words)..shuffle(),
      );
      state = AsyncValue.data(initialState);
      if (existing == null) {
        await _repo.saveProgress(PuzzleProgress(
          puzzleId: puzzle.id,
          groupsResolved: const [],
          errors: 0,
          hintUsed: false,
          startTime: DateTime.now(),
          selectedWords: const [],
        ));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Puzzle> _generateLevelPuzzle(int level) async {
    // Generate puzzle based on level
    final categories = _getCategoriesForLevel(level);
    final words = _generateWordsForCategories(categories);
    
    return Puzzle(
      id: 'level-$level-${DateTime.now().millisecondsSinceEpoch}',
      lang: 'pt-PT',
      difficulty: _getDifficultyForLevel(level),
      seed: level * 1000 + DateTime.now().millisecondsSinceEpoch,
      words: words,
      groups: categories,
      hints: _generateHintsForLevel(level),
      createdAt: DateTime.now().toIso8601String(),
      version: 1,
    );
  }

  List<Group> _getCategoriesForLevel(int level) {
    // Different categories for different levels - 50 levels total
    final allCategories = [
      // Level 1-5: Basic categories
      {'label': 'ANIMAIS', 'items': ['GATO', 'CÃO', 'PÁSSARO', 'PEIXE'], 'color': 'orange'},
      {'label': 'CORES', 'items': ['VERMELHO', 'AZUL', 'VERDE', 'AMARELO'], 'color': 'green'},
      {'label': 'FRUTAS', 'items': ['MAÇÃ', 'BANANA', 'LARANJA', 'UVA'], 'color': 'blue'},
      {'label': 'VEÍCULOS', 'items': ['CARRO', 'AUTOCARRO', 'BICICLETA', 'MOTO'], 'color': 'purple'},
      {'label': 'FAMÍLIA', 'items': ['PAI', 'MÃE', 'FILHO', 'FILHA'], 'color': 'pink'},
      
      // Level 6-10: Intermediate categories
      {'label': 'PROFISSÕES', 'items': ['MÉDICO', 'PROFESSOR', 'POLÍCIA', 'BOMBEIRO'], 'color': 'red'},
      {'label': 'ESPORTES', 'items': ['FUTEBOL', 'BASQUETE', 'TÉNIS', 'NATAÇÃO'], 'color': 'yellow'},
      {'label': 'INSTRUMENTOS', 'items': ['PIANO', 'GUITARRA', 'VIOLINO', 'BATERIA'], 'color': 'pink'},
      {'label': 'PAÍSES', 'items': ['PORTUGAL', 'ESPANHA', 'FRANÇA', 'ITÁLIA'], 'color': 'teal'},
      {'label': 'COMIDA', 'items': ['PÃO', 'LEITE', 'OVO', 'QUEIJO'], 'color': 'amber'},
      
      // Level 11-15: Advanced categories
      {'label': 'CIÊNCIAS', 'items': ['QUÍMICA', 'FÍSICA', 'BIOLOGIA', 'MATEMÁTICA'], 'color': 'indigo'},
      {'label': 'LITERATURA', 'items': ['ROMANCE', 'POESIA', 'TEATRO', 'ENSAIO'], 'color': 'brown'},
      {'label': 'TECNOLOGIA', 'items': ['COMPUTADOR', 'SMARTPHONE', 'TABLET', 'LAPTOP'], 'color': 'cyan'},
      {'label': 'COZINHA', 'items': ['FACHA', 'COLHER', 'GARFO', 'PRATO'], 'color': 'amber'},
      {'label': 'NATUREZA', 'items': ['ÁRVORE', 'FLOR', 'MONTANHA', 'RIO'], 'color': 'green'},
      
      // Level 16-20: Challenging categories
      {'label': 'MÚSICA CLÁSSICA', 'items': ['SINFONIA', 'CONCERTO', 'SONATA', 'ÓPERA'], 'color': 'purple'},
      {'label': 'ARTES VISUAIS', 'items': ['PINTURA', 'ESCULTURA', 'FOTOGRAFIA', 'DESENHO'], 'color': 'blue'},
      {'label': 'FILOSOFIA', 'items': ['ÉTICA', 'LÓGICA', 'METAFÍSICA', 'ESTÉTICA'], 'color': 'indigo'},
      {'label': 'GEOGRAFIA', 'items': ['CONTINENTE', 'OCEANO', 'DESERTO', 'FLORESTA'], 'color': 'teal'},
      {'label': 'HISTÓRIA', 'items': ['ANTIGUIDADE', 'MEDIEVAL', 'RENASCIMENTO', 'MODERNA'], 'color': 'brown'},
      
      // Level 21-25: Expert categories
      {'label': 'MEDICINA', 'items': ['CIRURGIA', 'DIAGNÓSTICO', 'TRATAMENTO', 'PREVENÇÃO'], 'color': 'red'},
      {'label': 'PSICOLOGIA', 'items': ['CONSCIENTE', 'SUBCONSCIENTE', 'COMPORTAMENTO', 'EMOÇÃO'], 'color': 'pink'},
      {'label': 'ECONOMIA', 'items': ['CAPITALISMO', 'SOCIALISMO', 'INFLATION', 'RECESSÃO'], 'color': 'green'},
      {'label': 'POLÍTICA', 'items': ['DEMOCRACIA', 'AUTOCRACIA', 'REPÚBLICA', 'MONARQUIA'], 'color': 'blue'},
      {'label': 'RELIGIÃO', 'items': ['CRISTIANISMO', 'ISLAMISMO', 'BUDISMO', 'JUDAÍSMO'], 'color': 'purple'},
      
      // Level 26-30: Master categories
      {'label': 'ASTRONOMIA', 'items': ['GALÁXIA', 'NEBULOSA', 'PLANETA', 'ASTEROIDE'], 'color': 'indigo'},
      {'label': 'QUÍMICA ORGÂNICA', 'items': ['CARBONO', 'HIDROGÉNIO', 'OXIGÉNIO', 'NITROGÉNIO'], 'color': 'cyan'},
      {'label': 'LINGUÍSTICA', 'items': ['FONÉTICA', 'MORFOLOGIA', 'SINTAXE', 'SEMÂNTICA'], 'color': 'amber'},
      {'label': 'ARQUITETURA', 'items': ['GÓTICO', 'BARROCO', 'RENASCENTISTA', 'MODERNO'], 'color': 'brown'},
      {'label': 'CULINÁRIA', 'items': ['SOUS-VIDE', 'CONFIT', 'JULIENNE', 'BRUNOISE'], 'color': 'orange'},
      
      // Level 31-35: Expert+ categories
      {'label': 'NEUROCIÊNCIA', 'items': ['NEURÓNIO', 'SINAPSE', 'DOPAMINA', 'SEROTONINA'], 'color': 'pink'},
      {'label': 'GENÉTICA', 'items': ['CROMOSSOMA', 'DNA', 'RNA', 'PROTEÍNA'], 'color': 'green'},
      {'label': 'FÍSICA QUÂNTICA', 'items': ['ELETRÃO', 'PROTÃO', 'NEUTRÃO', 'FOTÃO'], 'color': 'blue'},
      {'label': 'MATEMÁTICA AVANÇADA', 'items': ['CÁLCULO', 'ÁLGEBRA', 'GEOMETRIA', 'ESTATÍSTICA'], 'color': 'purple'},
      {'label': 'LITERATURA CLÁSSICA', 'items': ['HOMERO', 'VIRGÍLIO', 'DANTE', 'SHAKESPEARE'], 'color': 'indigo'},
      
      // Level 36-40: Master+ categories
      {'label': 'ARTES CÊNICAS', 'items': ['TRAGÉDIA', 'COMÉDIA', 'DRAMA', 'MELODRAMA'], 'color': 'red'},
      {'label': 'MÚSICA ERUDITA', 'items': ['BACH', 'MOZART', 'BEETHOVEN', 'CHOPIN'], 'color': 'yellow'},
      {'label': 'PINTURA RENASCENTISTA', 'items': ['LEONARDO', 'MICHELANGELO', 'RAPHAEL', 'TITIAN'], 'color': 'orange'},
      {'label': 'FILOSOFIA MODERNA', 'items': ['KANT', 'HEGEL', 'NIETZSCHE', 'SARTRE'], 'color': 'brown'},
      {'label': 'CIÊNCIA POLÍTICA', 'items': ['LIBERALISMO', 'CONSERVADORISMO', 'SOCIALISMO', 'ANARQUISMO'], 'color': 'teal'},
      
      // Level 41-45: Expert++ categories
      {'label': 'ANTROPOLOGIA', 'items': ['CULTURA', 'SOCIEDADE', 'RITUAL', 'SIMBOLISMO'], 'color': 'cyan'},
      {'label': 'SOCIOLOGIA', 'items': ['ESTRUTURA', 'FUNÇÃO', 'CONFLITO', 'MUDANÇA'], 'color': 'amber'},
      {'label': 'PEDAGOGIA', 'items': ['APRENDIZAGEM', 'ENSINO', 'AVALIAÇÃO', 'CURRÍCULO'], 'color': 'green'},
      {'label': 'DIREITO', 'items': ['CONSTITUIÇÃO', 'CÓDIGO', 'JURISPRUDÊNCIA', 'PRECEDENTE'], 'color': 'blue'},
      {'label': 'ADMINISTRAÇÃO', 'items': ['GESTÃO', 'LIDERANÇA', 'ORGANIZAÇÃO', 'PLANEAMENTO'], 'color': 'purple'},
      
      // Level 46-50: Legendary categories
      {'label': 'METAFÍSICA', 'items': ['EXISTÊNCIA', 'REALIDADE', 'TEMPO', 'ESPAÇO'], 'color': 'indigo'},
      {'label': 'EPISTEMOLOGIA', 'items': ['CONHECIMENTO', 'VERDADE', 'CRENÇA', 'JUSTIFICAÇÃO'], 'color': 'brown'},
      {'label': 'ONTOLOGIA', 'items': ['SER', 'ESSÊNCIA', 'ACIDENTE', 'SUBSTÂNCIA'], 'color': 'pink'},
      {'label': 'AXIOLOGIA', 'items': ['VALOR', 'BEM', 'MAL', 'BELEZA'], 'color': 'red'},
      {'label': 'COSMOLOGIA', 'items': ['UNIVERSO', 'BIG-BANG', 'EVOLUÇÃO', 'ENTROPIA'], 'color': 'teal'},
    ];
    
    // Select 4 categories based on level
    final startIndex = ((level - 1) * 4) % allCategories.length;
    final selectedCategories = <Group>[];
    
    for (int i = 0; i < 4; i++) {
      final categoryIndex = (startIndex + i) % allCategories.length;
      final category = allCategories[categoryIndex];
      selectedCategories.add(Group(
        label: category['label'] as String,
        items: List<String>.from(category['items'] as List),
        color: category['color'] as String,
        isResolved: false,
      ));
    }
    
    return selectedCategories;
  }

  List<String> _generateWordsForCategories(List<Group> categories) {
    final words = <String>[];
    for (final category in categories) {
      words.addAll(category.items);
    }
    words.shuffle(); // Shuffle the words
    return words;
  }

  String _getDifficultyForLevel(int level) {
    if (level <= 5) return 'fácil';
    if (level <= 10) return 'médio';
    if (level <= 20) return 'difícil';
    if (level <= 35) return 'expert';
    if (level <= 45) return 'master';
    return 'legendary';
  }

  List<String> _generateHintsForLevel(int level) {
    final hints = [
      'Pensa em categorias temáticas',
      'Agrupa palavras relacionadas',
      'Procura por semelhanças',
      'Considera o contexto das palavras',
      'Analisa a origem etimológica',
      'Pensa em áreas de conhecimento',
      'Considera períodos históricos',
      'Procura por conceitos abstratos',
      'Pensa em disciplinas académicas',
      'Analisa características comuns',
    ];
    return [hints[level % hints.length]];
  }

  void toggleSelection(String word) {
    final current = state.value;
    if (current == null) return;
    final selected = List<String>.from(current.selected);
    if (selected.contains(word)) {
      selected.remove(word);
    } else {
      if (selected.length >= 4) return;
      selected.add(word);
    }
    state = AsyncValue.data(current.copyWith(selected: selected));
  }

  CheckResult submitSelection() {
    final current = state.value;
    if (current == null) return const CheckResult.wrong();
    final result = checkGuess(current.selected, current);
    if (result.status == CheckStatus.correct && result.correctGroupIndex != null) {
      final idx = result.correctGroupIndex!;
      final updatedGroups = List<Group>.from(current.groups);
      updatedGroups[idx] = Group(
        label: updatedGroups[idx].label,
        items: updatedGroups[idx].items,
        color: updatedGroups[idx].color,
        isResolved: true,
      );
      final resolved = List<int>.from(current.resolvedGroupIndexes)..add(idx);
      final updated = current.copyWith(
        selected: const [],
        groups: updatedGroups,
        resolvedGroupIndexes: resolved,
      );
      state = AsyncValue.data(updated);
      _persistProgress(updated);
      if (resolved.length >= 4) {
        _finishPuzzle(updated);
      }
    } else if (result.status == CheckStatus.wrong) {
      final updated = current.copyWith(errors: current.errors + 1);
      state = AsyncValue.data(updated);
      _persistProgress(updated);
    }
    return result;
  }

  Future<void> shareResult(ShareService share) async {
    final current = state.value;
    if (current == null) return;
    final id = current.puzzle.id;
    final resolved = current.resolvedGroupIndexes.length;
    final msg = 'Verbalis $id — $resolved/4 grupos resolvidos';
    await share.shareText(msg);
  }

  void swapWordsInGrid(int fromIndex, int toIndex) {
    final current = state.value;
    if (current == null) return;
    
    final newGrid = List<String>.from(current.wordGrid);
    if (fromIndex >= 0 && fromIndex < newGrid.length && 
        toIndex >= 0 && toIndex < newGrid.length) {
      final temp = newGrid[fromIndex];
      newGrid[fromIndex] = newGrid[toIndex];
      newGrid[toIndex] = temp;
      
      final updated = current.copyWith(wordGrid: newGrid);
      state = AsyncValue.data(updated);
      _persistProgress(updated);
      
      // Check for completed rows after swap
      _checkForCompletedRows(updated);
    }
  }

  void _checkForCompletedRows(PuzzleState state) {
    final newResolved = List<int>.from(state.resolvedGroupIndexes);
    final updatedGroups = List<Group>.from(state.groups);
    bool hasChanges = false;
    
    // Check each row for 4 words that form a valid group
    for (int row = 0; row < 6; row++) {
      final rowWords = <String>[];
      for (int col = 0; col < 4; col++) {
        final index = row * 4 + col;
        if (index < state.wordGrid.length) {
          rowWords.add(state.wordGrid[index]);
        }
      }
      
      if (rowWords.length == 4) {
        // Check against all unresolved groups to find a match
        for (int groupIndex = 0; groupIndex < state.groups.length; groupIndex++) {
          if (!newResolved.contains(groupIndex)) {
            final group = state.groups[groupIndex];
            // Check if all words in the row match this group
            final groupItems = group.items.toSet();
            final rowWordsSet = rowWords.toSet();
            
            if (groupItems.length == rowWordsSet.length && 
                groupItems.every((item) => rowWordsSet.contains(item))) {
              // Mark group as resolved
              newResolved.add(groupIndex);
              updatedGroups[groupIndex] = Group(
                label: updatedGroups[groupIndex].label,
                items: updatedGroups[groupIndex].items,
                color: updatedGroups[groupIndex].color,
                isResolved: true,
              );
              hasChanges = true;
              break; // Found a match for this row, move to next row
            }
          }
        }
      }
    }
    
    // Update state if any groups were resolved
    if (hasChanges) {
      final updated = state.copyWith(
        resolvedGroupIndexes: newResolved,
        groups: updatedGroups,
      );
      
      this.state = AsyncValue.data(updated);
      _persistProgress(updated);
      
      if (newResolved.length >= 4) {
        _finishPuzzle(updated);
      }
    }
  }

  Future<void> _persistProgress(PuzzleState s) async {
    final existing = _repo.getProgress(s.puzzle.id);
    final progress = PuzzleProgress(
      puzzleId: s.puzzle.id,
      groupsResolved: s.resolvedGroupIndexes,
      errors: s.errors,
      hintUsed: s.hintUsed,
      startTime: existing?.startTime ?? DateTime.now(),
      selectedWords: s.selected,
    );
    await _repo.saveProgress(progress);
  }

  Future<void> _finishPuzzle(PuzzleState s) async {
    final existing = _repo.getProgress(s.puzzle.id);
    final start = existing?.startTime ?? DateTime.now();
    final duration = DateTime.now().difference(start).inSeconds;
    
    // Save final progress
    await _persistProgress(s);
    
    // Add to history
    await _repo.addHistory(HistoryEntry(
      puzzleId: s.puzzle.id,
      finishedAt: DateTime.now(),
      durationSec: duration,
      errors: s.errors,
      completed: true,
    ));
    
    // Update current level in settings
    final levelMatch = RegExp(r'level-(\d+)').firstMatch(s.puzzle.id);
    if (levelMatch != null) {
      final currentLevel = int.parse(levelMatch.group(1)!);
      final nextLevel = currentLevel + 1;
      _ref.read(settingsProvider.notifier).setCurrentLevel(nextLevel);
    }
    
    // Wait 5 seconds before showing completion screen
    await Future.delayed(const Duration(seconds: 5));
    
    // Show level completion screen
    _showLevelCompletion(s);
  }

  void _showLevelCompletion(PuzzleState s) {
    // This will be handled by the UI layer
    // The state will include a flag to show completion screen
    final updated = s.copyWith(showLevelCompletion: true);
    state = AsyncValue.data(updated);
  }

  void hideLevelCompletion() {
    final current = state.value;
    if (current != null) {
      final updated = current.copyWith(showLevelCompletion: false);
      state = AsyncValue.data(updated);
    }
  }

  Future<void> nextLevel() async {
    final current = state.value;
    if (current != null) {
      // Extract level number from puzzle ID
      final levelMatch = RegExp(r'level-(\d+)').firstMatch(current.puzzle.id);
      if (levelMatch != null) {
        final currentLevel = int.parse(levelMatch.group(1)!);
        final nextLevel = currentLevel + 1;
        await loadLevel(nextLevel);
        // Level is already updated in settings by _finishPuzzle
      }
    }
  }


  Future<void> markHintUsed() async {
    final current = state.value;
    if (current == null || current.hintUsed) return;
    final updated = current.copyWith(hintUsed: true);
    state = AsyncValue.data(updated);
    await _persistProgress(updated);
  }

  void addWordToZone(String word, int zoneIndex) {
    final current = state.value;
    if (current == null) return;
    
    // Remove word from any existing zone
    final newZones = List<List<String>>.from(current.dragZones);
    for (int i = 0; i < newZones.length; i++) {
      newZones[i] = newZones[i].where((w) => w != word).toList();
    }
    
    // Add word to the specified zone if it has space
    if (newZones[zoneIndex].length < 4) {
      newZones[zoneIndex].add(word);
      state = AsyncValue.data(current.copyWith(dragZones: newZones));
      _checkZoneCompletion(zoneIndex, newZones);
    }
  }

  void removeWordFromZone(String word) {
    final current = state.value;
    if (current == null) return;
    
    final newZones = List<List<String>>.from(current.dragZones);
    for (int i = 0; i < newZones.length; i++) {
      if (newZones[i].contains(word)) {
        newZones[i] = newZones[i].where((w) => w != word).toList();
        break;
      }
    }
    state = AsyncValue.data(current.copyWith(dragZones: newZones));
  }

  void _checkZoneCompletion(int zoneIndex, List<List<String>> zones) {
    final current = state.value;
    if (current == null) return;
    
    final zone = zones[zoneIndex];
    if (zone.length == 4) {
      // Check if this forms a valid group
      final result = checkGuess(zone, current);
      if (result.status == CheckStatus.correct && result.correctGroupIndex != null) {
        final groupIndex = result.correctGroupIndex!;
        final newResolved = List<int>.from(current.resolvedGroupIndexes);
        if (!newResolved.contains(groupIndex)) {
          newResolved.add(groupIndex);
          
          // Clear the zone and mark group as resolved
          final updatedZones = List<List<String>>.from(zones);
          updatedZones[zoneIndex] = [];
          
          final updatedGroups = List<Group>.from(current.groups);
          updatedGroups[groupIndex] = Group(
            label: updatedGroups[groupIndex].label,
            items: updatedGroups[groupIndex].items,
            color: updatedGroups[groupIndex].color,
            isResolved: true,
          );
          
          final updated = current.copyWith(
            resolvedGroupIndexes: newResolved,
            dragZones: updatedZones,
            groups: updatedGroups,
          );
          
          state = AsyncValue.data(updated);
          _persistProgress(updated);
          
          if (newResolved.length >= 4) {
            _finishPuzzle(updated);
            // Level increment will be handled by the UI
          }
        }
      } else {
        // Wrong guess - increment errors
        final updated = current.copyWith(
          dragZones: zones,
          errors: current.errors + 1,
        );
        state = AsyncValue.data(updated);
        _persistProgress(updated);
      }
    }
  }
}

final puzzleControllerProvider =
    StateNotifierProvider<PuzzleController, AsyncValue<PuzzleState>>((ref) {
  final repo = ref.watch(puzzleRepositoryProvider);
  return PuzzleController(repo, ref);
});


