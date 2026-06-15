// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appWordmark => 'അളിയാ';

  @override
  String get tabToday => 'ഇന്ന്';

  @override
  String get tabStones => 'കല്ലുകൾ';

  @override
  String get tabNotes => 'കുറിപ്പുകൾ';

  @override
  String get tabSettings => 'ഞാൻ';

  @override
  String get todaySays => 'ഇന്ന് പറയാനുള്ളത്:';

  @override
  String get actionShare => 'പങ്കിടാം';

  @override
  String get actionNext => 'നാളെ രാവിലെ കാണാം';

  @override
  String get stonesTitle => 'കല്ലുകൾ.';

  @override
  String get stonesSubtitle => 'നിങ്ങൾ സൂക്ഷിച്ച ഓർമ്മകൾ.';

  @override
  String stonesCount(int count) {
    return '$count കല്ലുകൾ';
  }

  @override
  String get stonesCountSuffix => 'വഴി രൂപപ്പെടുന്നു.';

  @override
  String get stonesEmptyState =>
      'ഇതുവരെ കല്ലുകളൊന്നുമില്ല.\nഇഷ്ടപ്പെട്ടത് സൂക്ഷിച്ചുവെക്കൂ.';

  @override
  String get stonesFooterText => 'ഓരോ കല്ലും ഒരു ഓർമ്മ.\nഓരോ ഓർമ്മയും ഒരു വഴി.';

  @override
  String get notesTitle => 'കുറിപ്പുകൾ.';

  @override
  String get notesSubtitle => 'ചിന്തകൾക്ക് ഒരു ഇടം.';

  @override
  String get notesHintTitle => 'തലക്കെട്ട്...';

  @override
  String get notesHintBody => 'എന്താണ് മനസ്സിൽ?';

  @override
  String get actionCancel => 'വേണ്ട';

  @override
  String get actionSave => 'സൂക്ഷിക്കുക';

  @override
  String get settingsTitle => 'ഞാൻ.';

  @override
  String get settingsSubtitle => 'ക്രമീകരണങ്ങൾ.';

  @override
  String get settingsTheme => 'കടലാസ്';

  @override
  String get themePaper => 'പേപ്പർ';

  @override
  String get themeDay => 'പകൽ';

  @override
  String get themeNight => 'രാത്രി';

  @override
  String get aboutAliya => 'അളിയാ';

  @override
  String get aboutAliyaDesc => 'ഒരു ദിവസം. ഒരു നിരീക്ഷണം.';

  @override
  String get version => 'പതിപ്പ്';
}
