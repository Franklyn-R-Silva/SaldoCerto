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

  /// No description provided for @commonGotIt.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get commonGotIt;

  /// No description provided for @dashboardForecastTitle.
  ///
  /// In pt, this message translates to:
  /// **'Projeção do mês'**
  String get dashboardForecastTitle;

  /// No description provided for @dashboardForecastLeftoverLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sobra prevista no fim do mês, neste ritmo'**
  String get dashboardForecastLeftoverLabel;

  /// No description provided for @dashboardForecastShortfallLabel.
  ///
  /// In pt, this message translates to:
  /// **'Falta prevista no fim do mês, neste ritmo'**
  String get dashboardForecastShortfallLabel;

  /// No description provided for @dashboardForecastFooter.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Último dia do mês} =1{Falta 1 dia} other{Faltam {days} dias}} · gasto previsto {spend}'**
  String dashboardForecastFooter(int days, String spend);

  /// No description provided for @infoForecastTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como é feita a projeção?'**
  String get infoForecastTitle;

  /// No description provided for @infoForecastBody.
  ///
  /// In pt, this message translates to:
  /// **'Pegamos o seu gasto variável até hoje, mantemos o mesmo ritmo até o fim do mês e somamos as contas fixas. É uma estimativa: segurando os gastos, sobra mais.'**
  String get infoForecastBody;

  /// No description provided for @infoHintLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get infoHintLabel;

  /// No description provided for @infoSpentTodayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gasto de hoje'**
  String get infoSpentTodayTitle;

  /// No description provided for @infoSpentTodayBody.
  ///
  /// In pt, this message translates to:
  /// **'Soma só das despesas lançadas hoje. Serve para acompanhar o dia e não estourar o orçamento antes do fim do mês.'**
  String get infoSpentTodayBody;

  /// No description provided for @infoSpentWeekTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gasto da semana'**
  String get infoSpentWeekTitle;

  /// No description provided for @infoSpentWeekBody.
  ///
  /// In pt, this message translates to:
  /// **'Soma das despesas dos últimos dias desta semana. Útil para perceber semanas mais pesadas e ajustar o resto do mês.'**
  String get infoSpentWeekBody;

  /// No description provided for @infoBudgetsByCategoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é orçamento por categoria?'**
  String get infoBudgetsByCategoryTitle;

  /// No description provided for @infoBudgetsByCategoryBody.
  ///
  /// In pt, this message translates to:
  /// **'É o limite de gasto que você define por categoria (Alimentação, Transporte…). A barra mostra quanto já usou. Ao passar de 100% aparece um aviso — mas você ainda pode gastar se precisar.'**
  String get infoBudgetsByCategoryBody;

  /// No description provided for @infoSpendingByCategoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Despesas por categoria'**
  String get infoSpendingByCategoryTitle;

  /// No description provided for @infoSpendingByCategoryBody.
  ///
  /// In pt, this message translates to:
  /// **'O gráfico mostra para onde foi seu dinheiro no mês: qual categoria pesou mais. Serve para enxergar rápido onde dá para cortar.'**
  String get infoSpendingByCategoryBody;

  /// No description provided for @infoTrendTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tendência dos últimos meses'**
  String get infoTrendTitle;

  /// No description provided for @infoTrendBody.
  ///
  /// In pt, this message translates to:
  /// **'Entradas e saídas dos últimos meses lado a lado. Ajuda a ver se você está economizando, gastando mais ou estável ao longo do tempo.'**
  String get infoTrendBody;

  /// No description provided for @infoCreditCardsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fatura x limite do cartão'**
  String get infoCreditCardsTitle;

  /// No description provided for @infoCreditCardsBody.
  ///
  /// In pt, this message translates to:
  /// **'Fatura é o quanto você já gastou no ciclo atual. Limite é o teto que o banco libera. A fatura pode estar baixa e ainda sobrar limite — são coisas diferentes.'**
  String get infoCreditCardsBody;

  /// No description provided for @infoTotalBudgetedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é \'total orçado\'?'**
  String get infoTotalBudgetedTitle;

  /// No description provided for @infoTotalBudgetedBody.
  ///
  /// In pt, this message translates to:
  /// **'Soma de todos os limites que você definiu para as categorias. Se for menor que sua renda, sobra dinheiro a distribuir; se for maior, seus orçamentos passam do que você ganha.'**
  String get infoTotalBudgetedBody;

  /// No description provided for @infoRecurringFixedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que são contas fixas?'**
  String get infoRecurringFixedTitle;

  /// No description provided for @infoRecurringFixedBody.
  ///
  /// In pt, this message translates to:
  /// **'Despesas que se repetem todo mês com valor conhecido (aluguel, internet, academia). Registrar como recorrentes garante que entrem no cálculo do saldo sem você precisar lançar toda vez.'**
  String get infoRecurringFixedBody;

  /// No description provided for @infoRecurringIncomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Renda recorrente'**
  String get infoRecurringIncomeTitle;

  /// No description provided for @infoRecurringIncomeBody.
  ///
  /// In pt, this message translates to:
  /// **'Entradas que se repetem todo mês (salário, bônus fixo, freela recorrente). Registrar todas dá uma visão real de quanto entra e melhora o cálculo do saldo.'**
  String get infoRecurringIncomeBody;

  /// No description provided for @infoMonthlyHistoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico mensal'**
  String get infoMonthlyHistoryTitle;

  /// No description provided for @infoMonthlyHistoryBody.
  ///
  /// In pt, this message translates to:
  /// **'Lista dos seus meses com o total de cada um. Toque num mês para ver o detalhe. Serve para comparar períodos e enxergar tendências de longo prazo.'**
  String get infoMonthlyHistoryBody;

  /// No description provided for @infoInsightsTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que são insights?'**
  String get infoInsightsTitle;

  /// No description provided for @infoInsightsBody.
  ///
  /// In pt, this message translates to:
  /// **'Análises automáticas do seu dinheiro: o app detecta padrões (categoria que disparou, renda que caiu, gasto fora do comum) e te avisa, para você decidir melhor.'**
  String get infoInsightsBody;

  /// No description provided for @infoBalanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é o saldo?'**
  String get infoBalanceTitle;

  /// No description provided for @infoBalanceBody.
  ///
  /// In pt, this message translates to:
  /// **'É quanto ainda sobra para você gastar este mês. Começa na sua renda e vai diminuindo conforme você lança as contas fixas e os gastos. Se ficar vermelho, você gastou mais do que ganhou no mês.'**
  String get infoBalanceBody;

  /// No description provided for @info503020Title.
  ///
  /// In pt, this message translates to:
  /// **'O que é o método 50/30/20?'**
  String get info503020Title;

  /// No description provided for @info503020Body.
  ///
  /// In pt, this message translates to:
  /// **'Uma regra simples para dividir a renda: 50% para Necessidades (aluguel, mercado, contas), 30% para Desejos (lazer, compras) e 20% para Poupança. As barras mostram quanto de cada parte você já usou em relação à meta.'**
  String get info503020Body;

  /// No description provided for @infoUnbudgetedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é \'livre para orçar\'?'**
  String get infoUnbudgetedTitle;

  /// No description provided for @infoUnbudgetedBody.
  ///
  /// In pt, this message translates to:
  /// **'É a parte do seu salário que você ainda não distribuiu em nenhuma categoria. O ideal é chegar perto de zero — cada real com um destino. Se ficar negativo, os limites que você definiu somam mais do que você ganha.'**
  String get infoUnbudgetedBody;

  /// No description provided for @infoCategoryLimitTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é o limite mensal?'**
  String get infoCategoryLimitTitle;

  /// No description provided for @infoCategoryLimitBody.
  ///
  /// In pt, this message translates to:
  /// **'É o teto que você escolhe para gastar naquela categoria no mês (o \'orçamento\' dela). Pode deixar em branco se não quiser um teto. O app avisa quando você se aproxima ou passa desse valor.'**
  String get infoCategoryLimitBody;

  /// No description provided for @infoRolloverTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é acúmulo (rollover)?'**
  String get infoRolloverTitle;

  /// No description provided for @infoRolloverBody.
  ///
  /// In pt, this message translates to:
  /// **'Se você gastar menos que o limite num mês, a sobra passa para o mês seguinte e aumenta o limite disponível. Útil para gastos que variam, como presentes ou manutenção do carro.'**
  String get infoRolloverBody;

  /// No description provided for @infoEmergencyTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é a reserva de emergência?'**
  String get infoEmergencyTitle;

  /// No description provided for @infoEmergencyBody.
  ///
  /// In pt, this message translates to:
  /// **'É um dinheiro guardado só para imprevistos — perder a renda, uma emergência médica. A recomendação clássica é juntar de 3 a 6 meses dos seus gastos. O app mostra quantos meses você já tem guardado.'**
  String get infoEmergencyBody;

  /// No description provided for @infoInvoiceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Por que a compra entra nesta fatura?'**
  String get infoInvoiceTitle;

  /// No description provided for @infoInvoiceBody.
  ///
  /// In pt, this message translates to:
  /// **'No cartão de crédito o gasto não sai na hora: ele entra na fatura que está aberta. Se você compra depois do dia de fechamento, cai na fatura do mês seguinte — por isso o valor conta no mês em que a fatura fecha, não no dia da compra.'**
  String get infoInvoiceBody;

  /// No description provided for @infoFixedBillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contas fixas × Gastos'**
  String get infoFixedBillsTitle;

  /// No description provided for @infoFixedBillsBody.
  ///
  /// In pt, this message translates to:
  /// **'Contas fixas são despesas que se repetem todo mês (aluguel, assinaturas). Gastos são as compras do dia a dia que você registra uma a uma. As duas, somadas, saem da sua renda para formar o saldo do mês.'**
  String get infoFixedBillsBody;

  /// No description provided for @infoSavingsRateTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é a taxa de poupança?'**
  String get infoSavingsRateTitle;

  /// No description provided for @infoSavingsRateBody.
  ///
  /// In pt, this message translates to:
  /// **'É a porcentagem da sua renda que sobrou depois dos gastos no período. Quanto maior, melhor — uma meta saudável é guardar cerca de 20%.'**
  String get infoSavingsRateBody;

  /// No description provided for @infoTransferTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é uma transferência?'**
  String get infoTransferTitle;

  /// No description provided for @infoTransferBody.
  ///
  /// In pt, this message translates to:
  /// **'É mover dinheiro entre as suas próprias carteiras ou contas (ex.: da conta corrente para a poupança). Não é ganho nem gasto, então não altera o saldo do mês.'**
  String get infoTransferBody;

  /// No description provided for @infoBucketPerCategoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grupo no 50/30/20'**
  String get infoBucketPerCategoryTitle;

  /// No description provided for @infoBucketPerCategoryBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha se esta categoria é Necessidade, Desejo ou Poupança. É assim que o método sabe em qual dos três grupos somar os gastos dela.'**
  String get infoBucketPerCategoryBody;

  /// No description provided for @budgetBucketSectionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Grupo no método 50/30/20'**
  String get budgetBucketSectionLabel;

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

  /// No description provided for @commonUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get commonUndo;

  /// No description provided for @quickAddSaveFavorite.
  ///
  /// In pt, this message translates to:
  /// **'Salvar como favorito'**
  String get quickAddSaveFavorite;

  /// No description provided for @quickAddSaveFavoriteDesc.
  ///
  /// In pt, this message translates to:
  /// **'Aparece na faixa de lançamento rápido'**
  String get quickAddSaveFavoriteDesc;

  /// No description provided for @quickAddFavorite.
  ///
  /// In pt, this message translates to:
  /// **'Favorito'**
  String get quickAddFavorite;

  /// No description provided for @quickAddLogged.
  ///
  /// In pt, this message translates to:
  /// **'Lançado: {label}'**
  String quickAddLogged(String label);

  /// No description provided for @quickAddRemoveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover favorito'**
  String get quickAddRemoveTitle;

  /// No description provided for @quickAddRemoveBody.
  ///
  /// In pt, this message translates to:
  /// **'Remover o favorito \"{label}\"?'**
  String quickAddRemoveBody(String label);

  /// No description provided for @monthPickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar mês'**
  String get monthPickerTitle;

  /// No description provided for @monthPickerThisMonth.
  ///
  /// In pt, this message translates to:
  /// **'Este mês'**
  String get monthPickerThisMonth;

  /// No description provided for @quickActionAdd.
  ///
  /// In pt, this message translates to:
  /// **'Novo lançamento'**
  String get quickActionAdd;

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

  /// No description provided for @settingsAppLock.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio do aplicativo'**
  String get settingsAppLock;

  /// No description provided for @settingsAppLockDesc.
  ///
  /// In pt, this message translates to:
  /// **'Exige biometria ao abrir e ao voltar para o app'**
  String get settingsAppLockDesc;

  /// No description provided for @settingsAppLockUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Biometria indisponível neste dispositivo'**
  String get settingsAppLockUnavailable;

  /// No description provided for @biometricPromptTitle.
  ///
  /// In pt, this message translates to:
  /// **'Proteger seus dados?'**
  String get biometricPromptTitle;

  /// No description provided for @biometricPromptMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ative o bloqueio por biometria para exigir sua digital ou rosto sempre que abrir o SaldoCerto. Você pode mudar isso depois em Configurações › Privacidade.'**
  String get biometricPromptMessage;

  /// No description provided for @biometricPromptEnable.
  ///
  /// In pt, this message translates to:
  /// **'Ativar bloqueio'**
  String get biometricPromptEnable;

  /// No description provided for @biometricPromptNotNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get biometricPromptNotNow;

  /// No description provided for @biometricPromptEnabled.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio ativado. 🔒'**
  String get biometricPromptEnabled;

  /// No description provided for @lockScreenPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Autentique-se para acessar o SaldoCerto'**
  String get lockScreenPrompt;

  /// No description provided for @lockScreenUnlock.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear'**
  String get lockScreenUnlock;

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

  /// No description provided for @settingsHelpSection.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get settingsHelpSection;

  /// No description provided for @tutorialMenuTitle.
  ///
  /// In pt, this message translates to:
  /// **'Menu'**
  String get tutorialMenuTitle;

  /// No description provided for @tutorialMenuDesc.
  ///
  /// In pt, this message translates to:
  /// **'Toque aqui para abrir o menu com perfil, relatórios, configurações e mais.'**
  String get tutorialMenuDesc;

  /// No description provided for @tutorialHideBalanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar valores'**
  String get tutorialHideBalanceTitle;

  /// No description provided for @tutorialHideBalanceDesc.
  ///
  /// In pt, this message translates to:
  /// **'Esconda seus saldos e valores com um toque, ideal em locais públicos.'**
  String get tutorialHideBalanceDesc;

  /// No description provided for @tutorialTabDashboardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get tutorialTabDashboardTitle;

  /// No description provided for @tutorialTabDashboardDesc.
  ///
  /// In pt, this message translates to:
  /// **'Seu resumo financeiro: saldo disponível, gastos e gráfico do mês.'**
  String get tutorialTabDashboardDesc;

  /// No description provided for @tutorialTabTransactionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get tutorialTabTransactionsTitle;

  /// No description provided for @tutorialTabTransactionsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Veja e busque todas as suas receitas e despesas.'**
  String get tutorialTabTransactionsDesc;

  /// No description provided for @tutorialTabBudgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento'**
  String get tutorialTabBudgetTitle;

  /// No description provided for @tutorialTabBudgetDesc.
  ///
  /// In pt, this message translates to:
  /// **'Organize seus gastos por categoria e acompanhe os limites.'**
  String get tutorialTabBudgetDesc;

  /// No description provided for @tutorialTabBillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contas Fixas'**
  String get tutorialTabBillsTitle;

  /// No description provided for @tutorialTabBillsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre contas recorrentes e receba lembretes de vencimento.'**
  String get tutorialTabBillsDesc;

  /// No description provided for @tutorialAddTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get tutorialAddTitle;

  /// No description provided for @tutorialAddDesc.
  ///
  /// In pt, this message translates to:
  /// **'Toque no + para registrar uma nova receita ou despesa rapidamente.'**
  String get tutorialAddDesc;

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao SaldoCerto!'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Vamos fazer um tour rápido pelas principais telas do app. Você pode pular quando quiser.'**
  String get tutorialWelcomeDesc;

  /// No description provided for @tutorialDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo pronto!'**
  String get tutorialDoneTitle;

  /// No description provided for @tutorialDoneDesc.
  ///
  /// In pt, this message translates to:
  /// **'Use esta barra para navegar entre Início, Lançamentos, Orçamento e Contas Fixas. Bom uso!'**
  String get tutorialDoneDesc;

  /// No description provided for @tutorialNext.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get tutorialNext;

  /// No description provided for @tutorialPrevious.
  ///
  /// In pt, this message translates to:
  /// **'Anterior'**
  String get tutorialPrevious;

  /// No description provided for @tutorialSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get tutorialSkip;

  /// No description provided for @tutorialGotIt.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get tutorialGotIt;

  /// No description provided for @tutorialPageTransactionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get tutorialPageTransactionsTitle;

  /// No description provided for @tutorialPageTransactionsP1.
  ///
  /// In pt, this message translates to:
  /// **'Aqui ficam todas as suas receitas e despesas do mês.'**
  String get tutorialPageTransactionsP1;

  /// No description provided for @tutorialPageTransactionsP2.
  ///
  /// In pt, this message translates to:
  /// **'Toque no + para adicionar; deslize um item para editar ou excluir.'**
  String get tutorialPageTransactionsP2;

  /// No description provided for @tutorialPageBudgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento por categoria'**
  String get tutorialPageBudgetTitle;

  /// No description provided for @tutorialPageBudgetP1.
  ///
  /// In pt, this message translates to:
  /// **'Crie categorias com cor, ícone e limite mensal.'**
  String get tutorialPageBudgetP1;

  /// No description provided for @tutorialPageBudgetP2.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhe quanto já gastou em cada uma e evite estourar o limite.'**
  String get tutorialPageBudgetP2;

  /// No description provided for @tutorialPageBillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contas fixas'**
  String get tutorialPageBillsTitle;

  /// No description provided for @tutorialPageBillsP1.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre contas e receitas recorrentes com o dia de vencimento.'**
  String get tutorialPageBillsP1;

  /// No description provided for @tutorialPageBillsP2.
  ///
  /// In pt, this message translates to:
  /// **'Receba lembretes e mantenha o saldo do mês sempre em dia.'**
  String get tutorialPageBillsP2;

  /// No description provided for @tutorialPageReportsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios'**
  String get tutorialPageReportsTitle;

  /// No description provided for @tutorialPageReportsP1.
  ///
  /// In pt, this message translates to:
  /// **'Veja a evolução de gastos e receitas ao longo dos meses.'**
  String get tutorialPageReportsP1;

  /// No description provided for @tutorialPageReportsP2.
  ///
  /// In pt, this message translates to:
  /// **'Compare períodos para entender para onde vai o seu dinheiro.'**
  String get tutorialPageReportsP2;

  /// No description provided for @tutorialPageGoalsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Metas de economia'**
  String get tutorialPageGoalsTitle;

  /// No description provided for @tutorialPageGoalsP1.
  ///
  /// In pt, this message translates to:
  /// **'Defina objetivos e um valor a guardar para cada um.'**
  String get tutorialPageGoalsP1;

  /// No description provided for @tutorialPageGoalsP2.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhe o progresso e a estimativa de quando vai alcançá-los.'**
  String get tutorialPageGoalsP2;

  /// No description provided for @tutorialPageWalletsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Carteiras'**
  String get tutorialPageWalletsTitle;

  /// No description provided for @tutorialPageWalletsP1.
  ///
  /// In pt, this message translates to:
  /// **'Organize seu dinheiro por conta ou carteira.'**
  String get tutorialPageWalletsP1;

  /// No description provided for @tutorialPageWalletsP2.
  ///
  /// In pt, this message translates to:
  /// **'Veja o saldo real de cada uma e o total consolidado.'**
  String get tutorialPageWalletsP2;

  /// No description provided for @helpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Central de Ajuda'**
  String get helpTitle;

  /// No description provided for @helpSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Tire suas dúvidas e aprenda a usar cada recurso do SaldoCerto.'**
  String get helpSubtitle;

  /// No description provided for @helpAiTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tire dúvidas com a IA'**
  String get helpAiTitle;

  /// No description provided for @helpAiSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte como usar o app: onde fica algo, como fazer, o que é cada parte.'**
  String get helpAiSubtitle;

  /// No description provided for @helpAiHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: como exporto meus dados?'**
  String get helpAiHint;

  /// No description provided for @helpAiError.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui responder agora. Tente de novo ou veja os guias abaixo.'**
  String get helpAiError;

  /// No description provided for @helpOpenScreen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir {screen}'**
  String helpOpenScreen(String screen);

  /// No description provided for @helpSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar dúvidas e funções'**
  String get helpSearchHint;

  /// No description provided for @helpFaqSection.
  ///
  /// In pt, this message translates to:
  /// **'Perguntas frequentes'**
  String get helpFaqSection;

  /// No description provided for @helpGuideSection.
  ///
  /// In pt, this message translates to:
  /// **'Guia de funções'**
  String get helpGuideSection;

  /// No description provided for @helpPageTutorialsSection.
  ///
  /// In pt, this message translates to:
  /// **'Tutoriais por página'**
  String get helpPageTutorialsSection;

  /// No description provided for @helpReplayTutorial.
  ///
  /// In pt, this message translates to:
  /// **'Rever tutorial interativo'**
  String get helpReplayTutorial;

  /// No description provided for @helpNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado para \"{query}\"'**
  String helpNoResults(String query);

  /// No description provided for @helpFaqSalaryQ.
  ///
  /// In pt, this message translates to:
  /// **'Como defino meu salário?'**
  String get helpFaqSalaryQ;

  /// No description provided for @helpFaqSalaryA.
  ///
  /// In pt, this message translates to:
  /// **'No primeiro acesso o app pede seu salário mensal. Depois, você pode alterá-lo a qualquer momento no menu, em Perfil. Ele é a base do seu saldo do mês.'**
  String get helpFaqSalaryA;

  /// No description provided for @helpFaqBalanceQ.
  ///
  /// In pt, this message translates to:
  /// **'O que é o \"saldo\"?'**
  String get helpFaqBalanceQ;

  /// No description provided for @helpFaqBalanceA.
  ///
  /// In pt, this message translates to:
  /// **'É quanto ainda resta do seu salário no mês: pegamos o salário, somamos as receitas e subtraímos as despesas e contas do período. Ele aparece em destaque na tela Início.'**
  String get helpFaqBalanceA;

  /// No description provided for @helpFaqCategoriesQ.
  ///
  /// In pt, this message translates to:
  /// **'Como crio e organizo categorias?'**
  String get helpFaqCategoriesQ;

  /// No description provided for @helpFaqCategoriesA.
  ///
  /// In pt, this message translates to:
  /// **'Na aba Orçamento você cria categorias (ex.: Mercado, Transporte), escolhe cor e ícone e define um limite de gasto. O app mostra quanto já foi usado em cada uma.'**
  String get helpFaqCategoriesA;

  /// No description provided for @helpFaqAddTxQ.
  ///
  /// In pt, this message translates to:
  /// **'Como registro uma receita ou despesa?'**
  String get helpFaqAddTxQ;

  /// No description provided for @helpFaqAddTxA.
  ///
  /// In pt, this message translates to:
  /// **'Toque no botão + nas abas Início ou Lançamentos, escolha se é receita ou despesa, informe o valor, a categoria, a data e uma descrição. É possível editar ou excluir depois.'**
  String get helpFaqAddTxA;

  /// No description provided for @helpFaqRecurringQ.
  ///
  /// In pt, this message translates to:
  /// **'Como funcionam as contas fixas?'**
  String get helpFaqRecurringQ;

  /// No description provided for @helpFaqRecurringA.
  ///
  /// In pt, this message translates to:
  /// **'Na aba Contas Fixas você cadastra gastos que se repetem todo mês (aluguel, assinaturas) com o dia de vencimento. O app pode lembrar você antes de cada vencimento.'**
  String get helpFaqRecurringA;

  /// No description provided for @helpFaqWalletsQ.
  ///
  /// In pt, this message translates to:
  /// **'O que são as carteiras/contas?'**
  String get helpFaqWalletsQ;

  /// No description provided for @helpFaqWalletsA.
  ///
  /// In pt, this message translates to:
  /// **'Em Carteiras (no menu) você separa seu dinheiro por origem — conta corrente, dinheiro, poupança — e vincula cada lançamento a uma delas para acompanhar os saldos separadamente.'**
  String get helpFaqWalletsA;

  /// No description provided for @helpFaqGoalsQ.
  ///
  /// In pt, this message translates to:
  /// **'Como uso as metas de economia?'**
  String get helpFaqGoalsQ;

  /// No description provided for @helpFaqGoalsA.
  ///
  /// In pt, this message translates to:
  /// **'Em Metas (no menu) você define um objetivo com valor e prazo, registra os aportes e acompanha uma barra de progresso com uma estimativa de quando vai alcançá-lo.'**
  String get helpFaqGoalsA;

  /// No description provided for @helpFaqNotificationsQ.
  ///
  /// In pt, this message translates to:
  /// **'Como ativo os lembretes?'**
  String get helpFaqNotificationsQ;

  /// No description provided for @helpFaqNotificationsA.
  ///
  /// In pt, this message translates to:
  /// **'Em Configurações você liga os lembretes de contas a vencer, o resumo diário e os alertas de estouro de orçamento, escolhendo os horários. É preciso permitir notificações no aparelho.'**
  String get helpFaqNotificationsA;

  /// No description provided for @helpFaqPrivacyQ.
  ///
  /// In pt, this message translates to:
  /// **'Como escondo meus valores?'**
  String get helpFaqPrivacyQ;

  /// No description provided for @helpFaqPrivacyA.
  ///
  /// In pt, this message translates to:
  /// **'Toque no ícone de olho no topo da tela Início para ocultar todos os saldos e valores — útil em locais públicos. Toque de novo para mostrar.'**
  String get helpFaqPrivacyA;

  /// No description provided for @helpFaqLanguageQ.
  ///
  /// In pt, this message translates to:
  /// **'Posso mudar o idioma e a moeda?'**
  String get helpFaqLanguageQ;

  /// No description provided for @helpFaqLanguageA.
  ///
  /// In pt, this message translates to:
  /// **'Sim. Em Configurações você escolhe o idioma (português, inglês ou espanhol) e a moeda usada na exibição dos valores.'**
  String get helpFaqLanguageA;

  /// No description provided for @helpFaqReportsQ.
  ///
  /// In pt, this message translates to:
  /// **'Onde vejo relatórios e o calendário?'**
  String get helpFaqReportsQ;

  /// No description provided for @helpFaqReportsA.
  ///
  /// In pt, this message translates to:
  /// **'No menu você encontra Relatórios (gráficos por período e categoria), Calendário (lançamentos por dia) e Insights (dicas automáticas sobre seus gastos).'**
  String get helpFaqReportsA;

  /// No description provided for @helpFaqSecurityQ.
  ///
  /// In pt, this message translates to:
  /// **'Meus dados estão seguros?'**
  String get helpFaqSecurityQ;

  /// No description provided for @helpFaqSecurityA.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados ficam na sua conta protegida e só você tem acesso a eles. Você pode alterar a senha ou excluir a conta e todos os dados a qualquer momento em Configurações.'**
  String get helpFaqSecurityA;

  /// No description provided for @helpGuideDashboardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Início (painel)'**
  String get helpGuideDashboardTitle;

  /// No description provided for @helpGuideDashboardBody.
  ///
  /// In pt, this message translates to:
  /// **'Mostra o saldo disponível do mês, o total gasto e um gráfico dos gastos por categoria. Use as setas para trocar de mês e o ícone de olho para ocultar os valores.'**
  String get helpGuideDashboardBody;

  /// No description provided for @helpGuideTransactionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get helpGuideTransactionsTitle;

  /// No description provided for @helpGuideTransactionsBody.
  ///
  /// In pt, this message translates to:
  /// **'Lista todas as suas receitas e despesas do mês. Toque em + para adicionar, use a busca para encontrar um lançamento e toque em um item para editar ou excluir.'**
  String get helpGuideTransactionsBody;

  /// No description provided for @helpGuideBudgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento e categorias'**
  String get helpGuideBudgetTitle;

  /// No description provided for @helpGuideBudgetBody.
  ///
  /// In pt, this message translates to:
  /// **'Crie categorias com cor, ícone e limite de gasto. Acompanhe quanto já foi usado em cada uma e receba um alerta quando um limite for ultrapassado.'**
  String get helpGuideBudgetBody;

  /// No description provided for @helpGuideRecurringTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contas fixas'**
  String get helpGuideRecurringTitle;

  /// No description provided for @helpGuideRecurringBody.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre gastos que se repetem todo mês com o dia de vencimento. Ative os lembretes para ser avisado antes de cada conta vencer.'**
  String get helpGuideRecurringBody;

  /// No description provided for @helpGuideWalletsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Carteiras'**
  String get helpGuideWalletsTitle;

  /// No description provided for @helpGuideWalletsBody.
  ///
  /// In pt, this message translates to:
  /// **'Separe seu dinheiro por origem (conta, dinheiro, poupança). Vincule cada lançamento a uma carteira para acompanhar os saldos de forma independente.'**
  String get helpGuideWalletsBody;

  /// No description provided for @helpGuideGoalsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Metas de economia'**
  String get helpGuideGoalsTitle;

  /// No description provided for @helpGuideGoalsBody.
  ///
  /// In pt, this message translates to:
  /// **'Defina objetivos com valor e prazo, registre aportes e acompanhe o progresso com uma estimativa de quando você vai alcançar cada meta.'**
  String get helpGuideGoalsBody;

  /// No description provided for @helpGuideReportsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios, calendário e insights'**
  String get helpGuideReportsTitle;

  /// No description provided for @helpGuideReportsBody.
  ///
  /// In pt, this message translates to:
  /// **'Analise seus gastos com gráficos por período e categoria, veja os lançamentos dia a dia no calendário e receba dicas automáticas sobre seus hábitos financeiros.'**
  String get helpGuideReportsBody;

  /// No description provided for @helpGuideNotificationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get helpGuideNotificationsTitle;

  /// No description provided for @helpGuideNotificationsBody.
  ///
  /// In pt, this message translates to:
  /// **'Ligue lembretes de contas a vencer, resumo diário e alertas de estouro de orçamento em Configurações, escolhendo os horários de cada um.'**
  String get helpGuideNotificationsBody;

  /// No description provided for @helpGuidePrivacyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade e segurança'**
  String get helpGuidePrivacyTitle;

  /// No description provided for @helpGuidePrivacyBody.
  ///
  /// In pt, this message translates to:
  /// **'Oculte os valores com um toque no ícone de olho. Em Configurações você altera a senha ou exclui permanentemente a conta e todos os dados.'**
  String get helpGuidePrivacyBody;

  /// No description provided for @helpGuideSettingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações e conta'**
  String get helpGuideSettingsTitle;

  /// No description provided for @helpGuideSettingsBody.
  ///
  /// In pt, this message translates to:
  /// **'Ajuste idioma, moeda, tema e notificações, reveja este tutorial e gerencie sua conta. O menu lateral dá acesso a todas as telas do app.'**
  String get helpGuideSettingsBody;

  /// No description provided for @settingsAppearanceDesc.
  ///
  /// In pt, this message translates to:
  /// **'Tema claro, escuro ou do sistema'**
  String get settingsAppearanceDesc;

  /// No description provided for @settingsNotificationsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de contas, resumo diário e alertas'**
  String get settingsNotificationsDesc;

  /// No description provided for @settingsRegionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Idioma e moeda'**
  String get settingsRegionTitle;

  /// No description provided for @settingsRegionDesc.
  ///
  /// In pt, this message translates to:
  /// **'Idioma do app e moeda exibida'**
  String get settingsRegionDesc;

  /// No description provided for @settingsPrivacySectionDesc.
  ///
  /// In pt, this message translates to:
  /// **'Oculte seus saldos e valores'**
  String get settingsPrivacySectionDesc;

  /// No description provided for @settingsHelpDesc.
  ///
  /// In pt, this message translates to:
  /// **'Central de ajuda e tutorial'**
  String get settingsHelpDesc;

  /// No description provided for @settingsAccountDesc.
  ///
  /// In pt, this message translates to:
  /// **'Senha e exclusão da conta'**
  String get settingsAccountDesc;

  /// No description provided for @dataManagementTitle.
  ///
  /// In pt, this message translates to:
  /// **'Backup e restauração'**
  String get dataManagementTitle;

  /// No description provided for @dataManagementDesc.
  ///
  /// In pt, this message translates to:
  /// **'Exportar ou restaurar seus dados'**
  String get dataManagementDesc;

  /// No description provided for @dataExportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportar dados'**
  String get dataExportTitle;

  /// No description provided for @dataExportDesc.
  ///
  /// In pt, this message translates to:
  /// **'Salvar um backup (JSON) de tudo'**
  String get dataExportDesc;

  /// No description provided for @dataExportCsvTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportar transações (CSV)'**
  String get dataExportCsvTitle;

  /// No description provided for @dataExportCsvDesc.
  ///
  /// In pt, this message translates to:
  /// **'Planilha das suas transações (Excel/Sheets)'**
  String get dataExportCsvDesc;

  /// No description provided for @dataExportCsvShareText.
  ///
  /// In pt, this message translates to:
  /// **'Minhas transações do SaldoCerto'**
  String get dataExportCsvShareText;

  /// No description provided for @dataCsvDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get dataCsvDate;

  /// No description provided for @dataCsvDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get dataCsvDescription;

  /// No description provided for @dataCsvCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get dataCsvCategory;

  /// No description provided for @dataCsvAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get dataCsvAccount;

  /// No description provided for @dataCsvType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get dataCsvType;

  /// No description provided for @dataCsvAmount.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get dataCsvAmount;

  /// No description provided for @dataCsvTags.
  ///
  /// In pt, this message translates to:
  /// **'Etiquetas'**
  String get dataCsvTags;

  /// No description provided for @dataCsvTypeIncome.
  ///
  /// In pt, this message translates to:
  /// **'Receita'**
  String get dataCsvTypeIncome;

  /// No description provided for @dataCsvTypeExpense.
  ///
  /// In pt, this message translates to:
  /// **'Despesa'**
  String get dataCsvTypeExpense;

  /// No description provided for @dataExportShareText.
  ///
  /// In pt, this message translates to:
  /// **'Backup do SaldoCerto'**
  String get dataExportShareText;

  /// No description provided for @dataExportEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nada para exportar ainda.'**
  String get dataExportEmpty;

  /// No description provided for @dataImportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar dados'**
  String get dataImportTitle;

  /// No description provided for @dataImportDesc.
  ///
  /// In pt, this message translates to:
  /// **'Importar de um backup (colar o JSON)'**
  String get dataImportDesc;

  /// No description provided for @dataImportPasteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar backup'**
  String get dataImportPasteTitle;

  /// No description provided for @dataImportPasteWarning.
  ///
  /// In pt, this message translates to:
  /// **'Isto mescla os dados do backup na sua conta atual (por id). Precisa de conexão.'**
  String get dataImportPasteWarning;

  /// No description provided for @dataImportPasteHint.
  ///
  /// In pt, this message translates to:
  /// **'Cole aqui o conteúdo do arquivo de backup'**
  String get dataImportPasteHint;

  /// No description provided for @dataImportRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar'**
  String get dataImportRestore;

  /// No description provided for @dataImportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'{count} itens restaurados.'**
  String dataImportSuccess(int count);

  /// No description provided for @dataImportInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Backup inválido. Verifique o conteúdo colado.'**
  String get dataImportInvalid;

  /// No description provided for @settingsPasswordGoogleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Login pelo Google'**
  String get settingsPasswordGoogleTitle;

  /// No description provided for @settingsPasswordGoogleDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou com o Google — sua senha é gerenciada pela sua Conta Google.'**
  String get settingsPasswordGoogleDesc;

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

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar senha'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Confirme sua senha'**
  String get authConfirmPasswordRequired;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não coincidem'**
  String get authPasswordsDontMatch;

  /// No description provided for @authShowPassword.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar senha'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar senha'**
  String get authHidePassword;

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

  /// No description provided for @drawerSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar…'**
  String get drawerSearchHint;

  /// No description provided for @drawerNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado no menu.'**
  String get drawerNoResults;

  /// No description provided for @drawerDarkMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo escuro'**
  String get drawerDarkMode;

  /// No description provided for @drawerExpand.
  ///
  /// In pt, this message translates to:
  /// **'Expandir menu'**
  String get drawerExpand;

  /// No description provided for @drawerCollapse.
  ///
  /// In pt, this message translates to:
  /// **'Recolher menu'**
  String get drawerCollapse;

  /// No description provided for @drawerReportsOverview.
  ///
  /// In pt, this message translates to:
  /// **'Visão geral'**
  String get drawerReportsOverview;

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

  /// No description provided for @drawerLogoutPendingBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 alteração feita sem internet ainda não foi enviada. Se sair agora, ela será perdida.} other{{count} alterações feitas sem internet ainda não foram enviadas. Se sair agora, elas serão perdidas.}}'**
  String drawerLogoutPendingBody(int count);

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

  /// No description provided for @dashboardVariableExpensesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Gastos variáveis'**
  String get dashboardVariableExpensesLabel;

  /// No description provided for @dashboardSafeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Saldo seguro hoje'**
  String get dashboardSafeTitle;

  /// No description provided for @dashboardSafeBody.
  ///
  /// In pt, this message translates to:
  /// **'Pode gastar isso hoje sem estourar o mês.'**
  String get dashboardSafeBody;

  /// No description provided for @dashboardSafeSpentOut.
  ///
  /// In pt, this message translates to:
  /// **'Você já usou o limite de hoje. Segure até amanhã.'**
  String get dashboardSafeSpentOut;

  /// No description provided for @dashboardSafeOverBudget.
  ///
  /// In pt, this message translates to:
  /// **'Você já passou do orçamento deste mês.'**
  String get dashboardSafeOverBudget;

  /// No description provided for @infoSafeTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é o saldo seguro de hoje?'**
  String get infoSafeTitle;

  /// No description provided for @infoSafeBody.
  ///
  /// In pt, this message translates to:
  /// **'É quanto ainda sobra no mês dividido pelos dias que faltam — o quanto dá para gastar hoje sem furar o orçamento. Diminui conforme você lança os gastos de hoje.'**
  String get infoSafeBody;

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

  /// No description provided for @cardInvoiceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fatura de {month}'**
  String cardInvoiceTitle(String month);

  /// No description provided for @cardInvoiceClosingOn.
  ///
  /// In pt, this message translates to:
  /// **'Fecha em {date}'**
  String cardInvoiceClosingOn(String date);

  /// No description provided for @cardInvoiceDueOn.
  ///
  /// In pt, this message translates to:
  /// **'Vence em {date}'**
  String cardInvoiceDueOn(String date);

  /// No description provided for @cardInvoiceBestDay.
  ///
  /// In pt, this message translates to:
  /// **'Melhor dia de compra: dia {day}'**
  String cardInvoiceBestDay(int day);

  /// No description provided for @cardInvoicePay.
  ///
  /// In pt, this message translates to:
  /// **'Pagar fatura'**
  String get cardInvoicePay;

  /// No description provided for @cardInvoiceEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento nesta fatura.'**
  String get cardInvoiceEmpty;

  /// No description provided for @cardInvoiceEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar cartão'**
  String get cardInvoiceEdit;

  /// No description provided for @dashboardUncategorized.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get dashboardUncategorized;

  /// No description provided for @dashboardTrendTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tendência (6 meses)'**
  String get dashboardTrendTitle;

  /// No description provided for @dashboardSpendingByCategory.
  ///
  /// In pt, this message translates to:
  /// **'Gastos por categoria'**
  String get dashboardSpendingByCategory;

  /// No description provided for @dashboardToggleLegend.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar/ocultar descrição'**
  String get dashboardToggleLegend;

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

  /// No description provided for @monthSwitcherPrev.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get monthSwitcherPrev;

  /// No description provided for @monthSwitcherNext.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get monthSwitcherNext;

  /// No description provided for @dashboardBudgetsByCategory.
  ///
  /// In pt, this message translates to:
  /// **'Orçamentos por categoria'**
  String get dashboardBudgetsByCategory;

  /// No description provided for @dashboardShowMore.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais ({count})'**
  String dashboardShowMore(int count);

  /// No description provided for @dashboardShowLess.
  ///
  /// In pt, this message translates to:
  /// **'Ver menos'**
  String get dashboardShowLess;

  /// No description provided for @method503020Title.
  ///
  /// In pt, this message translates to:
  /// **'Método 50/30/20'**
  String get method503020Title;

  /// No description provided for @bucketNeeds.
  ///
  /// In pt, this message translates to:
  /// **'Necessidades'**
  String get bucketNeeds;

  /// No description provided for @bucketWants.
  ///
  /// In pt, this message translates to:
  /// **'Desejos'**
  String get bucketWants;

  /// No description provided for @bucketSavings.
  ///
  /// In pt, this message translates to:
  /// **'Poupança'**
  String get bucketSavings;

  /// No description provided for @method503020PromptTitle.
  ///
  /// In pt, this message translates to:
  /// **'Experimentar o método 50/30/20?'**
  String get method503020PromptTitle;

  /// No description provided for @method503020PromptMessage.
  ///
  /// In pt, this message translates to:
  /// **'Divide sua renda em 50% necessidades, 30% desejos e 20% poupança. Vamos organizar suas categorias automaticamente — você ajusta depois em Configurações.'**
  String get method503020PromptMessage;

  /// No description provided for @method503020PromptEnable.
  ///
  /// In pt, this message translates to:
  /// **'Ativar'**
  String get method503020PromptEnable;

  /// No description provided for @method503020Toggle.
  ///
  /// In pt, this message translates to:
  /// **'Método 50/30/20'**
  String get method503020Toggle;

  /// No description provided for @method503020ToggleDesc.
  ///
  /// In pt, this message translates to:
  /// **'Metas por balde (50% necessidades · 30% desejos · 20% poupança)'**
  String get method503020ToggleDesc;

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

  /// No description provided for @txFilterMenuTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar e exibir'**
  String get txFilterMenuTooltip;

  /// No description provided for @txHideTags.
  ///
  /// In pt, this message translates to:
  /// **'Esconder etiquetas'**
  String get txHideTags;

  /// No description provided for @txExpandText.
  ///
  /// In pt, this message translates to:
  /// **'Texto completo'**
  String get txExpandText;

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

  /// No description provided for @txClearFilters.
  ///
  /// In pt, this message translates to:
  /// **'Limpar filtros'**
  String get txClearFilters;

  /// No description provided for @txDayToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get txDayToday;

  /// No description provided for @txDayYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get txDayYesterday;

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

  /// No description provided for @txBudgetAlertTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirma esse gasto?'**
  String get txBudgetAlertTitle;

  /// No description provided for @txBudgetAlertOverBody.
  ///
  /// In pt, this message translates to:
  /// **'Isso te deixa {amount} no vermelho em {category}. Confirma mesmo?'**
  String txBudgetAlertOverBody(String amount, String category);

  /// No description provided for @txBudgetAlertNearBody.
  ///
  /// In pt, this message translates to:
  /// **'Isso usa {percent}% do orçamento de {category}. Restam {amount}. Confirma?'**
  String txBudgetAlertNearBody(int percent, String category, String amount);

  /// No description provided for @txBudgetAlertConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Gastar assim mesmo'**
  String get txBudgetAlertConfirm;

  /// No description provided for @settingsWeeklyReview.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento semanal'**
  String get settingsWeeklyReview;

  /// No description provided for @settingsWeeklyReviewDesc.
  ///
  /// In pt, this message translates to:
  /// **'Todo domingo, um resumo de como foi sua semana: o que você segurou e o que estourou.'**
  String get settingsWeeklyReviewDesc;

  /// No description provided for @settingsWeeklyReviewTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário do fechamento'**
  String get settingsWeeklyReviewTime;

  /// No description provided for @notifWeeklyChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento semanal'**
  String get notifWeeklyChannelName;

  /// No description provided for @notifWeeklyChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Resumo da sua semana aos domingos.'**
  String get notifWeeklyChannelDesc;

  /// No description provided for @notifWeeklyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como foi sua semana?'**
  String get notifWeeklyTitle;

  /// No description provided for @notifWeeklyBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja o que você segurou e o que estourou — e comece a nova semana no controle.'**
  String get notifWeeklyBody;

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

  /// No description provided for @txTransfer.
  ///
  /// In pt, this message translates to:
  /// **'Transferência'**
  String get txTransfer;

  /// Accessibility label for a color swatch in the picker.
  ///
  /// In pt, this message translates to:
  /// **'Cor {index}'**
  String a11yColorOption(int index);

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

  /// No description provided for @txTagsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Etiquetas'**
  String get txTagsLabel;

  /// No description provided for @txTagsHint.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar etiqueta'**
  String get txTagsHint;

  /// No description provided for @txTagsAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar etiqueta'**
  String get txTagsAdd;

  /// No description provided for @txTagFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get txTagFilterAll;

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

  /// No description provided for @txInstallmentEndsOn.
  ///
  /// In pt, this message translates to:
  /// **'Última parcela em {month}'**
  String txInstallmentEndsOn(String month);

  /// No description provided for @txCardInvoiceInfo.
  ///
  /// In pt, this message translates to:
  /// **'Entra na fatura de {month} · vence {due}'**
  String txCardInvoiceInfo(String month, String due);

  /// No description provided for @txAmountParcel.
  ///
  /// In pt, this message translates to:
  /// **'Valor da parcela'**
  String get txAmountParcel;

  /// No description provided for @txInstallmentByTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get txInstallmentByTotal;

  /// No description provided for @txInstallmentByParcel.
  ///
  /// In pt, this message translates to:
  /// **'Parcela'**
  String get txInstallmentByParcel;

  /// No description provided for @txInstallmentCashPrice.
  ///
  /// In pt, this message translates to:
  /// **'Valor à vista (opcional)'**
  String get txInstallmentCashPrice;

  /// No description provided for @txInstallmentPreviewTotal.
  ///
  /// In pt, this message translates to:
  /// **'{count}x de {parcel} · total {total}'**
  String txInstallmentPreviewTotal(int count, String parcel, String total);

  /// No description provided for @txInstallmentInterest.
  ///
  /// In pt, this message translates to:
  /// **'Juros: {amount}'**
  String txInstallmentInterest(String amount);

  /// No description provided for @txInstallmentInterestRate.
  ///
  /// In pt, this message translates to:
  /// **'Juros: {amount} · ~{rate}% ao mês'**
  String txInstallmentInterestRate(String amount, String rate);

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

  /// No description provided for @onboardingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vamos começar o SaldoCerto 🚀'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Diga sua renda mensal e o SaldoCerto te mostra quanto você pode gastar hoje sem furar o mês.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingPrivacyNote.
  ///
  /// In pt, this message translates to:
  /// **'Privado: a gente nunca pede o acesso ao seu banco.'**
  String get onboardingPrivacyNote;

  /// No description provided for @onboardingSalaryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Renda mensal líquida (R\$)'**
  String get onboardingSalaryLabel;

  /// No description provided for @onboardingCategoriesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Categorias iniciais'**
  String get onboardingCategoriesTitle;

  /// No description provided for @onboardingCategoriesHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ativar ou desativar as categorias que deseja acompanhar:'**
  String get onboardingCategoriesHint;

  /// No description provided for @onboardingFinishButton.
  ///
  /// In pt, this message translates to:
  /// **'Concluir e Começar'**
  String get onboardingFinishButton;

  /// No description provided for @onboardingNext.
  ///
  /// In pt, this message translates to:
  /// **'Avançar'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get onboardingBack;

  /// No description provided for @onboardingNotifTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fique por dentro 🔔'**
  String get onboardingNotifTitle;

  /// No description provided for @onboardingNotifSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Ative lembretes para não perder o vencimento das contas e manter seus registros em dia. Você pode ajustar tudo depois nas Configurações.'**
  String get onboardingNotifSubtitle;

  /// No description provided for @onboardingNotifEnable.
  ///
  /// In pt, this message translates to:
  /// **'Deseja receber lembretes?'**
  String get onboardingNotifEnable;

  /// No description provided for @profileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfil do Usuário'**
  String get profileTitle;

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Perfil atualizado com sucesso!'**
  String get profileUpdateSuccess;

  /// No description provided for @profileDefaultName.
  ///
  /// In pt, this message translates to:
  /// **'Usuário SaldoCerto'**
  String get profileDefaultName;

  /// No description provided for @profileActiveAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta Ativa'**
  String get profileActiveAccount;

  /// No description provided for @profilePersonalInfo.
  ///
  /// In pt, this message translates to:
  /// **'Informações pessoais'**
  String get profilePersonalInfo;

  /// No description provided for @profileFullNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get profileFullNameLabel;

  /// No description provided for @profileFullNameValidation.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu nome'**
  String get profileFullNameValidation;

  /// No description provided for @editNameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar nome'**
  String get editNameTitle;

  /// No description provided for @profileExpectedMonthlyIncomeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Renda mensal esperada'**
  String get profileExpectedMonthlyIncomeLabel;

  /// No description provided for @profileSaveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get profileSaveChanges;

  /// No description provided for @profileMonthlyIncome.
  ///
  /// In pt, this message translates to:
  /// **'Renda mensal'**
  String get profileMonthlyIncome;

  /// No description provided for @profileMonthlyIncomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Atualize seu salário/renda do mês.'**
  String get profileMonthlyIncomeSubtitle;

  /// No description provided for @budgetEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma categoria ainda.\nCrie categorias para organizar seus gastos.'**
  String get budgetEmptyMessage;

  /// No description provided for @budgetNewCategory.
  ///
  /// In pt, this message translates to:
  /// **'Nova categoria'**
  String get budgetNewCategory;

  /// No description provided for @budgetExpectedIncome.
  ///
  /// In pt, this message translates to:
  /// **'Renda esperada'**
  String get budgetExpectedIncome;

  /// No description provided for @budgetTotalBudgeted.
  ///
  /// In pt, this message translates to:
  /// **'Total orçado'**
  String get budgetTotalBudgeted;

  /// No description provided for @budgetExceeded.
  ///
  /// In pt, this message translates to:
  /// **'Excedido'**
  String get budgetExceeded;

  /// No description provided for @budgetFreeToBudget.
  ///
  /// In pt, this message translates to:
  /// **'Livre a orçar'**
  String get budgetFreeToBudget;

  /// No description provided for @budgetSuggestLimitsButton.
  ///
  /// In pt, this message translates to:
  /// **'Sugerir limites'**
  String get budgetSuggestLimitsButton;

  /// No description provided for @budgetSuggestLimitsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Distribuir seu salário nas categorias?'**
  String get budgetSuggestLimitsTitle;

  /// No description provided for @budgetSuggestLimitsBody.
  ///
  /// In pt, this message translates to:
  /// **'Vou sugerir um limite mensal para as categorias que ainda estão sem, dividindo o que sobra da sua renda entre elas. Você pode ajustar qualquer valor depois.'**
  String get budgetSuggestLimitsBody;

  /// No description provided for @budgetSuggestLimitsConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Distribuir'**
  String get budgetSuggestLimitsConfirm;

  /// No description provided for @budgetSuggestLimitsDone.
  ///
  /// In pt, this message translates to:
  /// **'{count} categorias com limite sugerido'**
  String budgetSuggestLimitsDone(int count);

  /// No description provided for @budgetSuggestLimitsNothing.
  ///
  /// In pt, this message translates to:
  /// **'Nada a sugerir agora — defina seu salário ou ajuste as categorias.'**
  String get budgetSuggestLimitsNothing;

  /// No description provided for @budgetSpentOfLimit.
  ///
  /// In pt, this message translates to:
  /// **'{spent} de {limit}'**
  String budgetSpentOfLimit(String spent, String limit);

  /// No description provided for @budgetSpentNoLimit.
  ///
  /// In pt, this message translates to:
  /// **'{spent} gasto (sem limite)'**
  String budgetSpentNoLimit(String spent);

  /// No description provided for @budgetExceededBy.
  ///
  /// In pt, this message translates to:
  /// **'Excedido em {amount}'**
  String budgetExceededBy(String amount);

  /// No description provided for @budgetRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Resta {amount}'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetRolloverBadge.
  ///
  /// In pt, this message translates to:
  /// **'+{amount} acumulado'**
  String budgetRolloverBadge(String amount);

  /// No description provided for @categoryRolloverToggle.
  ///
  /// In pt, this message translates to:
  /// **'Acumular sobra'**
  String get categoryRolloverToggle;

  /// No description provided for @categoryRolloverToggleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'A sobra do mês anterior soma a este orçamento'**
  String get categoryRolloverToggleSubtitle;

  /// No description provided for @budgetEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get budgetEdit;

  /// No description provided for @budgetDeleteCategoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir categoria'**
  String get budgetDeleteCategoryTitle;

  /// No description provided for @budgetDeleteCategoryConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir \"{name}\"? Os lançamentos ligados a ela ficarão sem categoria.'**
  String budgetDeleteCategoryConfirm(String name);

  /// No description provided for @budgetEditCategory.
  ///
  /// In pt, this message translates to:
  /// **'Editar Categoria'**
  String get budgetEditCategory;

  /// No description provided for @budgetNewCategoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova Categoria'**
  String get budgetNewCategoryTitle;

  /// No description provided for @budgetCategoryNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da categoria'**
  String get budgetCategoryNameLabel;

  /// No description provided for @budgetCategoryNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe um nome'**
  String get budgetCategoryNameRequired;

  /// No description provided for @budgetMonthlyLimitLabel.
  ///
  /// In pt, this message translates to:
  /// **'Limite mensal planejado (R\$)'**
  String get budgetMonthlyLimitLabel;

  /// No description provided for @budgetInvalidValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor inválido'**
  String get budgetInvalidValue;

  /// No description provided for @budgetIconLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ícone representativo'**
  String get budgetIconLabel;

  /// No description provided for @budgetColorLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cor temática'**
  String get budgetColorLabel;

  /// No description provided for @budgetSaveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get budgetSaveChanges;

  /// No description provided for @budgetAddCategory.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Categoria'**
  String get budgetAddCategory;

  /// No description provided for @goalsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Metas de Economia'**
  String get goalsTitle;

  /// No description provided for @emergencyFundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reserva de emergência'**
  String get emergencyFundTitle;

  /// No description provided for @emergencyFundMonths.
  ///
  /// In pt, this message translates to:
  /// **'{months} meses guardados'**
  String emergencyFundMonths(String months);

  /// No description provided for @emergencyFundRecommended.
  ///
  /// In pt, this message translates to:
  /// **'Recomendado: {value} (6 meses de despesa)'**
  String emergencyFundRecommended(String value);

  /// No description provided for @emergencyFundSet.
  ///
  /// In pt, this message translates to:
  /// **'Definir como reserva'**
  String get emergencyFundSet;

  /// No description provided for @emergencyFundUnset.
  ///
  /// In pt, this message translates to:
  /// **'Remover reserva'**
  String get emergencyFundUnset;

  /// No description provided for @goalsTargetDateOptional.
  ///
  /// In pt, this message translates to:
  /// **'Data-alvo (opcional)'**
  String get goalsTargetDateOptional;

  /// No description provided for @goalsTargetDateSet.
  ///
  /// In pt, this message translates to:
  /// **'Data-alvo: {date}'**
  String goalsTargetDateSet(String date);

  /// No description provided for @goalsClearTargetDate.
  ///
  /// In pt, this message translates to:
  /// **'Remover data'**
  String get goalsClearTargetDate;

  /// No description provided for @goalsPaceForecast.
  ///
  /// In pt, this message translates to:
  /// **'Meta em {date} · guarde {value}/mês'**
  String goalsPaceForecast(String date, String value);

  /// No description provided for @goalsPaceOverdue.
  ///
  /// In pt, this message translates to:
  /// **'Prazo vencido · faltam {value}'**
  String goalsPaceOverdue(String value);

  /// No description provided for @goalsNewGoal.
  ///
  /// In pt, this message translates to:
  /// **'Nova meta'**
  String get goalsNewGoal;

  /// No description provided for @goalsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma meta ainda.\nCrie uma meta para guardar o que sobra do salário.'**
  String get goalsEmpty;

  /// No description provided for @goalsAchieved.
  ///
  /// In pt, this message translates to:
  /// **'Meta conquistada! 🎉'**
  String get goalsAchieved;

  /// No description provided for @goalsProgressPercent.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% do objetivo'**
  String goalsProgressPercent(int percent);

  /// No description provided for @goalsForecast.
  ///
  /// In pt, this message translates to:
  /// **'Previsão: com a sobra atual, conclua em ~{months, plural, one{{months} mês} other{{months} meses}}!'**
  String goalsForecast(int months);

  /// No description provided for @goalsOfAmount.
  ///
  /// In pt, this message translates to:
  /// **' de {amount}'**
  String goalsOfAmount(String amount);

  /// No description provided for @goalsRemainingAmount.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {amount}'**
  String goalsRemainingAmount(String amount);

  /// No description provided for @goalsSaveAmount.
  ///
  /// In pt, this message translates to:
  /// **'Guardar valor'**
  String get goalsSaveAmount;

  /// No description provided for @goalsDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir meta'**
  String get goalsDeleteTitle;

  /// No description provided for @goalsDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Deseja realmente excluir \"{name}\"?'**
  String goalsDeleteConfirm(String name);

  /// No description provided for @goalsEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get goalsEdit;

  /// No description provided for @goalsEditGoal.
  ///
  /// In pt, this message translates to:
  /// **'Editar meta'**
  String get goalsEditGoal;

  /// No description provided for @goalsNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get goalsNameLabel;

  /// No description provided for @goalsNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Reserva, viagem...'**
  String get goalsNameHint;

  /// No description provided for @goalsNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe um nome'**
  String get goalsNameRequired;

  /// No description provided for @goalsTargetLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor da meta'**
  String get goalsTargetLabel;

  /// No description provided for @goalsCreateGoal.
  ///
  /// In pt, this message translates to:
  /// **'Criar meta'**
  String get goalsCreateGoal;

  /// No description provided for @goalsDepositTitle.
  ///
  /// In pt, this message translates to:
  /// **'Guardar em \"{name}\"'**
  String goalsDepositTitle(String name);

  /// No description provided for @goalsDeposit.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get goalsDeposit;

  /// No description provided for @recurringEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conta fixa cadastrada.\nAdicione aluguel, assinaturas e outras contas mensais.'**
  String get recurringEmptyMessage;

  /// No description provided for @recurringNewBill.
  ///
  /// In pt, this message translates to:
  /// **'Nova conta'**
  String get recurringNewBill;

  /// No description provided for @recurringFixedCommitments.
  ///
  /// In pt, this message translates to:
  /// **'Compromissos Fixos'**
  String get recurringFixedCommitments;

  /// No description provided for @recurringMonthlyActiveTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total mensal de contas ativas'**
  String get recurringMonthlyActiveTotal;

  /// No description provided for @recurringMonthlyIncomeTotal.
  ///
  /// In pt, this message translates to:
  /// **'Receitas recorrentes'**
  String get recurringMonthlyIncomeTotal;

  /// No description provided for @recurringTypeExpense.
  ///
  /// In pt, this message translates to:
  /// **'Despesa'**
  String get recurringTypeExpense;

  /// No description provided for @recurringTypeIncome.
  ///
  /// In pt, this message translates to:
  /// **'Receita'**
  String get recurringTypeIncome;

  /// No description provided for @recurringPausedBadge.
  ///
  /// In pt, this message translates to:
  /// **'PAUSADA'**
  String get recurringPausedBadge;

  /// No description provided for @recurringDueOnDay.
  ///
  /// In pt, this message translates to:
  /// **'vence dia {day}'**
  String recurringDueOnDay(int day);

  /// No description provided for @recurringReceiveOnDay.
  ///
  /// In pt, this message translates to:
  /// **'recebe dia {day}'**
  String recurringReceiveOnDay(int day);

  /// No description provided for @recurringStatusPausedPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Pausada · período'**
  String get recurringStatusPausedPeriod;

  /// No description provided for @recurringStatusPausedPermanent.
  ///
  /// In pt, this message translates to:
  /// **'Pausada · permanente'**
  String get recurringStatusPausedPermanent;

  /// No description provided for @recurringStatusPermanent.
  ///
  /// In pt, this message translates to:
  /// **'Permanente · {due}'**
  String recurringStatusPermanent(String due);

  /// No description provided for @recurringStatusInstallment.
  ///
  /// In pt, this message translates to:
  /// **'Parcela {current}/{total} · {due}'**
  String recurringStatusInstallment(int current, int total, String due);

  /// No description provided for @recurringStatusStartsIn.
  ///
  /// In pt, this message translates to:
  /// **'Começa em {month}'**
  String recurringStatusStartsIn(String month);

  /// No description provided for @recurringStatusEndedIn.
  ///
  /// In pt, this message translates to:
  /// **'Encerrada em {month}'**
  String recurringStatusEndedIn(String month);

  /// No description provided for @recurringStatusPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Período · {due}'**
  String recurringStatusPeriod(String due);

  /// No description provided for @recurringStartMonthHelp.
  ///
  /// In pt, this message translates to:
  /// **'Mês inicial'**
  String get recurringStartMonthHelp;

  /// No description provided for @recurringDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get recurringDeleteTitle;

  /// No description provided for @recurringDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir \"{name}\"?'**
  String recurringDeleteConfirm(String name);

  /// No description provided for @recurringEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar conta fixa'**
  String get recurringEditTitle;

  /// No description provided for @recurringNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova conta fixa'**
  String get recurringNewTitle;

  /// No description provided for @recurringNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get recurringNameLabel;

  /// No description provided for @recurringNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Aluguel, Netflix, financiamento...'**
  String get recurringNameHint;

  /// No description provided for @recurringNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe um nome'**
  String get recurringNameRequired;

  /// No description provided for @recurringDueDayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dia do vencimento'**
  String get recurringDueDayLabel;

  /// No description provided for @recurringDayOption.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day}'**
  String recurringDayOption(int day);

  /// No description provided for @recurringCategoryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get recurringCategoryLabel;

  /// No description provided for @recurringNoCategory.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get recurringNoCategory;

  /// No description provided for @recurringTypePermanent.
  ///
  /// In pt, this message translates to:
  /// **'Permanente'**
  String get recurringTypePermanent;

  /// No description provided for @recurringTypePeriod.
  ///
  /// In pt, this message translates to:
  /// **'Período'**
  String get recurringTypePeriod;

  /// No description provided for @recurringStartMonthButton.
  ///
  /// In pt, this message translates to:
  /// **'Mês inicial: {month}'**
  String recurringStartMonthButton(String month);

  /// No description provided for @recurringActiveSinceButton.
  ///
  /// In pt, this message translates to:
  /// **'Vigente desde: {month}'**
  String recurringActiveSinceButton(String month);

  /// No description provided for @recurringMonthsCountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade de meses'**
  String get recurringMonthsCountLabel;

  /// No description provided for @recurringMonthsOption.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} meses}}'**
  String recurringMonthsOption(int count);

  /// No description provided for @recurringActiveUntil.
  ///
  /// In pt, this message translates to:
  /// **'Ativa até {month} ({count, plural, other{{count} parcelas}})'**
  String recurringActiveUntil(String month, int count);

  /// No description provided for @recurringAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get recurringAdd;

  /// No description provided for @recurringResume.
  ///
  /// In pt, this message translates to:
  /// **'Retomar'**
  String get recurringResume;

  /// No description provided for @recurringPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get recurringPause;

  /// No description provided for @accountTypeChecking.
  ///
  /// In pt, this message translates to:
  /// **'Conta corrente'**
  String get accountTypeChecking;

  /// No description provided for @accountTypeSavings.
  ///
  /// In pt, this message translates to:
  /// **'Poupança'**
  String get accountTypeSavings;

  /// No description provided for @accountTypeCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro'**
  String get accountTypeCash;

  /// No description provided for @accountTypeCreditCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão de crédito'**
  String get accountTypeCreditCard;

  /// No description provided for @accountsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Carteiras & Contas'**
  String get accountsTitle;

  /// No description provided for @accountsTransferTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Transferir / Pagar fatura'**
  String get accountsTransferTooltip;

  /// No description provided for @accountsNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova conta'**
  String get accountsNew;

  /// No description provided for @accountsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conta ainda.\nCrie contas, carteiras ou cartões para separar seu dinheiro.'**
  String get accountsEmpty;

  /// No description provided for @accountsTransferButton.
  ///
  /// In pt, this message translates to:
  /// **'Transferir saldo ou pagar fatura'**
  String get accountsTransferButton;

  /// No description provided for @accountsMonthMovement.
  ///
  /// In pt, this message translates to:
  /// **'Mês: +{income} / -{expense}'**
  String accountsMonthMovement(String income, String expense);

  /// No description provided for @accountsMonthInvoice.
  ///
  /// In pt, this message translates to:
  /// **'Fatura do mês'**
  String get accountsMonthInvoice;

  /// No description provided for @accountsLimit.
  ///
  /// In pt, this message translates to:
  /// **'Limite {amount}'**
  String accountsLimit(String amount);

  /// No description provided for @accountsClosingDaySuffix.
  ///
  /// In pt, this message translates to:
  /// **' · fecha dia {day}'**
  String accountsClosingDaySuffix(int day);

  /// No description provided for @accountsDueDaySuffix.
  ///
  /// In pt, this message translates to:
  /// **' · vence dia {day}'**
  String accountsDueDaySuffix(int day);

  /// No description provided for @accountsEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Conta'**
  String get accountsEditTitle;

  /// No description provided for @accountsNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova Conta'**
  String get accountsNewTitle;

  /// No description provided for @accountsNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get accountsNameLabel;

  /// No description provided for @accountsNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nubank, Carteira, Itaú...'**
  String get accountsNameHint;

  /// No description provided for @accountsNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe um nome'**
  String get accountsNameRequired;

  /// No description provided for @accountsTypeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de Conta'**
  String get accountsTypeLabel;

  /// No description provided for @accountsCardLimitLabel.
  ///
  /// In pt, this message translates to:
  /// **'Limite do Cartão'**
  String get accountsCardLimitLabel;

  /// No description provided for @accountsOpeningBalanceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Saldo inicial'**
  String get accountsOpeningBalanceLabel;

  /// No description provided for @accountsOpeningBalanceHint.
  ///
  /// In pt, this message translates to:
  /// **'Saldo atual desta conta'**
  String get accountsOpeningBalanceHint;

  /// No description provided for @accountsBalanceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Saldo'**
  String get accountsBalanceLabel;

  /// No description provided for @accountsTotalBalance.
  ///
  /// In pt, this message translates to:
  /// **'Saldo total'**
  String get accountsTotalBalance;

  /// No description provided for @accountsOpeningDayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dia Abertura'**
  String get accountsOpeningDayLabel;

  /// No description provided for @accountsClosingDayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dia Fechamento'**
  String get accountsClosingDayLabel;

  /// No description provided for @accountsDueDayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dia Vencimento'**
  String get accountsDueDayLabel;

  /// No description provided for @accountsCardCycleSummary.
  ///
  /// In pt, this message translates to:
  /// **'Abre dia {open} · fecha dia {close} · vence dia {due}'**
  String accountsCardCycleSummary(int open, int close, int due);

  /// No description provided for @accountsDayOption.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day}'**
  String accountsDayOption(int day);

  /// No description provided for @accountsCardCycleHelp.
  ///
  /// In pt, this message translates to:
  /// **'A fatura abre no dia seguinte ao fechamento e vence no dia de vencimento.'**
  String get accountsCardCycleHelp;

  /// No description provided for @accountsCardOpen.
  ///
  /// In pt, this message translates to:
  /// **'Aberta'**
  String get accountsCardOpen;

  /// No description provided for @accountsCardClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechada'**
  String get accountsCardClosed;

  /// No description provided for @accountsCardClosesIn.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Fecha hoje} =1{Fecha amanhã} other{Fecha em {days} dias}}'**
  String accountsCardClosesIn(int days);

  /// No description provided for @accountsCardDueIn.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Vence hoje} =1{Vence amanhã} other{Vence em {days} dias}}'**
  String accountsCardDueIn(int days);

  /// No description provided for @accountsCardClosingDay.
  ///
  /// In pt, this message translates to:
  /// **'fecha dia {day}'**
  String accountsCardClosingDay(int day);

  /// No description provided for @accountsCardDueDay.
  ///
  /// In pt, this message translates to:
  /// **'vence dia {day}'**
  String accountsCardDueDay(int day);

  /// No description provided for @accountsColorLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cor identificadora'**
  String get accountsColorLabel;

  /// No description provided for @accountsIconLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ícone'**
  String get accountsIconLabel;

  /// No description provided for @accountsSaveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get accountsSaveChanges;

  /// No description provided for @accountsCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar Conta'**
  String get accountsCreate;

  /// No description provided for @insightsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Assistente & Insights'**
  String get insightsTitle;

  /// No description provided for @insightsAssistantTitle.
  ///
  /// In pt, this message translates to:
  /// **'Assistente Inteligente'**
  String get insightsAssistantTitle;

  /// No description provided for @insightsAssistantSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Recomendações e alertas automáticos em tempo real baseados no seu comportamento.'**
  String get insightsAssistantSubtitle;

  /// No description provided for @insightsSectionAnalysesAlerts.
  ///
  /// In pt, this message translates to:
  /// **'ANÁLISES E ALERTAS DO MÊS'**
  String get insightsSectionAnalysesAlerts;

  /// No description provided for @insightsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma análise para este mês ainda. Registre lançamentos e os insights aparecem aqui.'**
  String get insightsEmpty;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por descrição, valor...'**
  String get searchHint;

  /// No description provided for @searchFilterIncomes.
  ///
  /// In pt, this message translates to:
  /// **'Receitas'**
  String get searchFilterIncomes;

  /// No description provided for @searchFilterExpenses.
  ///
  /// In pt, this message translates to:
  /// **'Despesas'**
  String get searchFilterExpenses;

  /// No description provided for @searchWalletHint.
  ///
  /// In pt, this message translates to:
  /// **'Carteira'**
  String get searchWalletHint;

  /// No description provided for @searchAllWallets.
  ///
  /// In pt, this message translates to:
  /// **'Todas carteiras'**
  String get searchAllWallets;

  /// No description provided for @searchCategoryHint.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get searchCategoryHint;

  /// No description provided for @searchAllCategories.
  ///
  /// In pt, this message translates to:
  /// **'Todas categorias'**
  String get searchAllCategories;

  /// No description provided for @searchEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento encontrado.\nTente alterar os filtros ou o texto buscado.'**
  String get searchEmpty;

  /// No description provided for @searchClearFilters.
  ///
  /// In pt, this message translates to:
  /// **'Limpar Filtros'**
  String get searchClearFilters;

  /// No description provided for @searchResultCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{1 resultado} other{{count} resultados}}'**
  String searchResultCount(int count);

  /// No description provided for @aboutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o SaldoCerto'**
  String get aboutTitle;

  /// No description provided for @aboutOpenLinkError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o link.'**
  String get aboutOpenLinkError;

  /// No description provided for @aboutVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDescription.
  ///
  /// In pt, this message translates to:
  /// **'Organize sua vida financeira com precisão a partir do seu salário: defina metas, registre transações mensais e acompanhe seu saldo disponível em tempo real.'**
  String get aboutDescription;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get aboutPrivacyPolicy;

  /// No description provided for @calendarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Calendário Financeiro'**
  String get calendarTitle;

  /// No description provided for @calendarCollapse.
  ///
  /// In pt, this message translates to:
  /// **'Recolher calendário'**
  String get calendarCollapse;

  /// No description provided for @calendarExpand.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar calendário'**
  String get calendarExpand;

  /// No description provided for @calendarWeekdaySun.
  ///
  /// In pt, this message translates to:
  /// **'Dom'**
  String get calendarWeekdaySun;

  /// No description provided for @calendarWeekdayMon.
  ///
  /// In pt, this message translates to:
  /// **'Seg'**
  String get calendarWeekdayMon;

  /// No description provided for @calendarWeekdayTue.
  ///
  /// In pt, this message translates to:
  /// **'Ter'**
  String get calendarWeekdayTue;

  /// No description provided for @calendarWeekdayWed.
  ///
  /// In pt, this message translates to:
  /// **'Qua'**
  String get calendarWeekdayWed;

  /// No description provided for @calendarWeekdayThu.
  ///
  /// In pt, this message translates to:
  /// **'Qui'**
  String get calendarWeekdayThu;

  /// No description provided for @calendarWeekdayFri.
  ///
  /// In pt, this message translates to:
  /// **'Sex'**
  String get calendarWeekdayFri;

  /// No description provided for @calendarWeekdaySat.
  ///
  /// In pt, this message translates to:
  /// **'Sáb'**
  String get calendarWeekdaySat;

  /// No description provided for @calendarDayHeader.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} de {month}'**
  String calendarDayHeader(int day, String month);

  /// No description provided for @calendarDaySummary.
  ///
  /// In pt, this message translates to:
  /// **'{txCount, plural, =1{1 lançamento} other{{txCount} lançamentos}} • {billCount, plural, =1{1 conta fixa} other{{billCount} contas fixas}}'**
  String calendarDaySummary(int txCount, int billCount);

  /// No description provided for @calendarNoActivity.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma movimentação neste dia.'**
  String get calendarNoActivity;

  /// No description provided for @calendarBillsDueSection.
  ///
  /// In pt, this message translates to:
  /// **'Contas Fixas com Vencimento'**
  String get calendarBillsDueSection;

  /// No description provided for @calendarLegendIncome.
  ///
  /// In pt, this message translates to:
  /// **'Receitas'**
  String get calendarLegendIncome;

  /// No description provided for @calendarLegendExpense.
  ///
  /// In pt, this message translates to:
  /// **'Despesas'**
  String get calendarLegendExpense;

  /// No description provided for @calendarLegendBills.
  ///
  /// In pt, this message translates to:
  /// **'Contas'**
  String get calendarLegendBills;

  /// No description provided for @calendarTransactionsSection.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos Realizados'**
  String get calendarTransactionsSection;

  /// No description provided for @calendarTransactionFallback.
  ///
  /// In pt, this message translates to:
  /// **'Lançamento'**
  String get calendarTransactionFallback;

  /// No description provided for @reportsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Análise & Relatórios'**
  String get reportsTitle;

  /// No description provided for @tagReportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gastos por etiqueta'**
  String get tagReportTitle;

  /// No description provided for @tagReportEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento com etiqueta neste mês.'**
  String get tagReportEmpty;

  /// No description provided for @categoryTrendTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tendência por categoria'**
  String get categoryTrendTitle;

  /// No description provided for @categoryTrendNoCategories.
  ///
  /// In pt, this message translates to:
  /// **'Crie categorias para acompanhar a tendência de gastos.'**
  String get categoryTrendNoCategories;

  /// No description provided for @categoryTrendPickHint.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get categoryTrendPickHint;

  /// No description provided for @categoryTrendLast6.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 6 meses'**
  String get categoryTrendLast6;

  /// No description provided for @categoryTrendEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem gastos nesta categoria nos últimos 6 meses.'**
  String get categoryTrendEmpty;

  /// No description provided for @categoryTrendMonthlyAverage.
  ///
  /// In pt, this message translates to:
  /// **'Média mensal'**
  String get categoryTrendMonthlyAverage;

  /// No description provided for @categoryTrendTotal6.
  ///
  /// In pt, this message translates to:
  /// **'Total (6 meses)'**
  String get categoryTrendTotal6;

  /// No description provided for @categoryTrendVsAverage.
  ///
  /// In pt, this message translates to:
  /// **'Tendência'**
  String get categoryTrendVsAverage;

  /// No description provided for @categoryTrendSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Tendência de gastos: {summary}'**
  String categoryTrendSemantics(String summary);

  /// No description provided for @infoCategoryTrendTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tendência por categoria'**
  String get infoCategoryTrendTitle;

  /// No description provided for @infoCategoryTrendBody.
  ///
  /// In pt, this message translates to:
  /// **'Mostra quanto você gastou nesta categoria em cada um dos últimos 6 meses, incluindo contas fixas ativas. Use para ver se um gasto está subindo ou caindo ao longo do tempo.'**
  String get infoCategoryTrendBody;

  /// No description provided for @annualRecapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu ano em números'**
  String get annualRecapTitle;

  /// No description provided for @annualRecapEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados neste ano.'**
  String get annualRecapEmpty;

  /// No description provided for @annualRecapSavingsRate.
  ///
  /// In pt, this message translates to:
  /// **'Taxa de poupança'**
  String get annualRecapSavingsRate;

  /// No description provided for @annualRecapMonthlySpend.
  ///
  /// In pt, this message translates to:
  /// **'Gasto por mês'**
  String get annualRecapMonthlySpend;

  /// No description provided for @annualRecapTopCategories.
  ///
  /// In pt, this message translates to:
  /// **'Maiores categorias'**
  String get annualRecapTopCategories;

  /// No description provided for @annualRecapTopTags.
  ///
  /// In pt, this message translates to:
  /// **'Maiores etiquetas'**
  String get annualRecapTopTags;

  /// No description provided for @reportsExportTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get reportsExportTooltip;

  /// No description provided for @reportsTrendSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Gráfico de gastos e receitas dos últimos 6 meses. {details}'**
  String reportsTrendSemantics(String details);

  /// No description provided for @reportsExportCsv.
  ///
  /// In pt, this message translates to:
  /// **'Exportar CSV'**
  String get reportsExportCsv;

  /// No description provided for @reportsExportPdf.
  ///
  /// In pt, this message translates to:
  /// **'Exportar PDF'**
  String get reportsExportPdf;

  /// No description provided for @reportsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum histórico disponível para gerar relatórios.'**
  String get reportsEmpty;

  /// No description provided for @reportsLast6Months.
  ///
  /// In pt, this message translates to:
  /// **'Gastos e receitas dos últimos 6 meses'**
  String get reportsLast6Months;

  /// No description provided for @reportsMonthlyHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico mensal detalhado'**
  String get reportsMonthlyHistory;

  /// No description provided for @reportsPeriodRange.
  ///
  /// In pt, this message translates to:
  /// **'Período: {start} a {end}'**
  String reportsPeriodRange(String start, String end);

  /// No description provided for @reportsReportOf.
  ///
  /// In pt, this message translates to:
  /// **'Relatório de {month}'**
  String reportsReportOf(String month);

  /// No description provided for @reportsNothingToExport.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento no período para exportar.'**
  String get reportsNothingToExport;

  /// No description provided for @reportsChooseCustomPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Escolher período personalizado'**
  String get reportsChooseCustomPeriod;

  /// No description provided for @reportsChange.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get reportsChange;

  /// No description provided for @reportsClearPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Limpar período'**
  String get reportsClearPeriod;

  /// No description provided for @reportsPeriodLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar o período.'**
  String get reportsPeriodLoadError;

  /// No description provided for @reportsIncome.
  ///
  /// In pt, this message translates to:
  /// **'Receitas'**
  String get reportsIncome;

  /// No description provided for @reportsExpenses.
  ///
  /// In pt, this message translates to:
  /// **'Despesas'**
  String get reportsExpenses;

  /// No description provided for @reportsBalance.
  ///
  /// In pt, this message translates to:
  /// **'Saldo'**
  String get reportsBalance;

  /// No description provided for @reportsEntries.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get reportsEntries;

  /// No description provided for @reportsExecutiveSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo Executivo do Período'**
  String get reportsExecutiveSummary;

  /// No description provided for @reportsMonthlyAverage.
  ///
  /// In pt, this message translates to:
  /// **'Média Mensal'**
  String get reportsMonthlyAverage;

  /// No description provided for @reportsHighestSpending.
  ///
  /// In pt, this message translates to:
  /// **'Maior Gasto ({month})'**
  String reportsHighestSpending(String month);

  /// No description provided for @reportsLowestSpending.
  ///
  /// In pt, this message translates to:
  /// **'Menor Gasto ({month})'**
  String reportsLowestSpending(String month);

  /// No description provided for @insightLimitExceededTitle.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento estourado em {category}'**
  String insightLimitExceededTitle(String category);

  /// No description provided for @insightLimitExceededDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você gastou {spent}, superando o limite planejado de {limit}.'**
  String insightLimitExceededDesc(String spent, String limit);

  /// No description provided for @insightLimitWarningTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atenção ao limite de {category}'**
  String insightLimitWarningTitle(String category);

  /// No description provided for @insightLimitWarningDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você já consumiu {percent}% ({spent}) do seu orçamento mensal para esta categoria.'**
  String insightLimitWarningDesc(int percent, String spent);

  /// No description provided for @insightUpcomingBillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 conta vencendo em breve} other{{count} contas vencendo em breve}}'**
  String insightUpcomingBillsTitle(int count);

  /// No description provided for @insightUpcomingBillsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você tem contas fixas somando {amount} para vencer nos próximos 5 dias.'**
  String insightUpcomingBillsDesc(String amount);

  /// No description provided for @insightExpenseOverIncomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gastos acima da receita'**
  String get insightExpenseOverIncomeTitle;

  /// No description provided for @insightExpenseOverIncomeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Suas despesas neste mês ({amount}) já superam sua renda cadastrada ({amount2}).'**
  String insightExpenseOverIncomeDesc(String amount, String amount2);

  /// No description provided for @insightHealthySavingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excelente saúde financeira'**
  String get insightHealthySavingsTitle;

  /// No description provided for @insightHealthySavingsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você comprometeu apenas {percent}% da sua renda até agora, mantendo margem segura para economias.'**
  String insightHealthySavingsDesc(int percent);

  /// No description provided for @insightDuplicateIncomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Renda parecida com o salário'**
  String get insightDuplicateIncomeTitle;

  /// No description provided for @insightDuplicateIncomeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você tem uma entrada recorrente de {amount} próxima do seu salário cadastrado. Confira se não está contando a mesma renda duas vezes.'**
  String insightDuplicateIncomeDesc(String amount);

  /// No description provided for @insightLowSavingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua poupança está baixa'**
  String get insightLowSavingsTitle;

  /// No description provided for @insightLowSavingsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você guardou só {percent}% da sua renda neste mês. Uma meta saudável é poupar cerca de 20%.'**
  String insightLowSavingsDesc(int percent);

  /// No description provided for @insightBucketOverTargetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Balde {bucket} acima da meta'**
  String insightBucketOverTargetTitle(String bucket);

  /// No description provided for @insightBucketOverTargetDesc.
  ///
  /// In pt, this message translates to:
  /// **'Você já comprometeu {percent}% da renda com {bucket} — a meta do método 50/30/20 é {target}%.'**
  String insightBucketOverTargetDesc(String bucket, int percent, int target);

  /// No description provided for @insightAtypicalExpenseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gasto fora do padrão em {category}'**
  String insightAtypicalExpenseTitle(String category);

  /// No description provided for @insightAtypicalExpenseDesc.
  ///
  /// In pt, this message translates to:
  /// **'{item} de {amount} foi cerca de {times}× a média de {average} desta categoria neste mês. Vale conferir se está tudo certo.'**
  String insightAtypicalExpenseDesc(String item, String amount, int times, String average);

  /// No description provided for @insightAllGoodTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo sob controle!'**
  String get insightAllGoodTitle;

  /// No description provided for @insightAllGoodDesc.
  ///
  /// In pt, this message translates to:
  /// **'Seu fluxo de caixa e orçamentos estão dentro do planejado para este mês. Continue assim!'**
  String get insightAllGoodDesc;

  /// No description provided for @errAuthGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Falha na autenticação.'**
  String get errAuthGeneric;

  /// No description provided for @errAuthGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Falha no login com Google.'**
  String get errAuthGoogle;

  /// No description provided for @errAuthGoogleToken.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível obter o token do Google.'**
  String get errAuthGoogleToken;

  /// No description provided for @errAuthInvalidLogin.
  ///
  /// In pt, this message translates to:
  /// **'E-mail ou senha inválidos.'**
  String get errAuthInvalidLogin;

  /// No description provided for @errAuthAlreadyRegistered.
  ///
  /// In pt, this message translates to:
  /// **'Este e-mail já está cadastrado.'**
  String get errAuthAlreadyRegistered;

  /// No description provided for @errAuthWeakPassword.
  ///
  /// In pt, this message translates to:
  /// **'A senha deve ter no mínimo 6 caracteres.'**
  String get errAuthWeakPassword;

  /// No description provided for @errAuthEmailNotConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Confirme seu e-mail antes de entrar.'**
  String get errAuthEmailNotConfirmed;

  /// No description provided for @errAuthSessionExpired.
  ///
  /// In pt, this message translates to:
  /// **'Sessão expirada. Entre novamente.'**
  String get errAuthSessionExpired;

  /// No description provided for @errNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Tente novamente.'**
  String get errNetwork;

  /// No description provided for @errDataGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro ao processar os dados. Tente novamente mais tarde.'**
  String get errDataGeneric;

  /// No description provided for @errDataDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Este registro já existe ou está em conflito.'**
  String get errDataDuplicate;

  /// No description provided for @errDataMissingField.
  ///
  /// In pt, this message translates to:
  /// **'Por favor, preencha todos os campos obrigatórios.'**
  String get errDataMissingField;

  /// No description provided for @errDataForeignKey.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir a operação devido a uma dependência de dados.'**
  String get errDataForeignKey;

  /// No description provided for @errDataPermission.
  ///
  /// In pt, this message translates to:
  /// **'Você não tem permissão para realizar esta operação.'**
  String get errDataPermission;

  /// No description provided for @errDataNotFound.
  ///
  /// In pt, this message translates to:
  /// **'O registro solicitado não foi encontrado.'**
  String get errDataNotFound;

  /// No description provided for @errDataSessionExpired.
  ///
  /// In pt, this message translates to:
  /// **'Sua sessão expirou. Por favor, faça login novamente.'**
  String get errDataSessionExpired;

  /// No description provided for @errUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente novamente.'**
  String get errUnknown;

  /// No description provided for @notifTestChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Testes e Alertas do Sistema'**
  String get notifTestChannelName;

  /// No description provided for @notifTestChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Canal para teste instantâneo de notificações'**
  String get notifTestChannelDesc;

  /// No description provided for @notifTestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Teste — SaldoCerto'**
  String get notifTestTitle;

  /// No description provided for @notifTestBody.
  ///
  /// In pt, this message translates to:
  /// **'Suas notificações estão ativas e funcionando perfeitamente!'**
  String get notifTestBody;

  /// No description provided for @notifBudgetChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Alertas de Orçamento'**
  String get notifBudgetChannelName;

  /// No description provided for @notifBudgetChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Avisa quando uma categoria ultrapassa o limite do mês'**
  String get notifBudgetChannelDesc;

  /// No description provided for @notifBudgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento estourado: {category}'**
  String notifBudgetTitle(String category);

  /// No description provided for @notifBudgetBody.
  ///
  /// In pt, this message translates to:
  /// **'Você gastou {spent} de {limit} em {category} neste mês.'**
  String notifBudgetBody(String spent, String limit, String category);

  /// No description provided for @notifBillsChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Contas fixas'**
  String get notifBillsChannelName;

  /// No description provided for @notifBillsChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de vencimento das contas fixas'**
  String get notifBillsChannelDesc;

  /// No description provided for @notifBillReminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete: {name}'**
  String notifBillReminderTitle(String name);

  /// No description provided for @notifBillDueToday.
  ///
  /// In pt, this message translates to:
  /// **'vence hoje (dia {day})'**
  String notifBillDueToday(int day);

  /// No description provided for @notifBillDueInDays.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, one{vence em {days} dia (dia {day})} other{vence em {days} dias (dia {day})}}'**
  String notifBillDueInDays(int days, int day);

  /// No description provided for @notifBillBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} {advance} — {amount}'**
  String notifBillBody(String name, String advance, String amount);

  /// No description provided for @notifDailyChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete Diário'**
  String get notifDailyChannelName;

  /// No description provided for @notifDailyChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário para registro de gastos'**
  String get notifDailyChannelDesc;

  /// No description provided for @notifDailyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resumo — SaldoCerto'**
  String get notifDailyTitle;

  /// No description provided for @notifDailyBody.
  ///
  /// In pt, this message translates to:
  /// **'Que tal separar 1 minuto para registrar seus gastos de hoje?'**
  String get notifDailyBody;

  /// No description provided for @notifCardChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Faturas de cartão'**
  String get notifCardChannelName;

  /// No description provided for @notifCardChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de fechamento e vencimento das faturas'**
  String get notifCardChannelDesc;

  /// No description provided for @notifCardClosingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fatura fechando: {name}'**
  String notifCardClosingTitle(String name);

  /// No description provided for @notifCardDueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fatura vencendo: {name}'**
  String notifCardDueTitle(String name);

  /// No description provided for @notifCardClosesToday.
  ///
  /// In pt, this message translates to:
  /// **'Fecha hoje (dia {day})'**
  String notifCardClosesToday(int day);

  /// No description provided for @notifCardClosesInDays.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Fecha em 1 dia (dia {day})} other{Fecha em {days} dias (dia {day})}}'**
  String notifCardClosesInDays(int days, int day);

  /// No description provided for @notifCardDueToday.
  ///
  /// In pt, this message translates to:
  /// **'Vence hoje (dia {day})'**
  String notifCardDueToday(int day);

  /// No description provided for @notifCardDueInDays.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Vence em 1 dia (dia {day})} other{Vence em {days} dias (dia {day})}}'**
  String notifCardDueInDays(int days, int day);

  /// No description provided for @settingsCardReminder.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete de fatura do cartão'**
  String get settingsCardReminder;

  /// No description provided for @settingsCardReminderDesc.
  ///
  /// In pt, this message translates to:
  /// **'Avisa antes da fatura fechar e vencer (usa o horário dos lembretes)'**
  String get settingsCardReminderDesc;

  /// No description provided for @exportColDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get exportColDate;

  /// No description provided for @exportColDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get exportColDescription;

  /// No description provided for @exportColCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get exportColCategory;

  /// No description provided for @exportColType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get exportColType;

  /// No description provided for @exportColAmount.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get exportColAmount;

  /// No description provided for @exportStatCount.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get exportStatCount;

  /// No description provided for @exportCsvShareText.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos — SaldoCerto'**
  String get exportCsvShareText;

  /// No description provided for @exportPdfShareText.
  ///
  /// In pt, this message translates to:
  /// **'Relatório — SaldoCerto'**
  String get exportPdfShareText;

  /// No description provided for @onboardingCategoryHousing.
  ///
  /// In pt, this message translates to:
  /// **'Moradia'**
  String get onboardingCategoryHousing;

  /// No description provided for @onboardingCategoryFood.
  ///
  /// In pt, this message translates to:
  /// **'Alimentação'**
  String get onboardingCategoryFood;

  /// No description provided for @onboardingCategoryTransport.
  ///
  /// In pt, this message translates to:
  /// **'Transporte'**
  String get onboardingCategoryTransport;

  /// No description provided for @onboardingCategoryHealth.
  ///
  /// In pt, this message translates to:
  /// **'Saúde'**
  String get onboardingCategoryHealth;

  /// No description provided for @onboardingCategoryLeisure.
  ///
  /// In pt, this message translates to:
  /// **'Lazer'**
  String get onboardingCategoryLeisure;

  /// No description provided for @onboardingCategoryBills.
  ///
  /// In pt, this message translates to:
  /// **'Contas'**
  String get onboardingCategoryBills;

  /// No description provided for @onboardingCategorySavings.
  ///
  /// In pt, this message translates to:
  /// **'Poupança'**
  String get onboardingCategorySavings;

  /// No description provided for @onboarding503020Toggle.
  ///
  /// In pt, this message translates to:
  /// **'Usar o método 50/30/20'**
  String get onboarding503020Toggle;

  /// No description provided for @onboarding503020Desc.
  ///
  /// In pt, this message translates to:
  /// **'Divide sua renda em 50% necessidades, 30% desejos e 20% poupança. Dá pra ligar/desligar depois.'**
  String get onboarding503020Desc;

  /// No description provided for @configMissingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configuração ausente.'**
  String get configMissingTitle;

  /// No description provided for @configMissingBody.
  ///
  /// In pt, this message translates to:
  /// **'Verifique se o arquivo .env existe na raiz do projeto contendo as variáveis SUPABASE_URL e SUPABASE_ANON_KEY.'**
  String get configMissingBody;

  /// No description provided for @commonRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get commonRetry;

  /// No description provided for @currencyRealName.
  ///
  /// In pt, this message translates to:
  /// **'Real'**
  String get currencyRealName;

  /// No description provided for @currencyDollarName.
  ///
  /// In pt, this message translates to:
  /// **'Dólar'**
  String get currencyDollarName;

  /// No description provided for @currencyEuroName.
  ///
  /// In pt, this message translates to:
  /// **'Euro'**
  String get currencyEuroName;

  /// No description provided for @currencyPoundName.
  ///
  /// In pt, this message translates to:
  /// **'Libra'**
  String get currencyPoundName;

  /// No description provided for @offlineBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão — mostrando dados salvos'**
  String get offlineBannerTitle;

  /// No description provided for @offlineBannerPending.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 alteração pendente} other{{count} alterações pendentes}}'**
  String offlineBannerPending(int count);

  /// No description provided for @offlineBannerSyncing.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizando…'**
  String get offlineBannerSyncing;

  /// No description provided for @helpReplayOne.
  ///
  /// In pt, this message translates to:
  /// **'Assistir de novo'**
  String get helpReplayOne;

  /// No description provided for @helpReplayOneScheduled.
  ///
  /// In pt, this message translates to:
  /// **'Tutorial reativado — ele aparecerá na próxima vez que você abrir a tela.'**
  String get helpReplayOneScheduled;

  /// No description provided for @tutorialPageCalendarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Calendário financeiro'**
  String get tutorialPageCalendarTitle;

  /// No description provided for @tutorialCalendarMonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Navegue pelos meses'**
  String get tutorialCalendarMonthTitle;

  /// No description provided for @tutorialCalendarMonthDesc.
  ///
  /// In pt, this message translates to:
  /// **'Use as setas para trocar de mês. Todo o calendário — os pontos nos dias e o resumo abaixo — se ajusta ao mês selecionado, então você pode revisar o passado ou planejar o próximo mês.'**
  String get tutorialCalendarMonthDesc;

  /// No description provided for @tutorialCalendarLegendTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entenda os pontinhos'**
  String get tutorialCalendarLegendTitle;

  /// No description provided for @tutorialCalendarLegendDesc.
  ///
  /// In pt, this message translates to:
  /// **'Cada dia mostra até três marcadores: verde para receitas, vermelho para despesas e laranja para contas fixas a vencer. Assim você identifica de relance os dias com movimento ou com pagamentos programados.'**
  String get tutorialCalendarLegendDesc;

  /// No description provided for @tutorialCalendarDayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhe do dia'**
  String get tutorialCalendarDayTitle;

  /// No description provided for @tutorialCalendarDayDesc.
  ///
  /// In pt, this message translates to:
  /// **'Toque em qualquer dia para ver, aqui embaixo, as contas que vencem e as transações lançadas naquela data. Toque em um item para editá-lo na hora.'**
  String get tutorialCalendarDayDesc;

  /// No description provided for @tutorialPageInsightsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Assistente & Insights'**
  String get tutorialPageInsightsTitle;

  /// No description provided for @tutorialInsightsBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu assistente financeiro'**
  String get tutorialInsightsBannerTitle;

  /// No description provided for @tutorialInsightsBannerDesc.
  ///
  /// In pt, this message translates to:
  /// **'Este painel analisa seus lançamentos do mês e gera dicas automáticas — sem você precisar configurar nada. Quanto mais você registra, mais úteis ficam as recomendações.'**
  String get tutorialInsightsBannerDesc;

  /// No description provided for @tutorialInsightsCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Análises e alertas'**
  String get tutorialInsightsCardTitle;

  /// No description provided for @tutorialInsightsCardDesc.
  ///
  /// In pt, this message translates to:
  /// **'Cada cartão é um insight. A cor indica o tom: laranja é um alerta que pede atenção, verde é algo positivo e azul é uma informação neutra. Use-os para ajustar seus gastos antes de o mês fechar.'**
  String get tutorialInsightsCardDesc;

  /// No description provided for @tutorialInsightsMonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Analise outro mês'**
  String get tutorialInsightsMonthTitle;

  /// No description provided for @tutorialInsightsMonthDesc.
  ///
  /// In pt, this message translates to:
  /// **'Troque o mês no topo para recalcular todos os insights sobre aquele período. Ótimo para comparar sua evolução ao longo do tempo.'**
  String get tutorialInsightsMonthDesc;

  /// No description provided for @tutorialPageSearchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Busca avançada'**
  String get tutorialPageSearchTitle;

  /// No description provided for @tutorialSearchFieldTitle.
  ///
  /// In pt, this message translates to:
  /// **'Busque por texto ou valor'**
  String get tutorialSearchFieldTitle;

  /// No description provided for @tutorialSearchFieldDesc.
  ///
  /// In pt, this message translates to:
  /// **'Digite parte da descrição ou um valor para encontrar qualquer transação, de qualquer mês. A busca ignora acentos e maiúsculas, então \'mercado\' encontra \'Mercado\'.'**
  String get tutorialSearchFieldDesc;

  /// No description provided for @tutorialSearchTypeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Filtre por tipo'**
  String get tutorialSearchTypeTitle;

  /// No description provided for @tutorialSearchTypeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Receitas ou Despesas para restringir os resultados a apenas um tipo. Toque de novo para remover o filtro.'**
  String get tutorialSearchTypeDesc;

  /// No description provided for @tutorialSearchFiltersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Combine filtros e edite'**
  String get tutorialSearchFiltersTitle;

  /// No description provided for @tutorialSearchFiltersDesc.
  ///
  /// In pt, this message translates to:
  /// **'Refine ainda mais por carteira e categoria — todos os filtros funcionam juntos (E). Os resultados aparecem nesta lista; toque em qualquer um para abrir e editar a transação.'**
  String get tutorialSearchFiltersDesc;

  /// No description provided for @tutorialPageProfileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu perfil'**
  String get tutorialPageProfileTitle;

  /// No description provided for @tutorialPageProfileP1.
  ///
  /// In pt, this message translates to:
  /// **'Personalize seu nome e avatar — eles aparecem na saudação da tela inicial.'**
  String get tutorialPageProfileP1;

  /// No description provided for @tutorialPageProfileP2.
  ///
  /// In pt, this message translates to:
  /// **'A renda mensal é a base de todo o app: define seu saldo disponível e o total que você pode distribuir entre os orçamentos.'**
  String get tutorialPageProfileP2;

  /// No description provided for @tutorialPageProfileP3.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Salvar alterações para aplicar. Você pode ajustar sua renda sempre que ela mudar.'**
  String get tutorialPageProfileP3;

  /// No description provided for @settingsRemoveAds.
  ///
  /// In pt, this message translates to:
  /// **'Remover anúncios'**
  String get settingsRemoveAds;

  /// No description provided for @settingsRemoveAdsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Compra única para tirar os anúncios'**
  String get settingsRemoveAdsDesc;

  /// No description provided for @settingsRemoveAdsOwnedDesc.
  ///
  /// In pt, this message translates to:
  /// **'Ativo — obrigado pelo apoio!'**
  String get settingsRemoveAdsOwnedDesc;

  /// No description provided for @removeAdsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover anúncios'**
  String get removeAdsTitle;

  /// No description provided for @removeAdsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Apoie o app e use tudo sem anúncios.'**
  String get removeAdsSubtitle;

  /// No description provided for @removeAdsBenefit1.
  ///
  /// In pt, this message translates to:
  /// **'Sem banners de anúncio no app'**
  String get removeAdsBenefit1;

  /// No description provided for @removeAdsBenefit2.
  ///
  /// In pt, this message translates to:
  /// **'Compra única — sem assinatura'**
  String get removeAdsBenefit2;

  /// No description provided for @removeAdsBenefit3.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda a manter o app funcionando'**
  String get removeAdsBenefit3;

  /// No description provided for @removeAdsBuy.
  ///
  /// In pt, this message translates to:
  /// **'Remover por {price}'**
  String removeAdsBuy(String price);

  /// No description provided for @removeAdsBuyGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Remover anúncios'**
  String get removeAdsBuyGeneric;

  /// No description provided for @removeAdsAlreadyOwned.
  ///
  /// In pt, this message translates to:
  /// **'Você já removeu os anúncios. Obrigado! 💚'**
  String get removeAdsAlreadyOwned;

  /// No description provided for @removeAdsUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Loja indisponível no momento. Tente novamente mais tarde.'**
  String get removeAdsUnavailable;

  /// No description provided for @removeAdsSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Anúncios removidos. Obrigado pelo apoio!'**
  String get removeAdsSuccess;

  /// No description provided for @proSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao Pro! Sem anúncios e com as novidades. 💛'**
  String get proSuccess;

  /// No description provided for @removeAdsError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir a compra.'**
  String get removeAdsError;

  /// No description provided for @proBuy.
  ///
  /// In pt, this message translates to:
  /// **'Pro por {price}'**
  String proBuy(String price);

  /// No description provided for @proSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem anúncios + novos recursos no futuro'**
  String get proSubtitle;

  /// No description provided for @proOwned.
  ///
  /// In pt, this message translates to:
  /// **'Você tem o Pro. Obrigado! 💚'**
  String get proOwned;

  /// No description provided for @settingsPlans.
  ///
  /// In pt, this message translates to:
  /// **'Versões do app'**
  String get settingsPlans;

  /// No description provided for @settingsPlansDesc.
  ///
  /// In pt, this message translates to:
  /// **'Grátis, Sem anúncios ou Pro'**
  String get settingsPlansDesc;

  /// No description provided for @plansTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seu plano'**
  String get plansTitle;

  /// No description provided for @plansSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Compra única — sem assinatura. Restaure a qualquer momento.'**
  String get plansSubtitle;

  /// No description provided for @planFreeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grátis'**
  String get planFreeTitle;

  /// No description provided for @planFreePrice.
  ///
  /// In pt, this message translates to:
  /// **'R\$ 0'**
  String get planFreePrice;

  /// No description provided for @planFreeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Todos os recursos essenciais, com anúncios.'**
  String get planFreeDesc;

  /// No description provided for @planNoAdsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem anúncios'**
  String get planNoAdsTitle;

  /// No description provided for @planNoAdsDesc.
  ///
  /// In pt, this message translates to:
  /// **'Tudo do Grátis, sem os anúncios.'**
  String get planNoAdsDesc;

  /// No description provided for @planProTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pro'**
  String get planProTitle;

  /// No description provided for @planProDesc.
  ///
  /// In pt, this message translates to:
  /// **'Sem anúncios e novos recursos no futuro.'**
  String get planProDesc;

  /// No description provided for @planCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano atual'**
  String get planCurrent;

  /// No description provided for @planChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher'**
  String get planChoose;

  /// No description provided for @plansRecommended.
  ///
  /// In pt, this message translates to:
  /// **'Recomendado'**
  String get plansRecommended;

  /// No description provided for @plansReassurance.
  ///
  /// In pt, this message translates to:
  /// **'Compra única · Sem assinatura · Restaure quando quiser'**
  String get plansReassurance;

  /// No description provided for @premiumTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seja Premium'**
  String get premiumTitle;

  /// No description provided for @premiumSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueie tudo que compõe ao longo do tempo — sem anúncios, sem pedir seu banco.'**
  String get premiumSubtitle;

  /// No description provided for @premiumAlready.
  ///
  /// In pt, this message translates to:
  /// **'Você já é Premium. Obrigado! 💚'**
  String get premiumAlready;

  /// No description provided for @premiumPriceLabel.
  ///
  /// In pt, this message translates to:
  /// **'pagamento único'**
  String get premiumPriceLabel;

  /// No description provided for @premiumPixTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pagar com Pix'**
  String get premiumPixTitle;

  /// No description provided for @premiumPixHint.
  ///
  /// In pt, this message translates to:
  /// **'Copie o código e cole no seu app do banco (Pix Copia e Cola).'**
  String get premiumPixHint;

  /// No description provided for @premiumCopyCode.
  ///
  /// In pt, this message translates to:
  /// **'Copiar código Pix'**
  String get premiumCopyCode;

  /// No description provided for @premiumCopied.
  ///
  /// In pt, this message translates to:
  /// **'Código Pix copiado!'**
  String get premiumCopied;

  /// No description provided for @premiumStripeButton.
  ///
  /// In pt, this message translates to:
  /// **'Pagar com cartão (Stripe)'**
  String get premiumStripeButton;

  /// No description provided for @premiumManualNote.
  ///
  /// In pt, this message translates to:
  /// **'Após o pagamento, seu acesso Premium é liberado em até 24h.'**
  String get premiumManualNote;

  /// No description provided for @premiumFeatureReports.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios anuais e histórico completo'**
  String get premiumFeatureReports;

  /// No description provided for @premiumFeatureGoals.
  ///
  /// In pt, this message translates to:
  /// **'Metas e reservas ilimitadas'**
  String get premiumFeatureGoals;

  /// No description provided for @premiumFeatureCategories.
  ///
  /// In pt, this message translates to:
  /// **'Categorias ilimitadas'**
  String get premiumFeatureCategories;

  /// No description provided for @premiumFeatureExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar seus dados (CSV/PDF)'**
  String get premiumFeatureExport;

  /// No description provided for @planFreeFeature1.
  ///
  /// In pt, this message translates to:
  /// **'Todos os recursos essenciais'**
  String get planFreeFeature1;

  /// No description provided for @planFreeFeature2.
  ///
  /// In pt, this message translates to:
  /// **'Exibe anúncios'**
  String get planFreeFeature2;

  /// No description provided for @planNoAdsFeature1.
  ///
  /// In pt, this message translates to:
  /// **'Tudo do plano Grátis'**
  String get planNoAdsFeature1;

  /// No description provided for @planNoAdsFeature2.
  ///
  /// In pt, this message translates to:
  /// **'Navegue sem nenhum anúncio'**
  String get planNoAdsFeature2;

  /// No description provided for @planProFeature1.
  ///
  /// In pt, this message translates to:
  /// **'Tudo, sem anúncios'**
  String get planProFeature1;

  /// No description provided for @planProFeature2.
  ///
  /// In pt, this message translates to:
  /// **'Novos recursos Pro no futuro — sem pagar de novo'**
  String get planProFeature2;

  /// No description provided for @planProFeature3.
  ///
  /// In pt, this message translates to:
  /// **'Apoie o desenvolvimento do app 💚'**
  String get planProFeature3;

  /// No description provided for @planProFeatureColor.
  ///
  /// In pt, this message translates to:
  /// **'🎨 Cor do app personalizada'**
  String get planProFeatureColor;

  /// No description provided for @plansComingSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Em breve no Pro 🚀'**
  String get plansComingSoonTitle;

  /// No description provided for @plansComingSoon1.
  ///
  /// In pt, this message translates to:
  /// **'📊 Relatórios avançados'**
  String get plansComingSoon1;

  /// No description provided for @plansComingSoon2.
  ///
  /// In pt, this message translates to:
  /// **'📄 Exportação avançada (PDF/Excel)'**
  String get plansComingSoon2;

  /// No description provided for @plansComingSoon3.
  ///
  /// In pt, this message translates to:
  /// **'📥 Importar extrato (CSV/OFX)'**
  String get plansComingSoon3;

  /// No description provided for @plansFaqTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perguntas frequentes'**
  String get plansFaqTitle;

  /// No description provided for @plansFaqQ1.
  ///
  /// In pt, this message translates to:
  /// **'É pagamento único?'**
  String get plansFaqQ1;

  /// No description provided for @plansFaqA1.
  ///
  /// In pt, this message translates to:
  /// **'Sim. Você paga uma vez e é seu para sempre — sem assinatura.'**
  String get plansFaqA1;

  /// No description provided for @plansFaqQ2.
  ///
  /// In pt, this message translates to:
  /// **'Perco se trocar de celular?'**
  String get plansFaqQ2;

  /// No description provided for @plansFaqA2.
  ///
  /// In pt, this message translates to:
  /// **'Não. Basta entrar com a mesma conta Google e o plano volta.'**
  String get plansFaqA2;

  /// No description provided for @plansFaqQ3.
  ///
  /// In pt, this message translates to:
  /// **'Posso testar antes?'**
  String get plansFaqQ3;

  /// No description provided for @plansFaqA3.
  ///
  /// In pt, this message translates to:
  /// **'O app é grátis. O plano só remove anúncios e libera os recursos extras.'**
  String get plansFaqA3;

  /// No description provided for @plansLaunchOffer.
  ///
  /// In pt, this message translates to:
  /// **'🔥 Oferta de lançamento'**
  String get plansLaunchOffer;

  /// No description provided for @dashboardRemoveAdsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cansado dos anúncios?'**
  String get dashboardRemoveAdsTitle;

  /// No description provided for @dashboardRemoveAdsCta.
  ///
  /// In pt, this message translates to:
  /// **'Ver planos'**
  String get dashboardRemoveAdsCta;

  /// No description provided for @settingsAccentColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor de destaque'**
  String get settingsAccentColor;

  /// No description provided for @settingsAccentColorDesc.
  ///
  /// In pt, this message translates to:
  /// **'Personalize a cor do app'**
  String get settingsAccentColorDesc;

  /// No description provided for @settingsProBadge.
  ///
  /// In pt, this message translates to:
  /// **'Pro'**
  String get settingsProBadge;

  /// No description provided for @gettingStartedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Primeiros passos'**
  String get gettingStartedTitle;

  /// No description provided for @gettingStartedProgress.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total}'**
  String gettingStartedProgress(int done, int total);

  /// No description provided for @gettingStartedDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Dispensar'**
  String get gettingStartedDismiss;

  /// No description provided for @gettingStartedTxTitle.
  ///
  /// In pt, this message translates to:
  /// **'Registrar 1ª transação'**
  String get gettingStartedTxTitle;

  /// No description provided for @gettingStartedBudgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar um orçamento'**
  String get gettingStartedBudgetTitle;

  /// No description provided for @gettingStartedRecurringTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar conta a pagar'**
  String get gettingStartedRecurringTitle;

  /// No description provided for @gettingStartedGoalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar uma meta'**
  String get gettingStartedGoalTitle;

  /// No description provided for @drawerAssistant.
  ///
  /// In pt, this message translates to:
  /// **'Assistente'**
  String get drawerAssistant;

  /// No description provided for @assistantTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte ao SaldoCerto'**
  String get assistantTitle;

  /// No description provided for @assistantInputHint.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte sobre suas finanças…'**
  String get assistantInputHint;

  /// No description provided for @assistantSendTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get assistantSendTooltip;

  /// No description provided for @assistantDraftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo lançamento'**
  String get assistantDraftTitle;

  /// No description provided for @assistantDraftDone.
  ///
  /// In pt, this message translates to:
  /// **'Lançado!'**
  String get assistantDraftDone;

  /// No description provided for @assistantDraftCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado'**
  String get assistantDraftCancelled;

  /// No description provided for @assistantDraftDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get assistantDraftDescription;

  /// No description provided for @assistantDraftCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get assistantDraftCategory;

  /// No description provided for @assistantDraftAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get assistantDraftAccount;

  /// No description provided for @assistantDraftDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get assistantDraftDate;

  /// No description provided for @assistantDraftNoCategory.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get assistantDraftNoCategory;

  /// No description provided for @assistantDraftExpense.
  ///
  /// In pt, this message translates to:
  /// **'Despesa'**
  String get assistantDraftExpense;

  /// No description provided for @assistantDraftIncome.
  ///
  /// In pt, this message translates to:
  /// **'Receita'**
  String get assistantDraftIncome;

  /// No description provided for @assistantDraftConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get assistantDraftConfirm;

  /// No description provided for @assistantDraftEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get assistantDraftEdit;

  /// No description provided for @assistantDraftCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get assistantDraftCancel;

  /// No description provided for @assistantDraftError.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui lançar agora. Tente de novo.'**
  String get assistantDraftError;

  /// No description provided for @assistantThinking.
  ///
  /// In pt, this message translates to:
  /// **'Pensando…'**
  String get assistantThinking;

  /// No description provided for @assistantError.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui responder agora. Tente novamente.'**
  String get assistantError;

  /// No description provided for @assistantEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte ao SaldoCerto'**
  String get assistantEmptyTitle;

  /// No description provided for @assistantEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Tire dúvidas sobre seus gastos e saldo. Por exemplo:'**
  String get assistantEmptyBody;

  /// No description provided for @assistantExample1.
  ///
  /// In pt, this message translates to:
  /// **'Quanto gastei com mercado esse mês?'**
  String get assistantExample1;

  /// No description provided for @assistantExample2.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o meu saldo?'**
  String get assistantExample2;

  /// No description provided for @assistantExample3.
  ///
  /// In pt, this message translates to:
  /// **'Neste ritmo, fecho o mês no vermelho?'**
  String get assistantExample3;

  /// No description provided for @assistantHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get assistantHistory;

  /// No description provided for @assistantNewChat.
  ///
  /// In pt, this message translates to:
  /// **'Nova conversa'**
  String get assistantNewChat;

  /// No description provided for @assistantHistoryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conversa salva ainda.'**
  String get assistantHistoryEmpty;

  /// No description provided for @assistantDeleteChat.
  ///
  /// In pt, this message translates to:
  /// **'Apagar conversa'**
  String get assistantDeleteChat;

  /// No description provided for @assistantDeleteChatConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Apagar esta conversa? Esta ação não pode ser desfeita.'**
  String get assistantDeleteChatConfirm;

  /// No description provided for @assistantSuggestions.
  ///
  /// In pt, this message translates to:
  /// **'Recomendações'**
  String get assistantSuggestions;

  /// No description provided for @assistantSuggestBalance.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o meu saldo este mês?'**
  String get assistantSuggestBalance;

  /// No description provided for @assistantSuggestTop.
  ///
  /// In pt, this message translates to:
  /// **'Quais foram meus maiores gastos?'**
  String get assistantSuggestTop;

  /// No description provided for @assistantSuggestForecast.
  ///
  /// In pt, this message translates to:
  /// **'Neste ritmo, fecho o mês no vermelho?'**
  String get assistantSuggestForecast;

  /// No description provided for @assistantSuggestCategory.
  ///
  /// In pt, this message translates to:
  /// **'Quanto gastei com {category} este mês?'**
  String assistantSuggestCategory(String category);

  /// No description provided for @assistantCopy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar resposta'**
  String get assistantCopy;

  /// No description provided for @assistantCopied.
  ///
  /// In pt, this message translates to:
  /// **'Copiado'**
  String get assistantCopied;

  /// No description provided for @assistantRegenerate.
  ///
  /// In pt, this message translates to:
  /// **'Refazer'**
  String get assistantRegenerate;

  /// No description provided for @assistantSearch.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar conversas'**
  String get assistantSearch;

  /// No description provided for @assistantLike.
  ///
  /// In pt, this message translates to:
  /// **'Útil'**
  String get assistantLike;

  /// No description provided for @assistantDislike.
  ///
  /// In pt, this message translates to:
  /// **'Não útil'**
  String get assistantDislike;

  /// No description provided for @assistantRename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get assistantRename;

  /// No description provided for @assistantRenameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome da conversa'**
  String get assistantRenameHint;

  /// No description provided for @assistantSuggestCompare.
  ///
  /// In pt, this message translates to:
  /// **'Como este mês se compara ao anterior?'**
  String get assistantSuggestCompare;

  /// No description provided for @assistantSuggestListCategory.
  ///
  /// In pt, this message translates to:
  /// **'Liste minhas compras de {category}'**
  String assistantSuggestListCategory(String category);

  /// No description provided for @assistantSuggestLeftover.
  ///
  /// In pt, this message translates to:
  /// **'Quanto sobrou para o resto do mês?'**
  String get assistantSuggestLeftover;

  /// No description provided for @assistantSuggestBiggest.
  ///
  /// In pt, this message translates to:
  /// **'Qual foi minha maior despesa este mês?'**
  String get assistantSuggestBiggest;

  /// No description provided for @assistantSuggestForecastMonth.
  ///
  /// In pt, this message translates to:
  /// **'Qual a previsão para o fim do mês?'**
  String get assistantSuggestForecastMonth;

  /// No description provided for @assistantSuggestDiff.
  ///
  /// In pt, this message translates to:
  /// **'Qual a diferença entre este mês e o passado?'**
  String get assistantSuggestDiff;

  /// No description provided for @assistantSuggestRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Quanto ainda me resta para gastar?'**
  String get assistantSuggestRemaining;

  /// No description provided for @assistantSuggestTop5.
  ///
  /// In pt, this message translates to:
  /// **'Mostre meus 5 maiores gastos'**
  String get assistantSuggestTop5;

  /// No description provided for @assistantSuggestPace.
  ///
  /// In pt, this message translates to:
  /// **'Como fecho o mês se continuar neste ritmo?'**
  String get assistantSuggestPace;

  /// No description provided for @assistantSuggestCompareSpend.
  ///
  /// In pt, this message translates to:
  /// **'Compare meus gastos com os do mês passado'**
  String get assistantSuggestCompareSpend;

  /// No description provided for @assistantSuggestBalanceLeft.
  ///
  /// In pt, this message translates to:
  /// **'Quanto me sobra este mês?'**
  String get assistantSuggestBalanceLeft;

  /// No description provided for @assistantSuggestTopCategories.
  ///
  /// In pt, this message translates to:
  /// **'Quais categorias tiveram os maiores gastos?'**
  String get assistantSuggestTopCategories;

  /// No description provided for @assistantSuggestNegative.
  ///
  /// In pt, this message translates to:
  /// **'Vou terminar o mês no vermelho?'**
  String get assistantSuggestNegative;

  /// No description provided for @reportProblem.
  ///
  /// In pt, this message translates to:
  /// **'Reportar um problema'**
  String get reportProblem;

  /// No description provided for @reportSend.
  ///
  /// In pt, this message translates to:
  /// **'Reportar'**
  String get reportSend;

  /// No description provided for @reportCrashPrompt.
  ///
  /// In pt, this message translates to:
  /// **'O app fechou inesperadamente na última vez.'**
  String get reportCrashPrompt;

  /// No description provided for @reportThanks.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o e-mail para o report…'**
  String get reportThanks;

  /// No description provided for @companySwitchTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Alternar Pessoal / Empresa'**
  String get companySwitchTooltip;

  /// No description provided for @companyPersonal.
  ///
  /// In pt, this message translates to:
  /// **'Pessoal'**
  String get companyPersonal;

  /// No description provided for @companyNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova empresa'**
  String get companyNew;

  /// No description provided for @companyNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da empresa'**
  String get companyNameLabel;

  /// No description provided for @companyCnpjLabel.
  ///
  /// In pt, this message translates to:
  /// **'CNPJ (opcional)'**
  String get companyCnpjLabel;

  /// No description provided for @companyTaxRegimeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Regime tributário'**
  String get companyTaxRegimeLabel;

  /// No description provided for @companyRegimeNone.
  ///
  /// In pt, this message translates to:
  /// **'Não informar'**
  String get companyRegimeNone;

  /// No description provided for @companyRegimeMei.
  ///
  /// In pt, this message translates to:
  /// **'MEI'**
  String get companyRegimeMei;

  /// No description provided for @companyRegimeSimples.
  ///
  /// In pt, this message translates to:
  /// **'Simples Nacional'**
  String get companyRegimeSimples;

  /// No description provided for @companyCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar empresa'**
  String get companyCreate;

  /// No description provided for @companyFallbackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Empresa'**
  String get companyFallbackTitle;

  /// No description provided for @companyTabHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get companyTabHome;

  /// No description provided for @companyTabEntries.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos'**
  String get companyTabEntries;

  /// No description provided for @companyTabPayablesFull.
  ///
  /// In pt, this message translates to:
  /// **'A pagar/receber'**
  String get companyTabPayablesFull;

  /// No description provided for @companyTabPayables.
  ///
  /// In pt, this message translates to:
  /// **'A pagar'**
  String get companyTabPayables;

  /// No description provided for @companyTabManage.
  ///
  /// In pt, this message translates to:
  /// **'Gestão'**
  String get companyTabManage;

  /// No description provided for @companyTabCalendar.
  ///
  /// In pt, this message translates to:
  /// **'Calendário'**
  String get companyTabCalendar;

  /// No description provided for @companyAssistant.
  ///
  /// In pt, this message translates to:
  /// **'Assistente'**
  String get companyAssistant;

  /// No description provided for @companyNoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma empresa ainda'**
  String get companyNoneTitle;

  /// No description provided for @companyNoneBody.
  ///
  /// In pt, this message translates to:
  /// **'Crie a primeira empresa para começar a controlar o caixa.'**
  String get companyNoneBody;

  /// No description provided for @companyNoEntries.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento neste mês.'**
  String get companyNoEntries;

  /// No description provided for @companyNothingPending.
  ///
  /// In pt, this message translates to:
  /// **'Nada pendente. 🎉'**
  String get companyNothingPending;

  /// No description provided for @companyDueOn.
  ///
  /// In pt, this message translates to:
  /// **'Vence em {date}'**
  String companyDueOn(String date);

  /// No description provided for @companyNoDueDate.
  ///
  /// In pt, this message translates to:
  /// **'Sem vencimento'**
  String get companyNoDueDate;

  /// No description provided for @companyMarkReceived.
  ///
  /// In pt, this message translates to:
  /// **'Recebido'**
  String get companyMarkReceived;

  /// No description provided for @companyMarkPaid.
  ///
  /// In pt, this message translates to:
  /// **'Pago'**
  String get companyMarkPaid;

  /// No description provided for @companyEntryNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo lançamento'**
  String get companyEntryNew;

  /// No description provided for @companyOut.
  ///
  /// In pt, this message translates to:
  /// **'Saída'**
  String get companyOut;

  /// No description provided for @companyIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrada'**
  String get companyIn;

  /// No description provided for @companyAmount.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get companyAmount;

  /// No description provided for @companyDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get companyDescription;

  /// No description provided for @companyIsPayable.
  ///
  /// In pt, this message translates to:
  /// **'É conta a pagar/receber (pendente)'**
  String get companyIsPayable;

  /// No description provided for @companySetDueDate.
  ///
  /// In pt, this message translates to:
  /// **'Definir vencimento'**
  String get companySetDueDate;

  /// No description provided for @companySave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get companySave;

  /// No description provided for @companyCashFlowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fluxo de caixa do mês'**
  String get companyCashFlowTitle;

  /// No description provided for @companyInflows.
  ///
  /// In pt, this message translates to:
  /// **'Entradas'**
  String get companyInflows;

  /// No description provided for @companyOutflows.
  ///
  /// In pt, this message translates to:
  /// **'Saídas'**
  String get companyOutflows;

  /// No description provided for @companyOperatingBalance.
  ///
  /// In pt, this message translates to:
  /// **'Saldo operacional'**
  String get companyOperatingBalance;

  /// No description provided for @companyMonthResult.
  ///
  /// In pt, this message translates to:
  /// **'Resultado do mês'**
  String get companyMonthResult;

  /// No description provided for @companyMargin.
  ///
  /// In pt, this message translates to:
  /// **'Margem'**
  String get companyMargin;

  /// No description provided for @companyPayablesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contas a pagar/receber'**
  String get companyPayablesTitle;

  /// No description provided for @companyNoPending.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento pendente.'**
  String get companyNoPending;

  /// No description provided for @companyToPay.
  ///
  /// In pt, this message translates to:
  /// **'A pagar'**
  String get companyToPay;

  /// No description provided for @companyToReceive.
  ///
  /// In pt, this message translates to:
  /// **'A receber'**
  String get companyToReceive;

  /// No description provided for @companyBillingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Faturamento e impostos · {regime}'**
  String companyBillingTitle(String regime);

  /// No description provided for @companyMonthRevenue.
  ///
  /// In pt, this message translates to:
  /// **'Receita do mês'**
  String get companyMonthRevenue;

  /// No description provided for @companyAnnualProjection.
  ///
  /// In pt, this message translates to:
  /// **'Projeção anual {annualized} de {ceiling}'**
  String companyAnnualProjection(String annualized, String ceiling);

  /// No description provided for @companyTaxReserve.
  ///
  /// In pt, this message translates to:
  /// **'Reserva de imposto (estimada)'**
  String get companyTaxReserve;

  /// No description provided for @companyEstimateDisclaimer.
  ///
  /// In pt, this message translates to:
  /// **'Estimativa aproximada — não é cálculo oficial.'**
  String get companyEstimateDisclaimer;

  /// No description provided for @companyCeilingWarning.
  ///
  /// In pt, this message translates to:
  /// **'Projeção anual em {pct}% do teto do regime.'**
  String companyCeilingWarning(String pct);

  /// No description provided for @companyCeilingExceeded.
  ///
  /// In pt, this message translates to:
  /// **'Projeção anual acima do teto do regime ({pct}%).'**
  String companyCeilingExceeded(String pct);

  /// No description provided for @companyMembersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Membros'**
  String get companyMembersTitle;

  /// No description provided for @companyRoleOwner.
  ///
  /// In pt, this message translates to:
  /// **'Dono'**
  String get companyRoleOwner;

  /// No description provided for @companyRoleAdmin.
  ///
  /// In pt, this message translates to:
  /// **'Administrador'**
  String get companyRoleAdmin;

  /// No description provided for @companyRoleMember.
  ///
  /// In pt, this message translates to:
  /// **'Colaborador'**
  String get companyRoleMember;

  /// No description provided for @companyRoleFinanceiro.
  ///
  /// In pt, this message translates to:
  /// **'Financeiro'**
  String get companyRoleFinanceiro;

  /// No description provided for @companyRoleGestor.
  ///
  /// In pt, this message translates to:
  /// **'Gestor'**
  String get companyRoleGestor;

  /// No description provided for @companyMemberEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar membro'**
  String get companyMemberEditTitle;

  /// No description provided for @companyMemberRoleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Papel'**
  String get companyMemberRoleLabel;

  /// No description provided for @companyMemberManagerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Aprovador'**
  String get companyMemberManagerLabel;

  /// No description provided for @companyMemberManagerNone.
  ///
  /// In pt, this message translates to:
  /// **'Dono ou administrador'**
  String get companyMemberManagerNone;

  /// No description provided for @companyMemberCostCenterLabel.
  ///
  /// In pt, this message translates to:
  /// **'Centro de custo'**
  String get companyMemberCostCenterLabel;

  /// No description provided for @companyMemberApprovalLimitLabel.
  ///
  /// In pt, this message translates to:
  /// **'Alçada de aprovação'**
  String get companyMemberApprovalLimitLabel;

  /// No description provided for @companyMemberApprovalLimitHint.
  ///
  /// In pt, this message translates to:
  /// **'Vazio = sem limite'**
  String get companyMemberApprovalLimitHint;

  /// No description provided for @companyMemberSaved.
  ///
  /// In pt, this message translates to:
  /// **'Membro atualizado'**
  String get companyMemberSaved;

  /// No description provided for @companyCostCentersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Centros de custo'**
  String get companyCostCentersTitle;

  /// No description provided for @companyCostCenterNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo centro de custo'**
  String get companyCostCenterNew;

  /// No description provided for @companyCostCenterEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar centro de custo'**
  String get companyCostCenterEdit;

  /// No description provided for @companyCostCenterNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get companyCostCenterNameLabel;

  /// No description provided for @companyCostCenterCodeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código (opcional)'**
  String get companyCostCenterCodeLabel;

  /// No description provided for @companyCostCenterKindLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get companyCostCenterKindLabel;

  /// No description provided for @companyCostCenterKindDepartment.
  ///
  /// In pt, this message translates to:
  /// **'Departamento'**
  String get companyCostCenterKindDepartment;

  /// No description provided for @companyCostCenterKindProject.
  ///
  /// In pt, this message translates to:
  /// **'Projeto'**
  String get companyCostCenterKindProject;

  /// No description provided for @companyCostCenterBudgetLabel.
  ///
  /// In pt, this message translates to:
  /// **'Orçamento mensal (opcional)'**
  String get companyCostCenterBudgetLabel;

  /// No description provided for @companyCostCenterActiveLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ativo'**
  String get companyCostCenterActiveLabel;

  /// No description provided for @companyCostCenterInactive.
  ///
  /// In pt, this message translates to:
  /// **'Inativo'**
  String get companyCostCenterInactive;

  /// No description provided for @companyCostCenterEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum centro de custo cadastrado'**
  String get companyCostCenterEmpty;

  /// No description provided for @companyCostCenterDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir este centro de custo? Os lançamentos existentes ficam sem alocação.'**
  String get companyCostCenterDeleteConfirm;

  /// No description provided for @companyCostCenterNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem centro de custo'**
  String get companyCostCenterNone;

  /// No description provided for @companyCostCenterRequired.
  ///
  /// In pt, this message translates to:
  /// **'Selecione um centro de custo'**
  String get companyCostCenterRequired;

  /// No description provided for @companyAccessModeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hierarquia e aprovação'**
  String get companyAccessModeTitle;

  /// No description provided for @companyAccessModeFlat.
  ///
  /// In pt, this message translates to:
  /// **'Todos veem tudo'**
  String get companyAccessModeFlat;

  /// No description provided for @companyAccessModeFlatDesc.
  ///
  /// In pt, this message translates to:
  /// **'Qualquer membro lê e lança em toda a empresa.'**
  String get companyAccessModeFlatDesc;

  /// No description provided for @companyAccessModeHierarchy.
  ///
  /// In pt, this message translates to:
  /// **'Por papel e chefia'**
  String get companyAccessModeHierarchy;

  /// No description provided for @companyAccessModeHierarchyDesc.
  ///
  /// In pt, this message translates to:
  /// **'O colaborador vê só o que lançou, e as despesas passam por aprovação.'**
  String get companyAccessModeHierarchyDesc;

  /// No description provided for @companyRequireCostCenterLabel.
  ///
  /// In pt, this message translates to:
  /// **'Exigir centro de custo'**
  String get companyRequireCostCenterLabel;

  /// No description provided for @companyRequireCostCenterDesc.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lançamento pode ser salvo sem alocação.'**
  String get companyRequireCostCenterDesc;

  /// No description provided for @companyApprovalsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovações'**
  String get companyApprovalsTitle;

  /// No description provided for @companyApprovalsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nada aguardando sua aprovação'**
  String get companyApprovalsEmpty;

  /// No description provided for @companyApprovalApprove.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar'**
  String get companyApprovalApprove;

  /// No description provided for @companyApprovalReject.
  ///
  /// In pt, this message translates to:
  /// **'Recusar'**
  String get companyApprovalReject;

  /// No description provided for @companyApprovalMarkPaid.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como paga'**
  String get companyApprovalMarkPaid;

  /// No description provided for @companyApprovalSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar para aprovação'**
  String get companyApprovalSubmit;

  /// No description provided for @companyApprovalRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recusar despesa'**
  String get companyApprovalRejectTitle;

  /// No description provided for @companyApprovalRejectReasonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Motivo da recusa'**
  String get companyApprovalRejectReasonLabel;

  /// No description provided for @companyApprovalApproved.
  ///
  /// In pt, this message translates to:
  /// **'Despesa aprovada'**
  String get companyApprovalApproved;

  /// No description provided for @companyApprovalRejected.
  ///
  /// In pt, this message translates to:
  /// **'Despesa recusada'**
  String get companyApprovalRejected;

  /// No description provided for @companyApprovalPaid.
  ///
  /// In pt, this message translates to:
  /// **'Despesa marcada como paga'**
  String get companyApprovalPaid;

  /// No description provided for @companyApprovalSubmitted.
  ///
  /// In pt, this message translates to:
  /// **'Enviada para aprovação'**
  String get companyApprovalSubmitted;

  /// No description provided for @companyApprovalStatusDraft.
  ///
  /// In pt, this message translates to:
  /// **'Rascunho'**
  String get companyApprovalStatusDraft;

  /// No description provided for @companyApprovalStatusSubmitted.
  ///
  /// In pt, this message translates to:
  /// **'Em aprovação'**
  String get companyApprovalStatusSubmitted;

  /// No description provided for @companyApprovalStatusApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovada'**
  String get companyApprovalStatusApproved;

  /// No description provided for @companyApprovalStatusRejected.
  ///
  /// In pt, this message translates to:
  /// **'Recusada'**
  String get companyApprovalStatusRejected;

  /// No description provided for @companyApprovalStatusPaid.
  ///
  /// In pt, this message translates to:
  /// **'Paga'**
  String get companyApprovalStatusPaid;

  /// No description provided for @companyApprovalHistoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get companyApprovalHistoryTitle;

  /// No description provided for @companyMyExpensesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minhas despesas'**
  String get companyMyExpensesTitle;

  /// No description provided for @companyMyExpensesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Você não tem despesas em aprovação'**
  String get companyMyExpensesEmpty;

  /// No description provided for @companyYou.
  ///
  /// In pt, this message translates to:
  /// **'(você)'**
  String get companyYou;

  /// No description provided for @companyGenerateInvite.
  ///
  /// In pt, this message translates to:
  /// **'Gerar convite'**
  String get companyGenerateInvite;

  /// No description provided for @companyInviteCodeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Código de convite'**
  String get companyInviteCodeTitle;

  /// No description provided for @companyInviteCodeHint.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhe este código. Ele expira em 7 dias.'**
  String get companyInviteCodeHint;

  /// No description provided for @companyCopyCode.
  ///
  /// In pt, this message translates to:
  /// **'Copiar código'**
  String get companyCopyCode;

  /// No description provided for @companyCodeCopied.
  ///
  /// In pt, this message translates to:
  /// **'Código copiado.'**
  String get companyCodeCopied;

  /// No description provided for @companyLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair da empresa'**
  String get companyLeave;

  /// No description provided for @companyLeaveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair desta empresa? Você perderá o acesso aos dados dela.'**
  String get companyLeaveConfirm;

  /// No description provided for @companyJoinByCode.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com código'**
  String get companyJoinByCode;

  /// No description provided for @companyJoinTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar em uma empresa'**
  String get companyJoinTitle;

  /// No description provided for @companyJoinCodeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código do convite'**
  String get companyJoinCodeLabel;

  /// No description provided for @companyJoin.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get companyJoin;

  /// No description provided for @companyJoined.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou na empresa.'**
  String get companyJoined;

  /// No description provided for @companyInviteInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Convite inválido ou expirado.'**
  String get companyInviteInvalid;

  /// No description provided for @companyCategories.
  ///
  /// In pt, this message translates to:
  /// **'Categorias'**
  String get companyCategories;

  /// No description provided for @companyNewCategory.
  ///
  /// In pt, this message translates to:
  /// **'Nova categoria'**
  String get companyNewCategory;

  /// No description provided for @companyCategoryName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da categoria'**
  String get companyCategoryName;

  /// No description provided for @companyNoCategories.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma categoria ainda.'**
  String get companyNoCategories;

  /// No description provided for @companyNoCategory.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get companyNoCategory;

  /// No description provided for @companyCategoryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria (opcional)'**
  String get companyCategoryLabel;

  /// No description provided for @companyDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get companyDelete;

  /// No description provided for @companyEditEntry.
  ///
  /// In pt, this message translates to:
  /// **'Editar lançamento'**
  String get companyEditEntry;

  /// No description provided for @companyOverduePayable.
  ///
  /// In pt, this message translates to:
  /// **'Vencidas a pagar'**
  String get companyOverduePayable;

  /// No description provided for @companyOverdueReceivable.
  ///
  /// In pt, this message translates to:
  /// **'Vencidas a receber'**
  String get companyOverdueReceivable;

  /// No description provided for @companyDeleteEntry.
  ///
  /// In pt, this message translates to:
  /// **'Excluir este lançamento? Esta ação não pode ser desfeita.'**
  String get companyDeleteEntry;

  /// No description provided for @companyEntryDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Lançamento excluído.'**
  String get companyEntryDeleted;

  /// No description provided for @companyInviteByEmail.
  ///
  /// In pt, this message translates to:
  /// **'Convidar por e-mail'**
  String get companyInviteByEmail;

  /// No description provided for @companyInviteEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail do convidado'**
  String get companyInviteEmailLabel;

  /// No description provided for @companyInviteSent.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado por e-mail.'**
  String get companyInviteSent;

  /// No description provided for @companyRecurring.
  ///
  /// In pt, this message translates to:
  /// **'Recorrentes'**
  String get companyRecurring;

  /// No description provided for @companyReports.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios'**
  String get companyReports;

  /// No description provided for @companyMembers.
  ///
  /// In pt, this message translates to:
  /// **'Membros'**
  String get companyMembers;

  /// No description provided for @companySettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações da empresa'**
  String get companySettings;

  /// No description provided for @companySwitchCompany.
  ///
  /// In pt, this message translates to:
  /// **'Trocar empresa'**
  String get companySwitchCompany;

  /// No description provided for @companyComingSoon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get companyComingSoon;

  /// No description provided for @companySettingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Empresa atualizada.'**
  String get companySettingsSaved;

  /// No description provided for @companyOnlyOwnerEdit.
  ///
  /// In pt, this message translates to:
  /// **'Apenas o proprietário ou administrador pode editar os dados da empresa.'**
  String get companyOnlyOwnerEdit;

  /// No description provided for @companyRecurringNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova recorrência'**
  String get companyRecurringNew;

  /// No description provided for @companyRecurringNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get companyRecurringNameLabel;

  /// No description provided for @companyRecurringEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conta recorrente ainda.'**
  String get companyRecurringEmpty;

  /// No description provided for @companyRecurringDueDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia de vencimento'**
  String get companyRecurringDueDay;

  /// No description provided for @companyRecurringGenerate.
  ///
  /// In pt, this message translates to:
  /// **'Gerar lançamentos do mês'**
  String get companyRecurringGenerate;

  /// No description provided for @companyRecurringNothing.
  ///
  /// In pt, this message translates to:
  /// **'Nada a gerar neste mês.'**
  String get companyRecurringNothing;

  /// No description provided for @companyRecurringGeneratedOk.
  ///
  /// In pt, this message translates to:
  /// **'Lançamentos do mês gerados.'**
  String get companyRecurringGeneratedOk;

  /// No description provided for @companyDreTitle.
  ///
  /// In pt, this message translates to:
  /// **'DRE (gerencial)'**
  String get companyDreTitle;

  /// No description provided for @companyDreGrossRevenue.
  ///
  /// In pt, this message translates to:
  /// **'Receita bruta'**
  String get companyDreGrossRevenue;

  /// No description provided for @companyDreExpenses.
  ///
  /// In pt, this message translates to:
  /// **'Despesas'**
  String get companyDreExpenses;

  /// No description provided for @companyDreResult.
  ///
  /// In pt, this message translates to:
  /// **'Resultado'**
  String get companyDreResult;

  /// No description provided for @companyDreEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem lançamentos no mês.'**
  String get companyDreEmpty;

  /// No description provided for @companyDreTaxNote.
  ///
  /// In pt, this message translates to:
  /// **'Impostos não deduzidos — estimativa no painel da empresa.'**
  String get companyDreTaxNote;

  /// No description provided for @companyCnaeLabel.
  ///
  /// In pt, this message translates to:
  /// **'CNAE (opcional)'**
  String get companyCnaeLabel;

  /// No description provided for @companyEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail da empresa (opcional)'**
  String get companyEmailLabel;

  /// No description provided for @companyPhoneLabel.
  ///
  /// In pt, this message translates to:
  /// **'Telefone (opcional)'**
  String get companyPhoneLabel;

  /// No description provided for @companyLogoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Logo da empresa'**
  String get companyLogoTitle;

  /// No description provided for @companyLogoChange.
  ///
  /// In pt, this message translates to:
  /// **'Alterar logo'**
  String get companyLogoChange;

  /// No description provided for @companyLogoPresets.
  ///
  /// In pt, this message translates to:
  /// **'Ícones prontos'**
  String get companyLogoPresets;

  /// No description provided for @companyLogoUpload.
  ///
  /// In pt, this message translates to:
  /// **'Enviar foto'**
  String get companyLogoUpload;

  /// No description provided for @companyLogoHint.
  ///
  /// In pt, this message translates to:
  /// **'JPG, PNG ou WebP, até 5 MB. A imagem é reduzida antes do envio.'**
  String get companyLogoHint;

  /// No description provided for @companyLogoRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover logo'**
  String get companyLogoRemove;

  /// No description provided for @companyLogoSaved.
  ///
  /// In pt, this message translates to:
  /// **'Logo atualizado.'**
  String get companyLogoSaved;

  /// No description provided for @companyLogoTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'A imagem passa de 5 MB. Escolha uma menor.'**
  String get companyLogoTooLarge;

  /// No description provided for @companyMonthlyDas.
  ///
  /// In pt, this message translates to:
  /// **'DAS mensal (estimativa)'**
  String get companyMonthlyDas;

  /// No description provided for @companyPaymentMethod.
  ///
  /// In pt, this message translates to:
  /// **'Forma de pagamento'**
  String get companyPaymentMethod;

  /// No description provided for @companyPaymentNone.
  ///
  /// In pt, this message translates to:
  /// **'Não informar'**
  String get companyPaymentNone;

  /// No description provided for @companyProLabore.
  ///
  /// In pt, this message translates to:
  /// **'Pró-labore'**
  String get companyProLabore;

  /// No description provided for @companyProLaboreIncluded.
  ///
  /// In pt, this message translates to:
  /// **'Pró-labore (incluído)'**
  String get companyProLaboreIncluded;

  /// No description provided for @companyEditCategory.
  ///
  /// In pt, this message translates to:
  /// **'Editar categoria'**
  String get companyEditCategory;

  /// No description provided for @companyCategoryLimitField.
  ///
  /// In pt, this message translates to:
  /// **'Limite mensal (opcional)'**
  String get companyCategoryLimitField;

  /// No description provided for @companyCategoryLimit.
  ///
  /// In pt, this message translates to:
  /// **'Limite: {value}'**
  String companyCategoryLimit(String value);

  /// No description provided for @companyCashFlowProjectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fluxo de caixa projetado'**
  String get companyCashFlowProjectionTitle;

  /// No description provided for @companyCashFlowOverdue.
  ///
  /// In pt, this message translates to:
  /// **'Vencidos'**
  String get companyCashFlowOverdue;

  /// No description provided for @companyCashFlowNext7.
  ///
  /// In pt, this message translates to:
  /// **'Próximos 7 dias'**
  String get companyCashFlowNext7;

  /// No description provided for @companyCashFlowNext30.
  ///
  /// In pt, this message translates to:
  /// **'8 a 30 dias'**
  String get companyCashFlowNext30;

  /// No description provided for @companyCashFlowLater.
  ///
  /// In pt, this message translates to:
  /// **'Após 30 dias'**
  String get companyCashFlowLater;

  /// No description provided for @companyCashFlowNoDate.
  ///
  /// In pt, this message translates to:
  /// **'Sem vencimento'**
  String get companyCashFlowNoDate;

  /// No description provided for @companyCashFlowNet.
  ///
  /// In pt, this message translates to:
  /// **'Saldo projetado'**
  String get companyCashFlowNet;

  /// No description provided for @companyCashFlowNote.
  ///
  /// In pt, this message translates to:
  /// **'Estimativa com base nos lançamentos pendentes.'**
  String get companyCashFlowNote;

  /// No description provided for @companyAssistantHint.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte sobre a empresa…'**
  String get companyAssistantHint;

  /// No description provided for @companyAssistantError.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui responder agora. Tente de novo.'**
  String get companyAssistantError;

  /// No description provided for @companyAssistantEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte sobre o caixa, as contas e os gastos da empresa.'**
  String get companyAssistantEmpty;

  /// No description provided for @companyAssistantQ1.
  ///
  /// In pt, this message translates to:
  /// **'Qual o resultado do mês?'**
  String get companyAssistantQ1;

  /// No description provided for @companyAssistantQ2.
  ///
  /// In pt, this message translates to:
  /// **'Quanto tenho a pagar?'**
  String get companyAssistantQ2;

  /// No description provided for @companyAssistantQ3.
  ///
  /// In pt, this message translates to:
  /// **'Quanto tenho a receber?'**
  String get companyAssistantQ3;

  /// No description provided for @companyAssistantQ4.
  ///
  /// In pt, this message translates to:
  /// **'Quais meus maiores gastos?'**
  String get companyAssistantQ4;

  /// No description provided for @companyArchive.
  ///
  /// In pt, this message translates to:
  /// **'Arquivar empresa'**
  String get companyArchive;

  /// No description provided for @companyDangerZone.
  ///
  /// In pt, this message translates to:
  /// **'Zona de perigo'**
  String get companyDangerZone;

  /// No description provided for @companyArchiveConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arquivar empresa?'**
  String get companyArchiveConfirmTitle;

  /// No description provided for @companyArchiveConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'A empresa sairá das listas de todos os participantes. Os dados são preservados, mas o acesso é encerrado.'**
  String get companyArchiveConfirmBody;

  /// No description provided for @companyArchiveTypeName.
  ///
  /// In pt, this message translates to:
  /// **'Digite \"{name}\" para confirmar'**
  String companyArchiveTypeName(String name);

  /// No description provided for @companyArchived.
  ///
  /// In pt, this message translates to:
  /// **'Empresa arquivada.'**
  String get companyArchived;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @drawerSectionTools.
  ///
  /// In pt, this message translates to:
  /// **'Ferramentas'**
  String get drawerSectionTools;

  /// No description provided for @drawerCalculators.
  ///
  /// In pt, this message translates to:
  /// **'Calculadoras'**
  String get drawerCalculators;

  /// No description provided for @calcTitle.
  ///
  /// In pt, this message translates to:
  /// **'Calculadoras'**
  String get calcTitle;

  /// No description provided for @calcTabShelf.
  ///
  /// In pt, this message translates to:
  /// **'Mercado'**
  String get calcTabShelf;

  /// No description provided for @calcTabFuel.
  ///
  /// In pt, this message translates to:
  /// **'Combustível'**
  String get calcTabFuel;

  /// No description provided for @calcDimensionMass.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get calcDimensionMass;

  /// No description provided for @calcDimensionVolume.
  ///
  /// In pt, this message translates to:
  /// **'Volume'**
  String get calcDimensionVolume;

  /// No description provided for @calcDimensionCount.
  ///
  /// In pt, this message translates to:
  /// **'Unidade'**
  String get calcDimensionCount;

  /// No description provided for @calcProductA.
  ///
  /// In pt, this message translates to:
  /// **'Produto A'**
  String get calcProductA;

  /// No description provided for @calcProductB.
  ///
  /// In pt, this message translates to:
  /// **'Produto B'**
  String get calcProductB;

  /// No description provided for @calcPrice.
  ///
  /// In pt, this message translates to:
  /// **'Preço'**
  String get calcPrice;

  /// No description provided for @calcQuantity.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get calcQuantity;

  /// No description provided for @calcUnitGram.
  ///
  /// In pt, this message translates to:
  /// **'g'**
  String get calcUnitGram;

  /// No description provided for @calcUnitKilogram.
  ///
  /// In pt, this message translates to:
  /// **'kg'**
  String get calcUnitKilogram;

  /// No description provided for @calcUnitMilliliter.
  ///
  /// In pt, this message translates to:
  /// **'ml'**
  String get calcUnitMilliliter;

  /// No description provided for @calcUnitLiter.
  ///
  /// In pt, this message translates to:
  /// **'L'**
  String get calcUnitLiter;

  /// No description provided for @calcUnitCount.
  ///
  /// In pt, this message translates to:
  /// **'un'**
  String get calcUnitCount;

  /// No description provided for @calcPer100g.
  ///
  /// In pt, this message translates to:
  /// **'por 100 g'**
  String get calcPer100g;

  /// No description provided for @calcPerKg.
  ///
  /// In pt, this message translates to:
  /// **'por kg'**
  String get calcPerKg;

  /// No description provided for @calcPer100ml.
  ///
  /// In pt, this message translates to:
  /// **'por 100 ml'**
  String get calcPer100ml;

  /// No description provided for @calcPerLiter.
  ///
  /// In pt, this message translates to:
  /// **'por litro'**
  String get calcPerLiter;

  /// No description provided for @calcPerUnit.
  ///
  /// In pt, this message translates to:
  /// **'por unidade'**
  String get calcPerUnit;

  /// No description provided for @calcShelfIdle.
  ///
  /// In pt, this message translates to:
  /// **'Preencha preço e quantidade dos dois produtos para comparar.'**
  String get calcShelfIdle;

  /// No description provided for @calcShelfWinner.
  ///
  /// In pt, this message translates to:
  /// **'{product} sai {percent} mais barato {reference}'**
  String calcShelfWinner(String product, String percent, String reference);

  /// No description provided for @calcShelfTie.
  ///
  /// In pt, this message translates to:
  /// **'Empate: os dois custam o mesmo {reference}'**
  String calcShelfTie(String reference);

  /// No description provided for @calcShelfSaved.
  ///
  /// In pt, this message translates to:
  /// **'Economia de {amount} na embalagem de {quantity}'**
  String calcShelfSaved(String amount, String quantity);

  /// No description provided for @calcErrorInvalidNumber.
  ///
  /// In pt, this message translates to:
  /// **'Número inválido'**
  String get calcErrorInvalidNumber;

  /// No description provided for @calcErrorNonPositive.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor maior que zero'**
  String get calcErrorNonPositive;

  /// No description provided for @calcErrorIncompatibleUnits.
  ///
  /// In pt, this message translates to:
  /// **'Unidades incompatíveis'**
  String get calcErrorIncompatibleUnits;

  /// No description provided for @calcInvalidHint.
  ///
  /// In pt, this message translates to:
  /// **'Corrija o campo destacado para ver o resultado.'**
  String get calcInvalidHint;

  /// No description provided for @calcHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como é calculado?'**
  String get calcHowTitle;

  /// No description provided for @calcShelfHowBody.
  ///
  /// In pt, this message translates to:
  /// **'Dividimos o preço de cada produto pela quantidade e comparamos o custo na mesma medida (por 100 g, kg, 100 ml, litro ou unidade). A porcentagem mostra quanto o mais barato custa a menos que o mais caro.'**
  String get calcShelfHowBody;

  /// No description provided for @calcFuelModeEthanol.
  ///
  /// In pt, this message translates to:
  /// **'Etanol × Gasolina'**
  String get calcFuelModeEthanol;

  /// No description provided for @calcFuelModeGrades.
  ///
  /// In pt, this message translates to:
  /// **'Comum × Aditivada'**
  String get calcFuelModeGrades;

  /// No description provided for @calcEthanolPrice.
  ///
  /// In pt, this message translates to:
  /// **'Etanol (litro)'**
  String get calcEthanolPrice;

  /// No description provided for @calcGasolinePrice.
  ///
  /// In pt, this message translates to:
  /// **'Gasolina (litro)'**
  String get calcGasolinePrice;

  /// No description provided for @calcUseMyCar.
  ///
  /// In pt, this message translates to:
  /// **'Usar o consumo do meu carro'**
  String get calcUseMyCar;

  /// No description provided for @calcUseMyCarHint.
  ///
  /// In pt, this message translates to:
  /// **'Mais preciso que a regra dos 70%'**
  String get calcUseMyCarHint;

  /// No description provided for @calcEthanolKmPerLiter.
  ///
  /// In pt, this message translates to:
  /// **'Etanol (km/l)'**
  String get calcEthanolKmPerLiter;

  /// No description provided for @calcGasolineKmPerLiter.
  ///
  /// In pt, this message translates to:
  /// **'Gasolina (km/l)'**
  String get calcGasolineKmPerLiter;

  /// No description provided for @calcFuelIdle.
  ///
  /// In pt, this message translates to:
  /// **'Informe os preços por litro para comparar.'**
  String get calcFuelIdle;

  /// No description provided for @calcFuelGoEthanol.
  ///
  /// In pt, this message translates to:
  /// **'Abasteça com etanol'**
  String get calcFuelGoEthanol;

  /// No description provided for @calcFuelGoGasoline.
  ///
  /// In pt, this message translates to:
  /// **'Abasteça com gasolina'**
  String get calcFuelGoGasoline;

  /// No description provided for @calcFuelEither.
  ///
  /// In pt, this message translates to:
  /// **'Tanto faz'**
  String get calcFuelEither;

  /// No description provided for @calcFuelSavings.
  ///
  /// In pt, this message translates to:
  /// **'Sai {percent} mais barato por km rodado'**
  String calcFuelSavings(String percent);

  /// No description provided for @calcFuelEitherBody.
  ///
  /// In pt, this message translates to:
  /// **'A diferença por km rodado é de só {percent}.'**
  String calcFuelEitherBody(String percent);

  /// No description provided for @calcFuelRatio.
  ///
  /// In pt, this message translates to:
  /// **'Etanol custa {ratio} da gasolina (limite: {threshold})'**
  String calcFuelRatio(String ratio, String threshold);

  /// No description provided for @calcFuelCostPerKm.
  ///
  /// In pt, this message translates to:
  /// **'Custo por km: etanol {ethanol} · gasolina {gasoline}'**
  String calcFuelCostPerKm(String ethanol, String gasoline);

  /// No description provided for @calcFuelSwappedWarning.
  ///
  /// In pt, this message translates to:
  /// **'Confira o consumo: o etanol costuma render menos km/l que a gasolina.'**
  String get calcFuelSwappedWarning;

  /// No description provided for @calcFuelHowBody.
  ///
  /// In pt, this message translates to:
  /// **'Pela regra padrão, o etanol compensa quando custa até 70% da gasolina, porque rende cerca de 30% menos por litro. Com o consumo do seu carro, o limite passa a ser km/l do etanol ÷ km/l da gasolina.'**
  String get calcFuelHowBody;

  /// No description provided for @calcRegularPrice.
  ///
  /// In pt, this message translates to:
  /// **'Gasolina comum (litro)'**
  String get calcRegularPrice;

  /// No description provided for @calcPremiumPrice.
  ///
  /// In pt, this message translates to:
  /// **'Gasolina aditivada (litro)'**
  String get calcPremiumPrice;

  /// No description provided for @calcTankLiters.
  ///
  /// In pt, this message translates to:
  /// **'Tanque (litros)'**
  String get calcTankLiters;

  /// No description provided for @calcTankHint.
  ///
  /// In pt, this message translates to:
  /// **'Opcional: para calcular o tanque cheio'**
  String get calcTankHint;

  /// No description provided for @calcGradesIdle.
  ///
  /// In pt, this message translates to:
  /// **'Informe o preço da comum e da aditivada.'**
  String get calcGradesIdle;

  /// No description provided for @calcGradesPremiumMore.
  ///
  /// In pt, this message translates to:
  /// **'A aditivada custa {percent} a mais'**
  String calcGradesPremiumMore(String percent);

  /// No description provided for @calcGradesPremiumLess.
  ///
  /// In pt, this message translates to:
  /// **'A aditivada está {percent} mais barata'**
  String calcGradesPremiumLess(String percent);

  /// No description provided for @calcGradesTie.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo preço por litro'**
  String get calcGradesTie;

  /// No description provided for @calcGradesPerLiter.
  ///
  /// In pt, this message translates to:
  /// **'{amount} de diferença por litro'**
  String calcGradesPerLiter(String amount);

  /// No description provided for @calcGradesTank.
  ///
  /// In pt, this message translates to:
  /// **'Tanque de {liters} L: {amount} de diferença'**
  String calcGradesTank(String liters, String amount);

  /// No description provided for @calcGradesTankTotals.
  ///
  /// In pt, this message translates to:
  /// **'Comum {regular} · Aditivada {premium}'**
  String calcGradesTankTotals(String regular, String premium);

  /// No description provided for @calcGradesHowBody.
  ///
  /// In pt, this message translates to:
  /// **'Comparamos o preço por litro das duas e multiplicamos a diferença pela capacidade do tanque para mostrar quanto a mais (ou a menos) você paga para encher.'**
  String get calcGradesHowBody;

  /// No description provided for @calcExportExpense.
  ///
  /// In pt, this message translates to:
  /// **'Registrar como despesa'**
  String get calcExportExpense;

  /// No description provided for @calcExportShoppingList.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar à lista de compras'**
  String get calcExportShoppingList;

  /// No description provided for @calcExpenseShelf.
  ///
  /// In pt, this message translates to:
  /// **'Compra no mercado'**
  String get calcExpenseShelf;

  /// No description provided for @calcExpenseFuel.
  ///
  /// In pt, this message translates to:
  /// **'Abastecimento ({fuel})'**
  String calcExpenseFuel(String fuel);

  /// No description provided for @calcFuelEthanol.
  ///
  /// In pt, this message translates to:
  /// **'etanol'**
  String get calcFuelEthanol;

  /// No description provided for @calcFuelGasoline.
  ///
  /// In pt, this message translates to:
  /// **'gasolina'**
  String get calcFuelGasoline;

  /// No description provided for @calcFuelRegular.
  ///
  /// In pt, this message translates to:
  /// **'gasolina comum'**
  String get calcFuelRegular;

  /// No description provided for @calcFuelPremium.
  ///
  /// In pt, this message translates to:
  /// **'gasolina aditivada'**
  String get calcFuelPremium;

  /// No description provided for @calcExpenseSaved.
  ///
  /// In pt, this message translates to:
  /// **'{description} · economia de {amount}'**
  String calcExpenseSaved(String description, String amount);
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
