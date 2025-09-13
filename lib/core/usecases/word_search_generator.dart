import 'dart:math';
import 'package:verbalis/core/models/word_search_puzzle.dart';

class WordSearchGenerator {
  static const List<String> _categories = [
    'Animais',
    'Frutas',
    'Vegetais',
    'Objetos',
    'Cores',
    'Profissões',
    'Países',
    'Cidades',
    'Esportes',
    'Instrumentos',
  ];

  static const Map<String, List<String>> _wordLists = {
    'Animais': [
      'GATO', 'CACHORRO', 'ELEFANTE', 'LEÃO', 'TIGRE', 'GIRAFA', 'MACACO', 'COELHO',
      'PÁSSARO', 'PEIXE', 'BORBOLETA', 'ABELHA', 'CABRA', 'VACA', 'PORCO', 'GALINHA',
      'PATO', 'PAPAGAIO', 'TARTARUGA', 'SAPO', 'COBRA', 'RATO', 'ESQUILO', 'URSO',
      'LOBO', 'RAPOSA', 'ZEBRA', 'RINOCERONTE', 'HIPOPÓTAMO', 'PINGUIM'
    ],
    'Frutas': [
      'MAÇÃ', 'BANANA', 'LARANJA', 'UVA', 'MORANGO', 'PÊRA', 'PÊSSEGO', 'ABACAXI',
      'MELANCIA', 'MELÃO', 'KIWI', 'MANGA', 'CEREJA', 'FRAMBOESA', 'AMORA', 'FIGO',
      'TAMARA', 'COCO', 'LIMÃO', 'LIMA', 'TANGERINA', 'GOIABA', 'CAJU', 'ACEROLA',
      'GRAVIOLA', 'JABUTICABA', 'PITANGA', 'SERIGUELA', 'CUPUAÇU', 'AÇAÍ'
    ],
    'Vegetais': [
      'CENOURA', 'BATATA', 'TOMATE', 'CEBOLA', 'ALHO', 'PIMENTÃO', 'BROCOLIS', 'COUVE',
      'ESPINAFRE', 'ALFACE', 'RABANETE', 'BETERRABA', 'REPOLHO', 'COUVE-FLOR', 'ABOBRINHA',
      'BERINJELA', 'PEPINO', 'RADICCIO', 'ACELGA', 'RÚCULA', 'AGRIÃO', 'SALSINHA',
      'CEBOLINHA', 'MANJERICÃO', 'ORÉGANO', 'TOMILHO', 'ALECRIM', 'SÁLVIA', 'HORTELÃ'
    ],
    'Objetos': [
      'MESA', 'CADEIRA', 'LIVRO', 'CANETA', 'LÁPIS', 'BORRACHA', 'RÉGUA', 'ESTOJO',
      'MOCHILA', 'CARTEIRA', 'CHAVE', 'RELOGIO', 'TELEFONE', 'COMPUTADOR', 'TECLADO',
      'MOUSE', 'MONITOR', 'IMPRESSORA', 'CÂMERA', 'ÓCULOS', 'CHAPÉU', 'SAPATO',
      'ROUPA', 'CAMA', 'TRAVESSEIRO', 'COBERTOR', 'TOALHA', 'SABONETE', 'SHAMPOO'
    ],
    'Cores': [
      'AZUL', 'VERMELHO', 'VERDE', 'AMARELO', 'ROXO', 'LARANJA', 'ROSA', 'MARROM',
      'PRETO', 'BRANCO', 'CINZA', 'DOURADO', 'PRATEADO', 'TURQUESA', 'MAGENTA',
      'CIANO', 'BEGE', 'CREME', 'CARAMELO', 'CHOCOLATE', 'VINHO', 'BORDEAUX',
      'ESMERALDA', 'RUBI', 'SAFIRA', 'ÂMBAR', 'CORAL', 'SALMÃO', 'LILÁS'
    ],
    'Profissões': [
      'MÉDICO', 'ENFERMEIRO', 'DENTISTA', 'VETERINÁRIO', 'PROFESSOR', 'ENGENHEIRO',
      'ARQUITETO', 'ADVOGADO', 'JUIZ', 'POLICIAL', 'BOMBEIRO', 'PILOTO', 'MOTORISTA',
      'COZINHEIRO', 'GARÇOM', 'VENDEDOR', 'BANCÁRIO', 'CONTADOR', 'SECRETÁRIO',
      'JORNALISTA', 'REPÓRTER', 'FOTÓGRAFO', 'DESIGNER', 'PROGRAMADOR', 'ANALISTA',
      'GERENTE', 'DIRETOR', 'PRESIDENTE', 'EMPRESÁRIO', 'ARTISTA'
    ],
    'Países': [
      'BRASIL', 'PORTUGAL', 'ESPANHA', 'FRANÇA', 'ALEMANHA', 'ITÁLIA', 'INGLATERRA',
      'ESTADOS UNIDOS', 'CANADÁ', 'MÉXICO', 'ARGENTINA', 'CHILE', 'PERU', 'COLÔMBIA',
      'VENEZUELA', 'URUGUAI', 'PARAGUAI', 'BOLÍVIA', 'EQUADOR', 'JAPÃO', 'CHINA',
      'ÍNDIA', 'RÚSSIA', 'AUSTRÁLIA', 'ÁFRICA DO SUL', 'EGITO', 'TURQUIA', 'GRÉCIA',
      'HOLANDA', 'BÉLGICA'
    ],
    'Cidades': [
      'SÃO PAULO', 'RIO DE JANEIRO', 'BRASÍLIA', 'SALVADOR', 'FORTALEZA', 'BELO HORIZONTE',
      'MANAUS', 'CURITIBA', 'RECIFE', 'PORTO ALEGRE', 'GOIÂNIA', 'BELÉM', 'GUARULHOS',
      'CAMPINAS', 'SÃO LUÍS', 'MACEIÓ', 'DUQUE DE CAXIAS', 'NATAL', 'TERESINA', 'CAMPINA GRANDE',
      'SÃO GONÇALO', 'JOÃO PESSOA', 'JABOATÃO DOS GUARARAPES', 'SÃO BERNARDO DO CAMPO',
      'NOVA IGUAÇU', 'SANTO ANDRÉ', 'OSASCO', 'JABOATÃO', 'SÃO JOSÉ DOS CAMPOS'
    ],
    'Esportes': [
      'FUTEBOL', 'BASQUETE', 'VÔLEI', 'TÊNIS', 'NATAÇÃO', 'CORRIDA', 'CICLISMO',
      'BOXE', 'JUDÔ', 'KARATÊ', 'TAEKWONDO', 'CAPOEIRA', 'DANÇA', 'GINÁSTICA',
      'ATLETISMO', 'SALTO', 'LANÇAMENTO', 'MARCHA', 'TRIATLO', 'IRONMAN', 'MARATONA',
      'MEIA MARATONA', 'CROSSFIT', 'MUSCULAÇÃO', 'PILATES', 'YOGA', 'AERÓBICA',
      'STEP', 'SPINNING', 'FUNCIONAL'
    ],
    'Instrumentos': [
      'PIANO', 'VIOLÃO', 'GUITARRA', 'BAIXO', 'BATERIA', 'FLAUTA', 'SAXOFONE',
      'TROMPETE', 'TROMBONE', 'TROMPA', 'TUBO', 'VIOLINO', 'VIOLA', 'CELLO',
      'CONTRABAIXO', 'HARPA', 'CRAVO', 'ÓRGÃO', 'ACORDEÃO', 'GAITA', 'HARMÔNICA',
      'BANJO', 'MANDOLIM', 'CÍTARA', 'SITAR', 'DJEMBE', 'BONGO', 'CONGA', 'TRIÂNGULO'
    ],
  };

