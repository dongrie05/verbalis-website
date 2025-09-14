import 'dart:math';
import 'package:verbalis/core/models/word_search.dart';

class WordSearchGenerator {
  static final Random _random = Random();
  
  // Categorias de palavras em português
  static const Map<String, List<String>> _wordCategories = {
    'animais': [
      'gato', 'cão', 'pássaro', 'peixe', 'cavalo', 'vaca', 'porco', 'ovelha',
      'coelho', 'rato', 'elefante', 'leão', 'tigre', 'urso', 'lobo', 'raposa',
      'girafa', 'zebra', 'macaco', 'panda', 'pinguim', 'coruja', 'águia',
      'tartaruga', 'cobra', 'lagarto', 'sapo', 'borboleta', 'abelha', 'formiga'
    ],
    'frutas': [
      'maçã', 'banana', 'laranja', 'uva', 'morango', 'pêssego', 'pêra',
      'kiwi', 'manga', 'abacaxi', 'melancia', 'limão', 'cereja', 'ameixa',
      'figo', 'tangerina', 'goiaba', 'coco', 'abacate', 'framboesa',
      'mirtilo', 'amora', 'papaia', 'melão', 'tamarindo', 'carambola'
    ],
    'objetos': [
      'mesa', 'cadeira', 'casa', 'carro', 'livro', 'telefone', 'computador',
      'televisão', 'cama', 'porta', 'janela', 'lâmpada', 'relógio', 'espelho',
      'escova', 'pente', 'toalha', 'garfo', 'faca', 'colher', 'prato', 'copo',
      'cadeado', 'chave', 'bolsa', 'sapato', 'camisa', 'calça', 'chapéu'
    ],
    'cores': [
      'azul', 'vermelho', 'verde', 'amarelo', 'preto', 'branco', 'cinza',
      'rosa', 'roxo', 'laranja', 'marrom', 'bege', 'dourado', 'prateado',
      'turquesa', 'coral', 'índigo', 'magenta', 'ciano', 'ocre'
    ],
    'comida': [
      'pão', 'arroz', 'feijão', 'batata', 'cenoura', 'tomate', 'cebola',
      'alface', 'queijo', 'leite', 'ovo', 'açúcar', 'sal', 'pimenta',
      'azeite', 'manteiga', 'iogurte', 'sorvete', 'bolo', 'biscoito',
      'chocolate', 'café', 'chá', 'suco', 'água', 'refrigerante'
    ],
    'natureza': [
      'árvore', 'flor', 'folha', 'raiz', 'semente', 'fruto', 'tronco',
      'galho', 'pétala', 'espinho', 'casca', 'musgo', 'líquen', 'fungo',
      'montanha', 'rio', 'lago', 'oceano', 'praia', 'deserto', 'floresta',
      'campo', 'vale', 'colina', 'cachoeira', 'grotão', 'caverna'
    ]
  };

  static WordSearch generateLevel(int level) {
    final difficulty = _getDifficulty(level);
    final category = _getRandomCategory();
    final words = _getWordsForLevel(category, difficulty);
    final gridSize = _getGridSize(level);
    
    final puzzle = _generateGrid(words, gridSize);
    
    return WordSearch(
      id: 'wordsearch-level-$level',
      level: level,
      gridSize: gridSize,
      grid: puzzle['grid'] as List<List<String>>,
      words: puzzle['words'] as List<WordSearchWord>,
      category: category,
      createdAt: DateTime.now(),
    );
  }

  static Map<String, dynamic> _getDifficulty(int level) {
    if (level <= 10) {
      return {
        'minWords': 3,
        'maxWords': 5,
        'minWordLength': 3,
        'maxWordLength': 6,
        'gridSize': 'small',
      };
    } else if (level <= 30) {
      return {
        'minWords': 5,
        'maxWords': 8,
        'minWordLength': 4,
        'maxWordLength': 8,
        'gridSize': 'medium',
      };
    } else {
      return {
        'minWords': 8,
        'maxWords': 12,
        'minWordLength': 5,
        'maxWordLength': 10,
        'gridSize': 'large',
      };
    }
  }

  static String _getRandomCategory() {
    final categories = _wordCategories.keys.toList();
    return categories[_random.nextInt(categories.length)];
  }

  static List<String> _getWordsForLevel(String category, Map<String, dynamic> difficulty) {
    final availableWords = _wordCategories[category]!;
    final minWords = difficulty['minWords'] as int;
    final maxWords = difficulty['maxWords'] as int;
    final minLength = difficulty['minWordLength'] as int;
    final maxLength = difficulty['maxWordLength'] as int;
    
    final filteredWords = availableWords
        .where((word) => word.length >= minLength && word.length <= maxLength)
        .toList();
    
    final numWords = minWords + _random.nextInt(maxWords - minWords + 1);
    final selectedWords = <String>[];
    
    while (selectedWords.length < numWords && selectedWords.length < filteredWords.length) {
      final word = filteredWords[_random.nextInt(filteredWords.length)];
      if (!selectedWords.contains(word)) {
        selectedWords.add(word);
      }
    }
    
    return selectedWords;
  }

