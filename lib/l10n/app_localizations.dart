import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// The title of the application
  ///
  /// In pt, this message translates to:
  /// **'Verbalis'**
  String get appTitle;

  /// Daily puzzle button text
  ///
  /// In pt, this message translates to:
  /// **'Puzzle Diário'**
  String get dailyPuzzle;

  /// Free play button text
  ///
  /// In pt, this message translates to:
  /// **'Jogo Livre'**
  String get freePlay;

  /// History button text
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get history;

  /// Settings button text
  ///
  /// In pt, this message translates to:
  /// **'Definições'**
  String get settings;

  /// Continue button text
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueButton;

  /// New game button text
  ///
  /// In pt, this message translates to:
  /// **'Novo Jogo'**
  String get newGame;

  /// Submit button text
  ///
  /// In pt, this message translates to:
  /// **'Submeter'**
  String get submit;

  /// Shuffle button text
  ///
  /// In pt, this message translates to:
  /// **'Baralhar'**
  String get shuffle;

  /// Hint button text
  ///
  /// In pt, this message translates to:
  /// **'Dica'**
  String get hint;

  /// Undo button text
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// Share button text
  ///
  /// In pt, this message translates to:
  /// **'Partilhar'**
  String get share;

  /// Next button text
  ///
  /// In pt, this message translates to:
  /// **'Seguinte'**
  String get next;

  /// Back to home button text
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao Início'**
  String get backToHome;

  /// Errors label
  ///
  /// In pt, this message translates to:
  /// **'Erros'**
  String get errors;

  /// Time label
  ///
  /// In pt, this message translates to:
  /// **'Tempo'**
  String get time;

  /// Completed status
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get completed;

  /// Game over status
  ///
  /// In pt, this message translates to:
  /// **'Fim de Jogo'**
  String get gameOver;

  /// Instruction to select 4 words
  ///
  /// In pt, this message translates to:
  /// **'Selecione 4 palavras'**
  String get select4Words;

  /// Near miss message
  ///
  /// In pt, this message translates to:
  /// **'Quase! 1 palavra está fora'**
  String get almostCorrect;

  /// Incorrect group message
  ///
  /// In pt, this message translates to:
  /// **'Grupo incorreto'**
  String get incorrectGroup;

  /// Correct group message
  ///
  /// In pt, this message translates to:
  /// **'Grupo correto: {groupName}'**
  String correctGroup(String groupName);

  /// Hint used message
  ///
  /// In pt, this message translates to:
  /// **'Dica usada'**
  String get hintUsed;

  /// No hints available message
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma dica disponível'**
  String get noHintsAvailable;

  /// Puzzle completed message
  ///
  /// In pt, this message translates to:
  /// **'Puzzle Concluído!'**
  String get puzzleCompleted;

  /// Congratulations message
  ///
  /// In pt, this message translates to:
  /// **'Parabéns!'**
  String get congratulations;

  /// Puzzle ID for sharing
  ///
  /// In pt, this message translates to:
  /// **'Puzzle: {id}'**
  String puzzleId(String id);

  /// Share text template
  ///
  /// In pt, this message translates to:
  /// **'Resolvi o puzzle Verbalis!\n\n{id}\n\nDescarregue a app: [link]'**
  String shareText(String id);

  /// Loading message
  ///
  /// In pt, this message translates to:
  /// **'A carregar...'**
  String get loading;

  /// Error message
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get error;

  /// Retry button text
  ///
  /// In pt, this message translates to:
  /// **'Tentar Novamente'**
  String get retry;

  /// No puzzles found message
  ///
  /// In pt, this message translates to:
  /// **'Nenhum puzzle encontrado'**
  String get noPuzzlesFound;

  /// No history message
  ///
  /// In pt, this message translates to:
  /// **'Nenhum histórico disponível'**
  String get noHistory;

  /// Clear cache button text
  ///
  /// In pt, this message translates to:
  /// **'Limpar Cache'**
  String get clearCache;

  /// Language setting
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// Animations setting
  ///
  /// In pt, this message translates to:
  /// **'Animações'**
  String get animations;

  /// About section
  ///
  /// In pt, this message translates to:
  /// **'Acerca de'**
  String get about;

  /// Version text
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String version(String version);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