  static WordSearchPuzzle generatePuzzle(int level) {
    final random = Random();
    final category = _categories[random.nextInt(_categories.length)];
    final words = _wordLists[category]!;
    
    // Determine grid size and word count based on level
    int gridSize;
    int wordCount;
    
    if (level <= 10) {
      gridSize = 5 + (level ~/ 3); // 5x5 to 7x7
      wordCount = 3 + (level ~/ 4); // 3 to 5 words
    } else if (level <= 30) {
      gridSize = 8 + ((level - 10) ~/ 7); // 8x8 to 10x10
      wordCount = 5 + ((level - 10) ~/ 5); // 5 to 8 words
    } else {
      gridSize = 11 + ((level - 30) ~/ 10); // 11x11 to 12x12
      wordCount = 8 + ((level - 30) ~/ 5); // 8 to 12 words
    }
    
    // Ensure grid size doesn't exceed 12x12
    gridSize = gridSize.clamp(5, 12);
    wordCount = wordCount.clamp(3, 12);
    
    // Select words for this puzzle
    final selectedWords = <String>[];
    final usedWords = <String>{};
    
    for (int i = 0; i < wordCount; i++) {
      String word;
      do {
        word = words[random.nextInt(words.length)];
      } while (usedWords.contains(word) || word.length > gridSize);
      
      selectedWords.add(word);
      usedWords.add(word);
    }
    
    // Generate the grid
    final grid = List.generate(
      gridSize,
      (i) => List.generate(gridSize, (j) => ''),
    );
    
    final wordObjects = <WordSearchWord>[];
    final placedWords = <String>[];
    
    // Try to place each word
    for (final word in selectedWords) {
      final wordObj = _placeWord(grid, word, random);
      if (wordObj != null) {
        wordObjects.add(wordObj);
        placedWords.add(word);
      }
    }
    
    // Fill empty cells with random letters
    _fillEmptyCells(grid, random);
    
    return WordSearchPuzzle(
      id: 'wordsearch-level-$level',
      level: level,
      gridSize: gridSize,
      grid: grid,
      words: wordObjects,
      category: category,
      createdAt: DateTime.now(),
    );
  }

