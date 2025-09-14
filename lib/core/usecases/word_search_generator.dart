import 'dart:math';
import 'package:verbalis/core/models/word_search.dart';

class WordSearchGenerator {
  static final Random _random = Random();
  
  // Categorias de palavras em português - 50 níveis
  static const Map<String, List<String>> _wordCategories = {
    // Níveis 1-10: Básico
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
    ],
    
    // Níveis 11-20: Intermédio
    'profissões': [
      'médico', 'professor', 'polícia', 'bombeiro', 'enfermeiro', 'advogado',
      'engenheiro', 'arquiteto', 'contabilista', 'veterinário', 'dentista',
      'farmacêutico', 'psicólogo', 'sociólogo', 'antropólogo', 'historiador',
      'geógrafo', 'biólogo', 'químico', 'físico', 'matemático', 'astrónomo'
    ],
    'esportes': [
      'futebol', 'basquete', 'ténis', 'natação', 'atletismo', 'ciclismo',
      'voleibol', 'handebol', 'rugby', 'golfe', 'ténis', 'badminton',
      'boxe', 'judo', 'karaté', 'taekwondo', 'esgrima', 'tiro', 'arco',
      'hipismo', 'ginástica', 'dança', 'patinagem', 'esqui', 'snowboard'
    ],
    'música': [
      'piano', 'guitarra', 'violino', 'bateria', 'flauta', 'saxofone',
      'trompete', 'trombone', 'violoncelo', 'contrabaixo', 'harpa',
      'acordeão', 'órgão', 'clarinete', 'oboé', 'fagote', 'tuba',
      'xilofone', 'marimba', 'vibrafone', 'gong', 'sinos', 'tambor'
    ],
    'países': [
      'portugal', 'espanha', 'frança', 'itália', 'alemanha', 'reino',
      'irlanda', 'holanda', 'bélgica', 'suíça', 'áustria', 'polónia',
      'república', 'hungria', 'roménia', 'bulgária', 'grécia', 'turquia',
      'rússia', 'china', 'japão', 'índia', 'brasil', 'argentina'
    ],
    'ciências': [
      'química', 'física', 'biologia', 'matemática', 'geologia', 'astronomia',
      'medicina', 'psicologia', 'sociologia', 'antropologia', 'história',
      'geografia', 'economia', 'filosofia', 'literatura', 'linguística',
      'arquitetura', 'engenharia', 'tecnologia', 'informática', 'robótica'
    ],
    
    // Níveis 21-30: Avançado
    'arte': [
      'pintura', 'escultura', 'fotografia', 'desenho', 'gravura', 'cerâmica',
      'mosaico', 'vitral', 'têxtil', 'arquitetura', 'design', 'moda',
      'cinema', 'teatro', 'dança', 'ópera', 'balé', 'música', 'literatura',
      'poesia', 'romance', 'ensaio', 'crítica', 'estética', 'criatividade'
    ],
    'história': [
      'antiguidade', 'medieval', 'renascimento', 'moderna', 'contemporânea',
      'pré-história', 'idade', 'feudalismo', 'absolutismo', 'iluminismo',
      'revolução', 'industrial', 'guerra', 'mundial', 'guerra', 'fria',
      'democracia', 'república', 'monarquia', 'império', 'civilização'
    ],
    'filosofia': [
      'ética', 'lógica', 'metafísica', 'estética', 'epistemologia', 'ontologia',
      'axiologia', 'cosmologia', 'antropologia', 'filosófica', 'existencialismo',
      'racionalismo', 'empirismo', 'idealismo', 'materialismo', 'pragmatismo',
      'fenomenologia', 'hermenêutica', 'estruturalismo', 'pós-modernismo'
    ],
    'tecnologia': [
      'computador', 'smartphone', 'tablet', 'laptop', 'internet', 'software',
      'hardware', 'programação', 'algoritmo', 'inteligência', 'artificial',
      'robótica', 'nanotecnologia', 'biotecnologia', 'energia', 'renovável',
      'sustentabilidade', 'inovação', 'digitalização', 'automação'
    ],
    'medicina': [
      'cirurgia', 'diagnóstico', 'tratamento', 'prevenção', 'terapia',
      'farmacologia', 'anatomia', 'fisiologia', 'patologia', 'neurologia',
      'cardiologia', 'oncologia', 'pediatria', 'geriatria', 'psiquiatria',
      'dermatologia', 'oftalmologia', 'otorrinolaringologia', 'ginecologia'
    ],
    
