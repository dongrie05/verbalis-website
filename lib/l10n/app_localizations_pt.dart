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
  String get homeDaily => 'Jogo diário';

  @override
  String get homeHistory => 'Histórico';

  @override
  String get homeSettings => 'Definições';

  @override
  String get submit => 'Submeter';

  @override
  String get hint => 'Dica';

  @override
  String get share => 'Partilhar';

  @override
  String get nearMiss => 'Quase! 3/4 corretas.';

  @override
  String initError(Object error) {
    return 'Erro de inicialização: $error';
  }

  @override
  String get historyEmpty => 'Sem entradas ainda.';

  @override
  String get dailyChallenge => 'Desafio Diário';

  @override
  String get open => 'ABRIR';

  @override
  String get connect => 'CONECTAR';

  @override
  String get word => 'PALAVRA';

  @override
  String get continueLevel => 'CONTINUAR NÍVEL';

  @override
  String get premiumBanner => 'Desfrute do Verbalis sem interrupções';

  @override
  String get learnMore => 'SAIBA MAIS';

  @override
  String get settings => 'Definições';

  @override
  String get music => 'Música';

  @override
  String get sound => 'Som';

  @override
  String get changeAppearance => 'Alterar Aparência';

  @override
  String get textStyle => 'Estilo de Texto';

  @override
  String get about => 'Acerca de';

  @override
  String get feedbackMessage => 'Por favor, não hesite em deixar feedback';

  @override
  String get contactUs => 'CONTACTAR-NOS';

  @override
  String get language => 'Idioma';

  @override
  String get portuguese => 'Português';

  @override
  String get english => 'English';

  @override
  String get level => 'NÍVEL';

  @override
  String get groupFourWords => 'Agrupe quatro palavras colocando-as numa linha';

  @override
  String get correct => 'Correto!';

  @override
  String get incorrect => 'Incorreto';

  @override
  String get gameComplete => 'Parabéns! Jogo completo!';

  @override
  String get selectFourWords => 'Selecione quatro palavras';

  @override
  String get backToMenu => 'Voltar ao Menu';

  @override
  String get calendar => 'Calendário';

  @override
  String get selectDate => 'Selecione uma data';

  @override
  String get play => 'JOGAR';
}
