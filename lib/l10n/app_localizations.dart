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
  /// **'ചങ്ങായി'**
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

  /// Quiet line above the share preview, before the paper/charcoal choice.
  ///
  /// In ml, this message translates to:
  /// **'എങ്ങനെ പങ്കിടണം?'**
  String get shareSheetHint;

  /// No description provided for @shareStyleLabel.
  ///
  /// In ml, this message translates to:
  /// **'ശൈലി'**
  String get shareStyleLabel;

  /// No description provided for @shareFormatLabel.
  ///
  /// In ml, this message translates to:
  /// **'ഫോർമാറ്റ്'**
  String get shareFormatLabel;

  /// No description provided for @shareSurfaceLabel.
  ///
  /// In ml, this message translates to:
  /// **'കടലാസ്'**
  String get shareSurfaceLabel;

  /// No description provided for @shareSurfaceLight.
  ///
  /// In ml, this message translates to:
  /// **'വെളിച്ചം'**
  String get shareSurfaceLight;

  /// No description provided for @shareSurfaceDark.
  ///
  /// In ml, this message translates to:
  /// **'ഇരുട്ട്'**
  String get shareSurfaceDark;

  /// No description provided for @styleShantham.
  ///
  /// In ml, this message translates to:
  /// **'ശാന്തം'**
  String get styleShantham;

  /// No description provided for @styleThaal.
  ///
  /// In ml, this message translates to:
  /// **'താൾ'**
  String get styleThaal;

  /// No description provided for @styleKurippu.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പ്'**
  String get styleKurippu;

  /// No description provided for @styleIdavela.
  ///
  /// In ml, this message translates to:
  /// **'ഇടവേള'**
  String get styleIdavela;

  /// No description provided for @styleOzhukku.
  ///
  /// In ml, this message translates to:
  /// **'ഒഴുക്ക്'**
  String get styleOzhukku;

  /// No description provided for @styleOrmma.
  ///
  /// In ml, this message translates to:
  /// **'ഓർമ്മ'**
  String get styleOrmma;

  /// Copies the observation as plain text instead of sharing the image.
  ///
  /// In ml, this message translates to:
  /// **'പകർത്തുക'**
  String get actionCopyText;

  /// Margin note shown after the observation is copied to the clipboard.
  ///
  /// In ml, this message translates to:
  /// **'പകർത്തി.'**
  String get shareCopiedNote;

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

  /// Line under the stone count. One message per shelf size; the key's number is the tier's lower bound in stones.
  ///
  /// In ml, this message translates to:
  /// **'ഇഷ്ടപ്പെട്ടത് കണ്ടുമുട്ടുമ്പോൾ, ഇവിടെ വെക്കാം.'**
  String get stonesShelf0;

  /// No description provided for @stonesShelf1.
  ///
  /// In ml, this message translates to:
  /// **'ഒരു ചെറിയ തുടക്കം.'**
  String get stonesShelf1;

  /// No description provided for @stonesShelf2.
  ///
  /// In ml, this message translates to:
  /// **'ചിലത് വിട്ടുകളയാൻ തോന്നില്ലല്ലോ.'**
  String get stonesShelf2;

  /// No description provided for @stonesShelf5.
  ///
  /// In ml, this message translates to:
  /// **'ഇടയ്ക്കൊക്കെ തിരികെ വരാൻ തോന്നുന്നവ.'**
  String get stonesShelf5;

  /// No description provided for @stonesShelf10.
  ///
  /// In ml, this message translates to:
  /// **'ചില ദിവസങ്ങൾ ഇങ്ങനെ കൂടെയുണ്ടാകും.'**
  String get stonesShelf10;

  /// No description provided for @stonesShelf20.
  ///
  /// In ml, this message translates to:
  /// **'ഇഷ്ടപ്പെട്ട വരികൾക്ക് വഴി മറക്കാറില്ല.'**
  String get stonesShelf20;

  /// No description provided for @stonesShelf40.
  ///
  /// In ml, this message translates to:
  /// **'വീണ്ടും വായിച്ചാലും പുതിയത് പോലെ തോന്നുന്ന ചിലത്.'**
  String get stonesShelf40;

  /// No description provided for @stonesShelf75.
  ///
  /// In ml, this message translates to:
  /// **'കുറെ ദിവസങ്ങൾ ഇവിടെ വന്ന് ഇരുന്നിട്ടുണ്ട്.'**
  String get stonesShelf75;

  /// No description provided for @stonesShelf150.
  ///
  /// In ml, this message translates to:
  /// **'ഓർമ്മയിലുണ്ടായിരുന്നതിനെക്കാൾ കൂടുതൽ ചിലപ്പോൾ ഇവിടെ കാണും.'**
  String get stonesShelf150;

  /// No description provided for @stonesShelf250.
  ///
  /// In ml, this message translates to:
  /// **'ഒരു ദിവസത്തിൽ തുടങ്ങിയ കാര്യമല്ല ഇത്.'**
  String get stonesShelf250;

  /// No description provided for @stonesShelf365.
  ///
  /// In ml, this message translates to:
  /// **'ഒരു വർഷം പതുക്കെ ഇവിടെ വന്നിരുന്നു.'**
  String get stonesShelf365;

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

  /// No description provided for @stoneRemovedSnack.
  ///
  /// In ml, this message translates to:
  /// **'കല്ല് നീക്കം ചെയ്തു'**
  String get stoneRemovedSnack;

  /// Margin note shown after saving today's observation as a stone.
  ///
  /// In ml, this message translates to:
  /// **'കല്ലുകളിൽ ചേർത്തു.'**
  String get stoneAddedNote;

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

  /// Semantic label for the Time Trail button beside the + on the Notes screen.
  ///
  /// In ml, this message translates to:
  /// **'പഴയ കുറിപ്പുകൾ'**
  String get timeTrailNotesLabel;

  /// Semantic label for the Time Trail button on the Kallukal screen.
  ///
  /// In ml, this message translates to:
  /// **'പഴയ കല്ലുകൾ'**
  String get timeTrailStonesLabel;

  /// Semantic label for the trail button while the Time Index is open (it shows an x).
  ///
  /// In ml, this message translates to:
  /// **'അടയ്ക്കുക'**
  String get timeTrailCloseLabel;

  /// Label for the affordance that unfolds more days in an open month trail.
  ///
  /// In ml, this message translates to:
  /// **'കൂടുതൽ'**
  String get timeIndexShowMore;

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

  /// No description provided for @actionEdit.
  ///
  /// In ml, this message translates to:
  /// **'തിരുത്തുക'**
  String get actionEdit;

  /// No description provided for @actionAddNote.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പ്'**
  String get actionAddNote;

  /// No description provided for @actionDelete.
  ///
  /// In ml, this message translates to:
  /// **'നീക്കം ചെയ്യുക'**
  String get actionDelete;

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

  /// Semantic label for the back action on a reading sheet opened from the Time Index (returns to the month trail).
  ///
  /// In ml, this message translates to:
  /// **'തിരികെ പോകുക'**
  String get actionBack;

  /// No description provided for @firstStoneHint.
  ///
  /// In ml, this message translates to:
  /// **'ഇഷ്ടപ്പെട്ട വരി കല്ലായി സൂക്ഷിക്കാം.'**
  String get firstStoneHint;

  /// No description provided for @noteSavedNote.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പ് സൂക്ഷിച്ചു.'**
  String get noteSavedNote;

  /// No description provided for @noteUpdatedNote.
  ///
  /// In ml, this message translates to:
  /// **'കുറിപ്പ് പുതുക്കി.'**
  String get noteUpdatedNote;

  /// No description provided for @linkedObservationLabel.
  ///
  /// In ml, this message translates to:
  /// **'വരിയോട് ചേർന്ന കുറിപ്പ്'**
  String get linkedObservationLabel;

  /// No description provided for @stoneLinkedNotesLabel.
  ///
  /// In ml, this message translates to:
  /// **'ഇതിലെ കുറിപ്പുകൾ'**
  String get stoneLinkedNotesLabel;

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

  /// No description provided for @settingsReminderLabel.
  ///
  /// In ml, this message translates to:
  /// **'രാവിലെ ഓർമ്മപ്പെടുത്തൽ'**
  String get settingsReminderLabel;

  /// No description provided for @reminderOff.
  ///
  /// In ml, this message translates to:
  /// **'വേണ്ട'**
  String get reminderOff;

  /// No description provided for @reminderTime7.
  ///
  /// In ml, this message translates to:
  /// **'7:00'**
  String get reminderTime7;

  /// No description provided for @reminderTime8.
  ///
  /// In ml, this message translates to:
  /// **'8:00'**
  String get reminderTime8;

  /// No description provided for @reminderTime9.
  ///
  /// In ml, this message translates to:
  /// **'9:00'**
  String get reminderTime9;

  /// No description provided for @settingsTextSizeLabel.
  ///
  /// In ml, this message translates to:
  /// **'വായനാ വലുപ്പം'**
  String get settingsTextSizeLabel;

  /// No description provided for @textSizeNormal.
  ///
  /// In ml, this message translates to:
  /// **'സാധാരണം'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In ml, this message translates to:
  /// **'വലുത്'**
  String get textSizeLarge;

  /// No description provided for @settingsTypewriterLabel.
  ///
  /// In ml, this message translates to:
  /// **'അക്ഷരങ്ങൾ പതുക്കെ തെളിയട്ടെ'**
  String get settingsTypewriterLabel;

  /// No description provided for @notifPermissionDeniedNote.
  ///
  /// In ml, this message translates to:
  /// **'ഫോൺ സെറ്റിംഗുകളിൽ നോട്ടിഫിക്കേഷൻ അനുവദിക്കുക.'**
  String get notifPermissionDeniedNote;

  /// No description provided for @themePaper.
  ///
  /// In ml, this message translates to:
  /// **'കടലാസ്'**
  String get themePaper;

  /// No description provided for @themeClay.
  ///
  /// In ml, this message translates to:
  /// **'കളിമണ്ണ്'**
  String get themeClay;

  /// No description provided for @themeCotton.
  ///
  /// In ml, this message translates to:
  /// **'പരുത്തി'**
  String get themeCotton;

  /// No description provided for @themeCharcoal.
  ///
  /// In ml, this message translates to:
  /// **'കരി'**
  String get themeCharcoal;

  /// No description provided for @aboutAliyaDesc.
  ///
  /// In ml, this message translates to:
  /// **'ചുറ്റുമുള്ളതിനെ വെറുതെയൊന്ന് ശ്രദ്ധിക്കാൻ'**
  String get aboutAliyaDesc;

  /// No description provided for @aboutAppVersion.
  ///
  /// In ml, this message translates to:
  /// **'പതിപ്പ്'**
  String get aboutAppVersion;

  /// No description provided for @aboutMenuAbout.
  ///
  /// In ml, this message translates to:
  /// **'ചങ്ങായിയെക്കുറിച്ച്'**
  String get aboutMenuAbout;

  /// No description provided for @aboutMenuPrivacy.
  ///
  /// In ml, this message translates to:
  /// **'സ്വകാര്യതാ നയം'**
  String get aboutMenuPrivacy;

  /// No description provided for @notificationTitle.
  ///
  /// In ml, this message translates to:
  /// **'ചങ്ങായി'**
  String get notificationTitle;

  /// No description provided for @notificationBody.
  ///
  /// In ml, this message translates to:
  /// **'ഒരു നിമിഷം. വെറുതെ ഇതൊന്നു വായിച്ചു നോക്കൂ.'**
  String get notificationBody;

  /// Title of the in-app sheet shown before the OS notification permission dialog.
  ///
  /// In ml, this message translates to:
  /// **'നാളെയും കാണാം?'**
  String get notifPrimeTitle;

  /// No description provided for @notifPrimeBody.
  ///
  /// In ml, this message translates to:
  /// **'നാളത്തെ കുറിപ്പ് രാവിലെ 7 മണിക്ക് അറിയിക്കട്ടെ? ദിവസം തുടങ്ങാൻ ഒരു ചെറിയ വരി.'**
  String get notifPrimeBody;

  /// Accept button — this is what triggers the one-shot OS permission dialog.
  ///
  /// In ml, this message translates to:
  /// **'വേണം'**
  String get notifPrimeAccept;

  /// Soft decline — no OS dialog fires; the offer returns after a cooldown.
  ///
  /// In ml, this message translates to:
  /// **'ഇപ്പോൾ വേണ്ട'**
  String get notifPrimeDecline;

  /// Margin note shown when an external link cannot be opened.
  ///
  /// In ml, this message translates to:
  /// **'ലിങ്ക് തുറക്കാനായില്ല.'**
  String get linkOpenFailedNote;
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