    // Níveis 31-40: Expert
    'literatura': [
      'romance', 'poesia', 'teatro', 'ensaio', 'crónica', 'biografia',
      'autobiografia', 'memórias', 'diário', 'correspondência', 'epistolar',
      'narrativa', 'lírica', 'épica', 'dramática', 'tragédia', 'comédia',
      'drama', 'melodrama', 'farsa', 'sátira', 'paródia', 'alegoria'
    ],
    'matemática': [
      'álgebra', 'geometria', 'cálculo', 'estatística', 'probabilidade',
      'trigonometria', 'análise', 'topologia', 'teoria', 'números',
      'equação', 'função', 'derivada', 'integral', 'limite', 'convergência',
      'divergência', 'série', 'sequência', 'matriz', 'determinante'
    ],
    'química': [
      'átomo', 'molécula', 'elemento', 'composto', 'reação', 'catalisador',
      'oxidação', 'redução', 'ácido', 'base', 'sal', 'ph', 'concentração',
      'molaridade', 'estequiometria', 'termodinâmica', 'cinética', 'equilíbrio'
    ],
    'física': [
      'mecânica', 'termodinâmica', 'eletromagnetismo', 'óptica', 'acústica',
      'relatividade', 'quântica', 'energia', 'força', 'momento', 'velocidade',
      'aceleração', 'massa', 'peso', 'pressão', 'temperatura', 'calor'
    ],
    'biologia': [
      'célula', 'organismo', 'ecossistema', 'evolução', 'genética', 'dna',
      'rna', 'proteína', 'enzima', 'metabolismo', 'fotossíntese', 'respiração',
      'reprodução', 'desenvolvimento', 'adaptação', 'seleção', 'natural'
    ],
    
    // Níveis 41-50: Legendary
    'psicologia': [
      'consciente', 'subconsciente', 'inconsciente', 'comportamento', 'emoção',
      'cognição', 'percepção', 'memória', 'aprendizagem', 'motivação',
      'personalidade', 'inteligência', 'criatividade', 'intuição', 'razão'
    ],
    'sociologia': [
      'sociedade', 'cultura', 'estrutura', 'função', 'conflito', 'mudança',
      'instituição', 'organização', 'grupo', 'comunidade', 'identidade',
      'socialização', 'desigualdade', 'poder', 'autoridade', 'legitimidade'
    ],
    'economia': [
      'capitalismo', 'socialismo', 'mercado', 'oferta', 'procura', 'preço',
      'valor', 'moeda', 'inflação', 'recessão', 'crescimento', 'desenvolvimento',
      'produção', 'consumo', 'investimento', 'poupança', 'crédito', 'débito'
    ],
    'política': [
      'democracia', 'autocracia', 'república', 'monarquia', 'parlamento',
      'governo', 'estado', 'nação', 'soberania', 'cidadania', 'direitos',
      'deveres', 'constituição', 'lei', 'justiça', 'liberdade', 'igualdade'
    ],
    'religião': [
      'cristianismo', 'islamismo', 'budismo', 'judaísmo', 'hinduísmo',
      'espiritualidade', 'fé', 'crença', 'ritual', 'cerimónia', 'sacramento',
      'oração', 'meditação', 'contemplação', 'misticismo', 'transcendência'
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
    if (level <= 5) {
      return {
        'minWords': 3,
        'maxWords': 4,
        'minWordLength': 3,
        'maxWordLength': 5,
        'gridSize': 'small',
      };
    } else if (level <= 15) {
      return {
        'minWords': 4,
        'maxWords': 6,
        'minWordLength': 4,
        'maxWordLength': 7,
        'gridSize': 'small',
      };
    } else if (level <= 25) {
      return {
        'minWords': 5,
        'maxWords': 8,
        'minWordLength': 5,
        'maxWordLength': 9,
        'gridSize': 'medium',
      };
    } else if (level <= 35) {
      return {
        'minWords': 6,
        'maxWords': 10,
        'minWordLength': 6,
        'maxWordLength': 12,
        'gridSize': 'medium',
      };
    } else if (level <= 45) {
      return {
        'minWords': 8,
        'maxWords': 12,
        'minWordLength': 7,
        'maxWordLength': 15,
        'gridSize': 'large',
      };
    } else {
      return {
        'minWords': 10,
        'maxWords': 15,
        'minWordLength': 8,
        'maxWordLength': 20,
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
    if (level <= 5) {
      return 5 + _random.nextInt(2); // 5x5 to 6x6
    } else if (level <= 15) {
      return 6 + _random.nextInt(2); // 6x6 to 7x7
    } else if (level <= 25) {
      return 7 + _random.nextInt(2); // 7x7 to 8x8
    } else if (level <= 35) {
      return 8 + _random.nextInt(2); // 8x8 to 9x9
    } else if (level <= 45) {
      return 9 + _random.nextInt(2); // 9x9 to 10x10
    } else {
      return 10 + _random.nextInt(3); // 10x10 to 12x12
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
