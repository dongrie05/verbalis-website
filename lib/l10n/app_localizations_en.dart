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
  String get continueLevel => 'CONTINUE LEVEL 2';

  @override
  String get premiumBanner => 'Enjoy Verbalis without interruptions';

  @override
  String get learnMore => 'LEARN MORE';
}
