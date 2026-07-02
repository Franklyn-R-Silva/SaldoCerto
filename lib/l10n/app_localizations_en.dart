// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SaldoCerto';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonBack => 'Back';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsPrivacyMode => 'Privacy Mode';

  @override
  String get settingsPrivacyModeDesc => 'Hides balances and amounts on every screen';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageDisplay => 'App language';

  @override
  String get settingsLanguageDesc => 'Choose the language of the texts';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsNotificationsSection => 'Notifications & Alerts';

  @override
  String get settingsNotifEnable => 'Enable in-app notifications';

  @override
  String get settingsNotifEnableDesc => 'Full control of reminders and financial alerts';

  @override
  String get settingsNotifPermissionDenied => 'Notification permission denied by the OS.';

  @override
  String get settingsBillsTime => 'Fixed bills time';

  @override
  String get settingsBillsTimeDesc => 'Exact time you\'ll get the due-date alert';

  @override
  String get settingsAdvanceLabel => 'Notify in advance';

  @override
  String get settingsAdvanceSameDay => 'On the day';

  @override
  String settingsAdvanceDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days before', one: '1 day before');
    return '$_temp0';
  }

  @override
  String get settingsDailyReminder => 'Daily spending reminder';

  @override
  String get settingsDailyReminderDesc => 'Daily nudge to keep your records up to date';

  @override
  String get settingsDailyReminderTime => 'Daily reminder time';

  @override
  String get settingsBudgetAlert => 'Budget overspend alert';

  @override
  String get settingsBudgetAlertDesc => 'Warns when a category passes its monthly limit';

  @override
  String get settingsTestNotif => 'Test Notification Now';

  @override
  String get settingsTestNotifSent => 'Test notification sent!';

  @override
  String get settingsCurrencySection => 'Currency';

  @override
  String get settingsCurrencyDisplay => 'Display currency';

  @override
  String get settingsCurrencyDisplayDesc => 'Symbol used in all amounts';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsChangePasswordDesc => 'Set a new access password';

  @override
  String get settingsDeleteAccount => 'Delete my account';

  @override
  String get settingsDeleteAccountDesc => 'Permanently erases your account and all data';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountWarning =>
      'This PERMANENTLY erases your account, transactions, budgets, goals, wallets and fixed bills. This cannot be undone.';

  @override
  String get deleteAccountConfirmTitle => 'Are you absolutely sure?';

  @override
  String get deleteAccountConfirmBody => 'Confirm to permanently delete your account. There is no going back.';

  @override
  String get deleteAccountFinal => 'Delete permanently';

  @override
  String get deleteAccountError => 'Couldn\'t open the link.';
}
