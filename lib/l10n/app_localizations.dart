import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ml.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('ml')];

  /// No description provided for @appWordmark.
  ///
  /// In ml, this message translates to:
  /// **'അളിയാ'**
  String get appWordmark;

  /// No description provided for @tabToday.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്ന്'**
  String get tabToday;

  /// No description provided for @tabStones.
  ///
  /// In ml, this message translates to:
  /// **'കല്ലുകൾ'**
  String get tabStones;

  /// No description provided for @tabNotes.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പുകൾ'**
  String get tabNotes;

  /// No description provided for @tabSettings.
  ///
  /// In ml, this message translates to:
  /// **'ഞാൻ'**
  String get tabSettings;

  /// No description provided for @todaySays.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ കാഴ്‌ച:'**
  String get todaySays;

  /// No description provided for @actionShare.
  ///
  /// In ml, this message translates to:
  /// **'പങ്കിടാം'**
  String get actionShare;

  /// No description provided for @actionNext.
  ///
  /// In ml, this message translates to:
  /// **'നാളെ രാവിലെ കാണാം'**
  String get actionNext;

  /// No description provided for @actionSaveStone.
  ///
  /// In ml, this message translates to:
  /// **'സൂക്ഷിക്കൂ'**
  String get actionSaveStone;

  /// No description provided for @actionSavedStone.
  ///
  /// In ml, this message translates to:
  /// **'സൂക്ഷിച്ചു'**
  String get actionSavedStone;

  /// No description provided for @actionShareStone.
  ///
  /// In ml, this message translates to:
  /// **'പങ്കിടുക'**
  String get actionShareStone;

  /// No description provided for @todayShelfSaved.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ ഓർമ്മക്കല്ല് സൂക്ഷിച്ചിരിക്കുന്നു.'**
  String get todayShelfSaved;

  /// No description provided for @todayShelfUnsaved.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ കല്ല് ഇതുവരെ സൂക്ഷിച്ചിട്ടില്ല.'**
  String get todayShelfUnsaved;

  /// No description provided for @stonesTitle.
  ///
  /// In ml, this message translates to:
  /// **'കല്ലുകൾ.'**
  String get stonesTitle;

  /// No description provided for @stonesSubtitle.
  ///
  /// In ml, this message translates to:
  /// **'നീ ശേഖരിച്ചുവെച്ച കല്ലുകൾ.'**
  String get stonesSubtitle;

  /// No description provided for @stonesCountLabel.
  ///
  /// In ml, this message translates to:
  /// **'കല്ലുകൾ'**
  String get stonesCountLabel;

  /// No description provided for @stonesCountSuffix.
  ///
  /// In ml, this message translates to:
  /// **'വഴി രൂപപ്പെടുന്നു.'**
  String get stonesCountSuffix;

  /// No description provided for @stonesEmptyState.
  ///
  /// In ml, this message translates to:
  /// **'ഇതുവരെ കല്ലുകളൊന്നുമില്ല.\nഇഷ്ടപ്പെട്ടത് സൂക്ഷിച്ചുവെക്കൂ.'**
  String get stonesEmptyState;

  /// No description provided for @stonesFooterText.
  ///
  /// In ml, this message translates to:
  /// **'ഓരോ കല്ലും ഒരു ഓർമ്മ.\nഓരോ ഓർമ്മയും ഒരു വഴി.'**
  String get stonesFooterText;

  /// No description provided for @stoneDateToday.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്ന്'**
  String get stoneDateToday;

  /// No description provided for @stoneRemovedSnack.
  ///
  /// In ml, this message translates to:
  /// **'കല്ല് നീക്കം ചെയ്തു'**
  String get stoneRemovedSnack;

  /// No description provided for @notesTitle.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പുകൾ.'**
  String get notesTitle;

  /// No description provided for @notesSubtitle.
  ///
  /// In ml, this message translates to:
  /// **'നിന്റെ ചിന്തകൾ, നിന്റെ വാക്കുകളിൽ.'**
  String get notesSubtitle;

  /// No description provided for @notesComposeHint.
  ///
  /// In ml, this message translates to:
  /// **'ഇവിടെ എഴുതൂ…'**
  String get notesComposeHint;

  /// No description provided for @notesEmptyState.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പുകൾ ഒന്നുമില്ല'**
  String get notesEmptyState;

  /// No description provided for @noteRemovedSnack.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പ് നീക്കം ചെയ്തു'**
  String get noteRemovedSnack;

  /// No description provided for @actionCancel.
  ///
  /// In ml, this message translates to:
  /// **'വേണ്ട'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In ml, this message translates to:
  /// **'സൂക്ഷിക്കുക'**
  String get actionSave;

  /// No description provided for @actionUndo.
  ///
  /// In ml, this message translates to:
  /// **'തിരികെ കൊണ്ടുവരിക'**
  String get actionUndo;

  /// No description provided for @actionClose.
  ///
  /// In ml, this message translates to:
  /// **'അടയ്ക്കുക'**
  String get actionClose;

  /// No description provided for @settingsTitle.
  ///
  /// In ml, this message translates to:
  /// **'ഞാൻ.'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In ml, this message translates to:
  /// **'നിനക്കിഷ്ടമുള്ള പോലെ'**
  String get settingsSubtitle;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In ml, this message translates to:
  /// **'നിറവും വെളിച്ചവും'**
  String get settingsThemeLabel;

  /// No description provided for @themePaper.
  ///
  /// In ml, this message translates to:
  /// **'കടലാസ്'**
  String get themePaper;

  /// No description provided for @themeDay.
  ///
  /// In ml, this message translates to:
  /// **'പകൽ'**
  String get themeDay;

  /// No description provided for @themeNight.
  ///
  /// In ml, this message translates to:
  /// **'രാത്രി'**
  String get themeNight;

  /// No description provided for @aboutAliya.
  ///
  /// In ml, this message translates to:
  /// **'അളിയാ'**
  String get aboutAliya;

  /// No description provided for @aboutAliyaDesc.
  ///
  /// In ml, this message translates to:
  /// **'ചുറ്റുമുള്ളതിനെ വെറുതെയൊന്ന് ശ്രദ്ധിക്കാൻ'**
  String get aboutAliyaDesc;

  /// No description provided for @notificationTitle.
  ///
  /// In ml, this message translates to:
  /// **'അളിയാ'**
  String get notificationTitle;

  /// No description provided for @notificationBody.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ കാഴ്‌ച വന്നിട്ടുണ്ട്.'**
  String get notificationBody;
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
      <String>['ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
