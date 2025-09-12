// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Verbalis';

  @override
  String get homeDaily => 'Daily game';

  @override
  String get homeHistory => 'History';

  @override
  String get homeSettings => 'Settings';

  @override
  String get submit => 'Submit';

  @override
  String get hint => 'Hint';

  @override
  String get share => 'Share';

  @override
  String get nearMiss => 'Almost! 3/4 correct.';

  @override
  String initError(Object error) {
    return 'Initialization error: $error';
  }

  @override
  String get historyEmpty => 'No entries yet.';

  @override
  String get dailyChallenge => 'Daily Challenge';

  @override
  String get open => 'OPEN';

  @override
  String get connect => 'CONNECT';

  @override
  String get word => 'WORD';

  @override
  String get continueLevel => 'CONTINUE LEVEL';

  @override
  String get premiumBanner => 'Enjoy Verbalis without interruptions';

  @override
  String get learnMore => 'LEARN MORE';

  @override
  String get settings => 'Settings';

  @override
  String get music => 'Music';

  @override
  String get sound => 'Sound';

  @override
  String get changeAppearance => 'Change Appearance';

  @override
  String get textStyle => 'Text Style';

  @override
  String get about => 'About';

  @override
  String get feedbackMessage => 'Please don\'t hesitate to leave feedback';

  @override
  String get contactUs => 'CONTACT US';

  @override
  String get language => 'Language';

  @override
  String get portuguese => 'Português';

  @override
  String get english => 'English';

  @override
  String get level => 'LEVEL';

  @override
  String get groupFourWords => 'Group four word tiles by putting them in one row';

  @override
  String get correct => 'Correct!';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get gameComplete => 'Congratulations! Game complete!';

  @override
  String get selectFourWords => 'Select four words';

  @override
  String get backToMenu => 'Back to Menu';

  @override
  String get calendar => 'Calendar';

  @override
  String get selectDate => 'Select a date';

  @override
  String get play => 'PLAY';
}
