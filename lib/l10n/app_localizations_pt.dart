// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'SaldoCerto';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonDelete => 'Excluir';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsPrivacySection => 'Privacidade';

  @override
  String get settingsPrivacyMode => 'Modo Privacidade';

  @override
  String get settingsPrivacyModeDesc => 'Oculta saldos e valores em todas as telas';

  @override
  String get settingsAppearanceSection => 'Aparência visual';

  @override
  String get settingsThemeSystem => 'Padrão do sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get settingsLanguageDisplay => 'Idioma do aplicativo';

  @override
  String get settingsLanguageDesc => 'Escolha o idioma dos textos';

  @override
  String get settingsLanguageSystem => 'Padrão do sistema';

  @override
  String get settingsNotificationsSection => 'Notificações e Alertas';

  @override
  String get settingsNotifEnable => 'Ativar notificações no app';

  @override
  String get settingsNotifEnableDesc => 'Controle total de lembretes e avisos financeiros';

  @override
  String get settingsNotifPermissionDenied => 'Permissão de notificação negada no SO.';

  @override
  String get settingsBillsTime => 'Horário das Contas Fixas';

  @override
  String get settingsBillsTimeDesc => 'Hora exata em que você receberá o alerta de vencimento';

  @override
  String get settingsAdvanceLabel => 'Avisar com antecedência';

  @override
  String get settingsAdvanceSameDay => 'No dia';

  @override
  String settingsAdvanceDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dias antes', one: '1 dia antes');
    return '$_temp0';
  }

  @override
  String get settingsDailyReminder => 'Lembrete Diário de Gastos';

  @override
  String get settingsDailyReminderDesc => 'Aviso diário para manter seus registros atualizados';

  @override
  String get settingsDailyReminderTime => 'Horário do Lembrete Diário';

  @override
  String get settingsBudgetAlert => 'Alerta de Estouro de Orçamento';

  @override
  String get settingsBudgetAlertDesc => 'Avisa quando uma categoria passa do limite do mês';

  @override
  String get settingsTestNotif => 'Testar Notificação Agora';

  @override
  String get settingsTestNotifSent => 'Notificação de teste disparada!';

  @override
  String get settingsCurrencySection => 'Moeda';

  @override
  String get settingsCurrencyDisplay => 'Moeda de exibição';

  @override
  String get settingsCurrencyDisplayDesc => 'Símbolo usado em todos os valores';

  @override
  String get settingsAccountSection => 'Conta';

  @override
  String get settingsChangePassword => 'Alterar senha';

  @override
  String get settingsChangePasswordDesc => 'Defina uma nova senha de acesso';

  @override
  String get settingsDeleteAccount => 'Excluir minha conta';

  @override
  String get settingsDeleteAccountDesc => 'Apaga permanentemente sua conta e todos os dados';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountWarning =>
      'Isso apaga PERMANENTEMENTE sua conta, lançamentos, orçamentos, metas, carteiras e contas fixas. Esta ação não pode ser desfeita.';

  @override
  String get deleteAccountConfirmTitle => 'Tem certeza absoluta?';

  @override
  String get deleteAccountConfirmBody => 'Confirme para excluir definitivamente sua conta. Não há como voltar.';

  @override
  String get deleteAccountFinal => 'Excluir definitivamente';

  @override
  String get deleteAccountError => 'Não foi possível abrir o link.';
}