  static int _getGridSize(int level) {
    if (level <= 10) {
      return 5 + _random.nextInt(3); // 5x5 to 7x7
    } else if (level <= 30) {
      return 8 + _random.nextInt(3); // 8x8 to 10x10
    } else {
      return 11 + _random.nextInt(2); // 11x11 to 12x12
    }
  }

  static Map<String, dynamic> _generateGrid(List<String> words, int gridSize) {
    final grid = List.generate(
      gridSize,
      (i) => List.generate(gridSize, (j) => ''),
    );
    
    final placedWords = <WordSearchWord>[];
    int attempts = 0;
    const maxAttempts = 1000;
    
    // Place words in the grid
    for (final word in words) {
      if (attempts > maxAttempts) break;
      
      final placed = _placeWord(grid, word, placedWords, gridSize);
      if (placed != null) {
        placedWords.add(placed);
      } else {
        attempts++;
      }
    }
    
    // Fill empty cells with random letters
    _fillEmptyCells(grid);
    
    return {
      'grid': grid,
      'words': placedWords,
    };
  }

  static WordSearchWord? _placeWord(
    List<List<String>> grid,
    String word,
    List<WordSearchWord> existingWords,
    int gridSize,
  ) {
    final directions = WordSearchDirection.values;
    final maxAttempts = 200; // Increased attempts
    
    // Try all directions and positions more systematically
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final direction = directions[_random.nextInt(directions.length)];
      
      // Try different starting positions
      final startRow = _random.nextInt(gridSize);
      final startCol = _random.nextInt(gridSize);
      
      final endPos = _calculateEndPosition(
        startRow, startCol, word.length, direction, gridSize,
      );
      
      if (endPos == null) continue;
      
      final endRow = endPos['row'] as int;
      final endCol = endPos['col'] as int;
      
      // Check if the word can be placed without conflicts
      if (_canPlaceWord(grid, word, startRow, startCol, endRow, endCol, direction)) {
        _placeWordInGrid(grid, word, startRow, startCol, endRow, endCol, direction);
        
        return WordSearchWord(
          word: word,
          startRow: startRow,
          startCol: startCol,
          endRow: endRow,
          endCol: endCol,
          direction: direction,
        );
      }
    }
    
    return null;
  }

  static Map<String, int>? _calculateEndPosition(
    int startRow,
    int startCol,
    int wordLength,
    WordSearchDirection direction,
    int gridSize,
  ) {
    int endRow = startRow;
    int endCol = startCol;
    
    switch (direction) {
      case WordSearchDirection.horizontal:
        endCol = startCol + wordLength - 1;
        break;
      case WordSearchDirection.vertical:
        endRow = startRow + wordLength - 1;
        break;
      case WordSearchDirection.diagonalUp:
        endRow = startRow - wordLength + 1;
        endCol = startCol + wordLength - 1;
        break;
      case WordSearchDirection.diagonalDown:
        endRow = startRow + wordLength - 1;
        endCol = startCol + wordLength - 1;
        break;
    }
    
    if (endRow >= 0 && endRow < gridSize && endCol >= 0 && endCol < gridSize) {
      return {'row': endRow, 'col': endCol};
    }
    
    return null;
  }

  static bool _canPlaceWord(
    List<List<String>> grid,
    String word,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
    WordSearchDirection direction,
  ) {
    int row = startRow;
    int col = startCol;
    
    for (int i = 0; i < word.length; i++) {
      if (grid[row][col].isNotEmpty && grid[row][col] != word[i]) {
        return false;
      }
      
      switch (direction) {
        case WordSearchDirection.horizontal:
          col++;
          break;
        case WordSearchDirection.vertical:
          row++;
          break;
        case WordSearchDirection.diagonalUp:
          row--;
          col++;
          break;
        case WordSearchDirection.diagonalDown:
          row++;
          col++;
          break;
      }
    }
    
    return true;
  }

  static void _placeWordInGrid(
    List<List<String>> grid,
    String word,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
    WordSearchDirection direction,
  ) {
    int row = startRow;
    int col = startCol;
    
    for (int i = 0; i < word.length; i++) {
      grid[row][col] = word[i].toUpperCase();
      
      switch (direction) {
        case WordSearchDirection.horizontal:
          col++;
          break;
        case WordSearchDirection.vertical:
          row++;
          break;
        case WordSearchDirection.diagonalUp:
          row--;
          col++;
          break;
        case WordSearchDirection.diagonalDown:
          row++;
          col++;
          break;
      }
    }
  }

  static void _fillEmptyCells(List<List<String>> grid) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    
    for (int i = 0; i < grid.length; i++) {
      for (int j = 0; j < grid[i].length; j++) {
        if (grid[i][j].isEmpty) {
          grid[i][j] = letters[_random.nextInt(letters.length)];
        }
      }
    }
  }
}
