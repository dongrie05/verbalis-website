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
  String get continueLevel => 'CONTINUAR NÍVEL 2';

  @override
  String get premiumBanner => 'Desfrute do Verbalis sem interrupções';

  @override
  String get learnMore => 'SAIBA MAIS';
}
