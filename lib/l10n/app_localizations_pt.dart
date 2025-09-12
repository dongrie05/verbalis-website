// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Verbalis';

  @override
  String get dailyPuzzle => 'Puzzle Diário';

  @override
  String get freePlay => 'Jogo Livre';

  @override
  String get history => 'Histórico';

  @override
  String get settings => 'Definições';

  @override
  String get continueButton => 'Continuar';

  @override
  String get newGame => 'Novo Jogo';

  @override
  String get submit => 'Submeter';

  @override
  String get shuffle => 'Baralhar';

  @override
  String get hint => 'Dica';

  @override
  String get undo => 'Desfazer';

  @override
  String get share => 'Partilhar';

  @override
  String get next => 'Seguinte';

  @override
  String get backToHome => 'Voltar ao Início';

  @override
  String get errors => 'Erros';

  @override
  String get time => 'Tempo';

  @override
  String get completed => 'Concluído';

  @override
  String get gameOver => 'Fim de Jogo';

  @override
  String get select4Words => 'Selecione 4 palavras';

  @override
  String get almostCorrect => 'Quase! 1 palavra está fora';

  @override
  String get incorrectGroup => 'Grupo incorreto';

  @override
  String correctGroup(String groupName) {
    return 'Grupo correto: $groupName';
  }

  @override
  String get hintUsed => 'Dica usada';

  @override
  String get noHintsAvailable => 'Nenhuma dica disponível';

  @override
  String get puzzleCompleted => 'Puzzle Concluído!';

  @override
  String get congratulations => 'Parabéns!';

  @override
  String puzzleId(String id) {
    return 'Puzzle: $id';
  }

  @override
  String shareText(String id) {
    return 'Resolvi o puzzle Verbalis!\n\n$id\n\nDescarregue a app: [link]';
  }

  @override
  String get loading => 'A carregar...';

  @override
  String get error => 'Erro';

  @override
  String get retry => 'Tentar Novamente';

  @override
  String get noPuzzlesFound => 'Nenhum puzzle encontrado';

  @override
  String get noHistory => 'Nenhum histórico disponível';

  @override
  String get clearCache => 'Limpar Cache';

  @override
  String get language => 'Idioma';

  @override
  String get animations => 'Animações';

  @override
  String get about => 'Acerca de';

  @override
  String version(String version) {
    return 'Versão $version';
  }
}
