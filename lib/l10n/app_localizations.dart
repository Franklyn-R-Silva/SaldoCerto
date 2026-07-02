import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es'), Locale('pt')];

  /// No description provided for @appName.
  ///
  /// In pt, this message translates to:
  /// **'SaldoCerto'**
  String get appName;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get commonDelete;

  /// No description provided for @commonContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get commonBack;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @settingsPrivacySection.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get settingsPrivacySection;

  /// No description provided for @settingsPrivacyMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo Privacidade'**
  String get settingsPrivacyMode;

  /// No description provided for @settingsPrivacyModeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Oculta saldos e valores em todas as telas'**
  String get settingsPrivacyModeDesc;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In pt, this message translates to:
  /// **'Aparência visual'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Padrão do sistema'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageDisplay.
  ///
  /// In pt, this message translates to:
  /// **'Idioma do aplicativo'**
  String get settingsLanguageDisplay;

  /// No description provided for @settingsLanguageDesc.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o idioma dos textos'**
  String get settingsLanguageDesc;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In pt, this message translates to:
  /// **'Padrão do sistema'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsNotificationsSection.
  ///
  /// In pt, this message translates to:
  /// **'Notificações e Alertas'**
  String get settingsNotificationsSection;

  /// No description provided for @settingsNotifEnable.
  ///
  /// In pt, this message translates to:
  /// **'Ativar notificações no app'**
  String get settingsNotifEnable;

  /// No description provided for @settingsNotifEnableDesc.
  ///
  /// In pt, this message translates to:
  /// **'Controle total de lembretes e avisos financeiros'**
  String get settingsNotifEnableDesc;

  /// No description provided for @settingsNotifPermissionDenied.
  ///
  /// In pt, this message translates to:
  /// **'Permissão de notificação negada no SO.'**
  String get settingsNotifPermissionDenied;

  /// No description provided for @settingsBillsTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário das Contas Fixas'**
  String get settingsBillsTime;

  /// No description provided for @settingsBillsTimeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Hora exata em que você receberá o alerta de vencimento'**
  String get settingsBillsTimeDesc;

  /// No description provided for @settingsAdvanceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Avisar com antecedência'**
  String get settingsAdvanceLabel;

  /// No description provided for @settingsAdvanceSameDay.
  ///
  /// In pt, this message translates to:
  /// **'No dia'**
  String get settingsAdvanceSameDay;

  /// No description provided for @settingsAdvanceDaysBefore.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia antes} other{{count} dias antes}}'**
  String settingsAdvanceDaysBefore(int count);

  /// No description provided for @settingsDailyReminder.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete Diário de Gastos'**
  String get settingsDailyReminder;

  /// No description provided for @settingsDailyReminderDesc.
  ///
  /// In pt, this message translates to:
  /// **'Aviso diário para manter seus registros atualizados'**
  String get settingsDailyReminderDesc;

  /// No description provided for @settingsDailyReminderTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário do Lembrete Diário'**
  String get settingsDailyReminderTime;

  /// No description provided for @settingsBudgetAlert.
  ///
  /// In pt, this message translates to:
  /// **'Alerta de Estouro de Orçamento'**
  String get settingsBudgetAlert;

  /// No description provided for @settingsBudgetAlertDesc.
  ///
  /// In pt, this message translates to:
  /// **'Avisa quando uma categoria passa do limite do mês'**
  String get settingsBudgetAlertDesc;

  /// No description provided for @settingsTestNotif.
  ///
  /// In pt, this message translates to:
  /// **'Testar Notificação Agora'**
  String get settingsTestNotif;

  /// No description provided for @settingsTestNotifSent.
  ///
  /// In pt, this message translates to:
  /// **'Notificação de teste disparada!'**
  String get settingsTestNotifSent;

  /// No description provided for @settingsCurrencySection.
  ///
  /// In pt, this message translates to:
  /// **'Moeda'**
  String get settingsCurrencySection;

  /// No description provided for @settingsCurrencyDisplay.
  ///
  /// In pt, this message translates to:
  /// **'Moeda de exibição'**
  String get settingsCurrencyDisplay;

  /// No description provided for @settingsCurrencyDisplayDesc.
  ///
  /// In pt, this message translates to:
  /// **'Símbolo usado em todos os valores'**
  String get settingsCurrencyDisplayDesc;

  /// No description provided for @settingsAccountSection.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settingsAccountSection;

  /// No description provided for @settingsChangePassword.
  ///
  /// In pt, this message translates to:
  /// **'Alterar senha'**
  String get settingsChangePassword;

  /// No description provided for @settingsChangePasswordDesc.
  ///
  /// In pt, this message translates to:
  /// **'Defina uma nova senha de acesso'**
  String get settingsChangePasswordDesc;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In pt, this message translates to:
  /// **'Excluir minha conta'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountDesc.
  ///
  /// In pt, this message translates to:
  /// **'Apaga permanentemente sua conta e todos os dados'**
  String get settingsDeleteAccountDesc;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir sua conta?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In pt, this message translates to:
  /// **'Isso apaga PERMANENTEMENTE sua conta, lançamentos, orçamentos, metas, carteiras e contas fixas. Esta ação não pode ser desfeita.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza absoluta?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Confirme para excluir definitivamente sua conta. Não há como voltar.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountFinal.
  ///
  /// In pt, this message translates to:
  /// **'Excluir definitivamente'**
  String get deleteAccountFinal;

  /// No description provided for @deleteAccountError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o link.'**
  String get deleteAccountError;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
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
