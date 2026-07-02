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

  /// No description provided for @authWelcomeBack.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo de volta'**
  String get authWelcomeBack;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para organizar seu saldo.'**
  String get authLoginSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe sua senha'**
  String get authPasswordRequired;

  /// No description provided for @authSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get authSignIn;

  /// No description provided for @authForgotPassword.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci minha senha'**
  String get authForgotPassword;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authNoAccountSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Não tem conta? Cadastre-se'**
  String get authNoAccountSignUp;

  /// No description provided for @authEmailRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu e-mail'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In pt, this message translates to:
  /// **'E-mail inválido'**
  String get authEmailInvalid;

  /// No description provided for @authSignupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get authSignupTitle;

  /// No description provided for @authSignupSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Comece a organizar sua vida financeira.'**
  String get authSignupSubtitle;

  /// No description provided for @authNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get authNameLabel;

  /// No description provided for @authNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu nome'**
  String get authNameRequired;

  /// No description provided for @authPasswordMinHelper.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de 6 caracteres'**
  String get authPasswordMinHelper;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In pt, this message translates to:
  /// **'A senha deve ter no mínimo 6 caracteres'**
  String get authPasswordMinLength;

  /// No description provided for @authSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar'**
  String get authSignUp;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In pt, this message translates to:
  /// **'Já tenho conta'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authAccountCreatedConfirmEmail.
  ///
  /// In pt, this message translates to:
  /// **'Conta criada! Confirme seu e-mail para entrar.'**
  String get authAccountCreatedConfirmEmail;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar senha'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Enviaremos um link para redefinir sua senha.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authSendLink.
  ///
  /// In pt, this message translates to:
  /// **'Enviar link'**
  String get authSendLink;

  /// No description provided for @authResetLinkSent.
  ///
  /// In pt, this message translates to:
  /// **'Se o e-mail existir, enviamos um link de redefinição.'**
  String get authResetLinkSent;

  /// No description provided for @authUpdatePasswordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Definir nova senha'**
  String get authUpdatePasswordTitle;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nova senha'**
  String get authNewPasswordLabel;

  /// No description provided for @authSavePassword.
  ///
  /// In pt, this message translates to:
  /// **'Salvar senha'**
  String get authSavePassword;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Senha atualizada.'**
  String get authPasswordUpdated;

  /// No description provided for @homeTabDashboard.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get homeTabDashboard;

  /// No description provided for @homeTabTransactions.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get homeTabTransactions;

  /// No description provided for @homeTabBudget.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento'**
  String get homeTabBudget;

  /// No description provided for @homeTabBills.
  ///
  /// In pt, this message translates to:
  /// **'Contas Fixas'**
  String get homeTabBills;

  /// No description provided for @homeGreeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name} 👋'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Olá'**
  String get homeGreetingEmpty;

  /// No description provided for @homeGreetingA11y.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}'**
  String homeGreetingA11y(String name);

  /// No description provided for @homeFabAdd.
  ///
  /// In pt, this message translates to:
  /// **'Lançar'**
  String get homeFabAdd;

  /// No description provided for @homeShowValues.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar valores'**
  String get homeShowValues;

  /// No description provided for @homeHideValues.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar valores'**
  String get homeHideValues;

  /// No description provided for @homeSearchTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Busca avançada e filtros'**
  String get homeSearchTooltip;

  /// No description provided for @homeNewCategory.
  ///
  /// In pt, this message translates to:
  /// **'Nova categoria'**
  String get homeNewCategory;

  /// No description provided for @homeNewBill.
  ///
  /// In pt, this message translates to:
  /// **'Nova conta'**
  String get homeNewBill;

  /// No description provided for @drawerSectionAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get drawerSectionAccount;

  /// No description provided for @drawerProfile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get drawerProfile;

  /// No description provided for @drawerWallets.
  ///
  /// In pt, this message translates to:
  /// **'Carteiras'**
  String get drawerWallets;

  /// No description provided for @drawerSavingsGoals.
  ///
  /// In pt, this message translates to:
  /// **'Metas de economia'**
  String get drawerSavingsGoals;

  /// No description provided for @drawerSectionAnalysis.
  ///
  /// In pt, this message translates to:
  /// **'Análise'**
  String get drawerSectionAnalysis;

  /// No description provided for @drawerReports.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios'**
  String get drawerReports;

  /// No description provided for @drawerCalendar.
  ///
  /// In pt, this message translates to:
  /// **'Calendário Financeiro'**
  String get drawerCalendar;

  /// No description provided for @drawerInsights.
  ///
  /// In pt, this message translates to:
  /// **'Assistente & Insights'**
  String get drawerInsights;

  /// No description provided for @drawerSectionApp.
  ///
  /// In pt, this message translates to:
  /// **'App'**
  String get drawerSectionApp;

  /// No description provided for @drawerSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get drawerSettings;

  /// No description provided for @drawerAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get drawerAbout;

  /// No description provided for @drawerLogout.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get drawerLogout;

  /// No description provided for @drawerLogoutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta?'**
  String get drawerLogoutTitle;

  /// No description provided for @drawerLogoutBody.
  ///
  /// In pt, this message translates to:
  /// **'Você precisará entrar novamente para acessar o app.'**
  String get drawerLogoutBody;

  /// No description provided for @dashboardBalanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Saldo disponível'**
  String get dashboardBalanceTitle;

  /// No description provided for @dashboardShowValues.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar valores'**
  String get dashboardShowValues;

  /// No description provided for @dashboardHideValues.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar valores'**
  String get dashboardHideValues;

  /// No description provided for @dashboardEditIncome.
  ///
  /// In pt, this message translates to:
  /// **'Editar renda'**
  String get dashboardEditIncome;

  /// No description provided for @dashboardIncomeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Entradas'**
  String get dashboardIncomeLabel;

  /// No description provided for @dashboardFixedBills.
  ///
  /// In pt, this message translates to:
  /// **'Contas fixas'**
  String get dashboardFixedBills;

  /// No description provided for @dashboardExpensesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Gastos'**
  String get dashboardExpensesLabel;

  /// No description provided for @dashboardAssistantTip.
  ///
  /// In pt, this message translates to:
  /// **'DICA DO ASSISTENTE'**
  String get dashboardAssistantTip;

  /// No description provided for @dashboardSpentToday.
  ///
  /// In pt, this message translates to:
  /// **'Gasto hoje'**
  String get dashboardSpentToday;

  /// No description provided for @dashboardThisWeek.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana'**
  String get dashboardThisWeek;

  /// No description provided for @dashboardCreditCards.
  ///
  /// In pt, this message translates to:
  /// **'Cartões de crédito'**
  String get dashboardCreditCards;

  /// No description provided for @dashboardInvoice.
  ///
  /// In pt, this message translates to:
  /// **'Fatura'**
  String get dashboardInvoice;

  /// No description provided for @dashboardLimit.
  ///
  /// In pt, this message translates to:
  /// **'Limite {value}'**
  String dashboardLimit(String value);

  /// No description provided for @dashboardPercentUsed.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% usado'**
  String dashboardPercentUsed(int percent);

  /// No description provided for @dashboardUncategorized.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get dashboardUncategorized;

  /// No description provided for @dashboardSpendingByCategory.
  ///
  /// In pt, this message translates to:
  /// **'Gastos por categoria'**
  String get dashboardSpendingByCategory;

  /// No description provided for @dashboardNoSpending.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum gasto registrado neste mês.'**
  String get dashboardNoSpending;

  /// No description provided for @dashboardTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get dashboardTotal;

  /// No description provided for @dashboardChartSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Gráfico de gastos por categoria. {details}'**
  String dashboardChartSemantics(String details);

  /// No description provided for @dashboardBudgetsByCategory.
  ///
  /// In pt, this message translates to:
  /// **'Orçamentos por categoria'**
  String get dashboardBudgetsByCategory;

  /// No description provided for @txSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por descrição ou categoria...'**
  String get txSearchHint;

  /// No description provided for @txClearSearch.
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get txClearSearch;

  /// No description provided for @txFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get txFilterAll;

  /// No description provided for @txFilterExpenses.
  ///
  /// In pt, this message translates to:
  /// **'Despesas'**
  String get txFilterExpenses;

  /// No description provided for @txFilterIncomes.
  ///
  /// In pt, this message translates to:
  /// **'Receitas'**
  String get txFilterIncomes;

  /// No description provided for @txEmptyMonth.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento neste mês.\nToque em \"Lançar\" para adicionar.'**
  String get txEmptyMonth;

  /// No description provided for @txEmptyFiltered.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento encontrado para os filtros selecionados.'**
  String get txEmptyFiltered;

  /// No description provided for @txNoCategory.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get txNoCategory;

  /// No description provided for @txIncomeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Receita'**
  String get txIncomeLabel;

  /// No description provided for @txInstallmentLabel.
  ///
  /// In pt, this message translates to:
  /// **'parcela {label}'**
  String txInstallmentLabel(String label);

  /// No description provided for @txHiddenValue.
  ///
  /// In pt, this message translates to:
  /// **'valor oculto'**
  String get txHiddenValue;

  /// No description provided for @txDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir lançamento'**
  String get txDeleteTitle;

  /// No description provided for @txDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Deseja excluir este lançamento?'**
  String get txDeleteBody;

  /// No description provided for @txTransferDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir transferência'**
  String get txTransferDeleteTitle;

  /// No description provided for @txTransferDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Este lançamento faz parte de uma transferência. As duas pernas (saída e entrada) serão excluídas juntas.'**
  String get txTransferDeleteBody;

  /// No description provided for @txDeleteBoth.
  ///
  /// In pt, this message translates to:
  /// **'Excluir ambas'**
  String get txDeleteBoth;

  /// No description provided for @txInstallmentDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir parcela'**
  String get txInstallmentDeleteTitle;

  /// No description provided for @txInstallmentDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Este lançamento é parcelado. Excluir só esta parcela ou todas?'**
  String get txInstallmentDeleteBody;

  /// No description provided for @txDeleteOnlyThis.
  ///
  /// In pt, this message translates to:
  /// **'Só esta'**
  String get txDeleteOnlyThis;

  /// No description provided for @txDeleteAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get txDeleteAll;

  /// No description provided for @txInstallmentEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compra parcelada'**
  String get txInstallmentEditTitle;

  /// No description provided for @txInstallmentEditBody.
  ///
  /// In pt, this message translates to:
  /// **'Esta compra tem {count} parcelas. O que deseja editar?'**
  String txInstallmentEditBody(int count);

  /// No description provided for @txEditScopeOne.
  ///
  /// In pt, this message translates to:
  /// **'Só esta parcela'**
  String get txEditScopeOne;

  /// No description provided for @txEditScopeAll.
  ///
  /// In pt, this message translates to:
  /// **'Todo o parcelamento'**
  String get txEditScopeAll;

  /// No description provided for @txAmountPositive.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor maior que zero.'**
  String get txAmountPositive;

  /// No description provided for @txEditPlanTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Parcelamento'**
  String get txEditPlanTitle;

  /// No description provided for @txEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Lançamento'**
  String get txEditTitle;

  /// No description provided for @txNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo Lançamento'**
  String get txNewTitle;

  /// No description provided for @txExpense.
  ///
  /// In pt, this message translates to:
  /// **'Despesa'**
  String get txExpense;

  /// No description provided for @txIncome.
  ///
  /// In pt, this message translates to:
  /// **'Receita'**
  String get txIncome;

  /// No description provided for @txAmountTotal.
  ///
  /// In pt, this message translates to:
  /// **'Valor total'**
  String get txAmountTotal;

  /// No description provided for @txAmount.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get txAmount;

  /// No description provided for @txDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição ou título'**
  String get txDescriptionLabel;

  /// No description provided for @txAccountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Carteira ou Cartão'**
  String get txAccountLabel;

  /// No description provided for @txNoneSelected.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum selecionado'**
  String get txNoneSelected;

  /// No description provided for @txCategoryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria de gasto'**
  String get txCategoryLabel;

  /// No description provided for @txInstallmentsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Parcelas'**
  String get txInstallmentsLabel;

  /// No description provided for @txInstallmentsHelper.
  ///
  /// In pt, this message translates to:
  /// **'Divisão mensal do valor total'**
  String get txInstallmentsHelper;

  /// No description provided for @txInstallmentCash.
  ///
  /// In pt, this message translates to:
  /// **'À vista (1x)'**
  String get txInstallmentCash;

  /// No description provided for @txInstallmentCount.
  ///
  /// In pt, this message translates to:
  /// **'{count}x no cartão/mensal'**
  String txInstallmentCount(int count);

  /// No description provided for @txInstallmentPreview.
  ///
  /// In pt, this message translates to:
  /// **'Serão {count} parcelas de {value} por mês'**
  String txInstallmentPreview(int count, String value);

  /// No description provided for @txDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data: {date}'**
  String txDateLabel(String date);

  /// No description provided for @txSavePlan.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Parcelamento'**
  String get txSavePlan;

  /// No description provided for @txSaveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get txSaveChanges;

  /// No description provided for @txSaveNew.
  ///
  /// In pt, this message translates to:
  /// **'Lançar Transação'**
  String get txSaveNew;

  /// No description provided for @txTransferDefaultDescription.
  ///
  /// In pt, this message translates to:
  /// **'Transferência entre contas'**
  String get txTransferDefaultDescription;

  /// No description provided for @txTransferSelectAccounts.
  ///
  /// In pt, this message translates to:
  /// **'Selecione a conta de origem e a de destino.'**
  String get txTransferSelectAccounts;

  /// No description provided for @txTransferSameAccount.
  ///
  /// In pt, this message translates to:
  /// **'A conta de origem e destino devem ser diferentes.'**
  String get txTransferSameAccount;

  /// No description provided for @txTransferTitle.
  ///
  /// In pt, this message translates to:
  /// **'Transferir / Pagar Fatura'**
  String get txTransferTitle;

  /// No description provided for @txTransferSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Movimente saldo sem distorcer despesas'**
  String get txTransferSubtitle;

  /// No description provided for @txTransferSourceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Conta de Origem (Sai o valor)'**
  String get txTransferSourceLabel;

  /// No description provided for @txTransferDestLabel.
  ///
  /// In pt, this message translates to:
  /// **'Conta de Destino (Entra o valor)'**
  String get txTransferDestLabel;

  /// No description provided for @txTransferAmountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor a transferir (R\$)'**
  String get txTransferAmountLabel;

  /// No description provided for @txTransferDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição ou Motivo'**
  String get txTransferDescriptionLabel;

  /// No description provided for @txTransferDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Pagamento Fatura Nubank'**
  String get txTransferDescriptionHint;

  /// No description provided for @txTransferSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Realizar Transferência'**
  String get txTransferSubmit;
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