  static WordSearchWord? _placeWord(List<List<String>> grid, String word, Random random) {
    final directions = WordSearchDirection.values;
    final maxAttempts = 100;
    
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final direction = directions[random.nextInt(directions.length)];
      final startRow = random.nextInt(grid.length);
      final startCol = random.nextInt(grid[0].length);
      
      if (_canPlaceWord(grid, word, startRow, startCol, direction)) {
        _placeWordInGrid(grid, word, startRow, startCol, direction);
        
        final endRow = startRow + _getRowOffset(direction) * (word.length - 1);
        final endCol = startCol + _getColOffset(direction) * (word.length - 1);
        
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
    
    return null; // Could not place word
  }

  static bool _canPlaceWord(
    List<List<String>> grid,
    String word,
    int startRow,
    int startCol,
    WordSearchDirection direction,
  ) {
    final rowOffset = _getRowOffset(direction);
    final colOffset = _getColOffset(direction);
    
    for (int i = 0; i < word.length; i++) {
      final row = startRow + rowOffset * i;
      final col = startCol + colOffset * i;
      
      if (row < 0 || row >= grid.length || col < 0 || col >= grid[0].length) {
        return false;
      }
      
      if (grid[row][col].isNotEmpty && grid[row][col] != word[i]) {
        return false;
      }
    }
    
    return true;
  }

  static void _placeWordInGrid(
    List<List<String>> grid,
    String word,
    int startRow,
    int startCol,
    WordSearchDirection direction,
  ) {
    final rowOffset = _getRowOffset(direction);
    final colOffset = _getColOffset(direction);
    
    for (int i = 0; i < word.length; i++) {
      final row = startRow + rowOffset * i;
      final col = startCol + colOffset * i;
      grid[row][col] = word[i];
    }
  }

  static int _getRowOffset(WordSearchDirection direction) {
    switch (direction) {
      case WordSearchDirection.horizontal:
        return 0;
      case WordSearchDirection.vertical:
        return 1;
      case WordSearchDirection.diagonalUp:
        return -1;
      case WordSearchDirection.diagonalDown:
        return 1;
    }
  }

  static int _getColOffset(WordSearchDirection direction) {
    switch (direction) {
      case WordSearchDirection.horizontal:
        return 1;
      case WordSearchDirection.vertical:
        return 0;
      case WordSearchDirection.diagonalUp:
        return 1;
      case WordSearchDirection.diagonalDown:
        return 1;
    }
  }

  static void _fillEmptyCells(List<List<String>> grid, Random random) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    
    for (int i = 0; i < grid.length; i++) {
      for (int j = 0; j < grid[i].length; j++) {
        if (grid[i][j].isEmpty) {
          grid[i][j] = letters[random.nextInt(letters.length)];
        }
      }
    }
  }
}
