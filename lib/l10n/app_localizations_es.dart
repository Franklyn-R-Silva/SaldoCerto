// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'SaldoCerto';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonBack => 'Volver';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsPrivacySection => 'Privacidad';

  @override
  String get settingsPrivacyMode => 'Modo Privacidad';

  @override
  String get settingsPrivacyModeDesc => 'Oculta saldos y montos en todas las pantallas';

  @override
  String get settingsAppearanceSection => 'Apariencia';

  @override
  String get settingsThemeSystem => 'Predeterminado del sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get settingsLanguageDisplay => 'Idioma de la aplicación';

  @override
  String get settingsLanguageDesc => 'Elige el idioma de los textos';

  @override
  String get settingsLanguageSystem => 'Predeterminado del sistema';

  @override
  String get settingsNotificationsSection => 'Notificaciones y Alertas';

  @override
  String get settingsNotifEnable => 'Activar notificaciones en la app';

  @override
  String get settingsNotifEnableDesc => 'Control total de recordatorios y avisos financieros';

  @override
  String get settingsNotifPermissionDenied => 'Permiso de notificación denegado por el SO.';

  @override
  String get settingsBillsTime => 'Horario de cuentas fijas';

  @override
  String get settingsBillsTimeDesc => 'Hora exacta en que recibirás el aviso de vencimiento';

  @override
  String get settingsAdvanceLabel => 'Avisar con antelación';

  @override
  String get settingsAdvanceSameDay => 'El mismo día';

  @override
  String settingsAdvanceDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count días antes', one: '1 día antes');
    return '$_temp0';
  }

  @override
  String get settingsDailyReminder => 'Recordatorio diario de gastos';

  @override
  String get settingsDailyReminderDesc => 'Aviso diario para mantener tus registros al día';

  @override
  String get settingsDailyReminderTime => 'Horario del recordatorio diario';

  @override
  String get settingsBudgetAlert => 'Alerta de exceso de presupuesto';

  @override
  String get settingsBudgetAlertDesc => 'Avisa cuando una categoría supera el límite del mes';

  @override
  String get settingsTestNotif => 'Probar notificación ahora';

  @override
  String get settingsTestNotifSent => '¡Notificación de prueba enviada!';

  @override
  String get settingsCurrencySection => 'Moneda';

  @override
  String get settingsCurrencyDisplay => 'Moneda de visualización';

  @override
  String get settingsCurrencyDisplayDesc => 'Símbolo usado en todos los montos';

  @override
  String get settingsAccountSection => 'Cuenta';

  @override
  String get settingsChangePassword => 'Cambiar contraseña';

  @override
  String get settingsChangePasswordDesc => 'Define una nueva contraseña de acceso';

  @override
  String get settingsDeleteAccount => 'Eliminar mi cuenta';

  @override
  String get settingsDeleteAccountDesc => 'Elimina permanentemente tu cuenta y todos los datos';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountWarning =>
      'Esto elimina PERMANENTEMENTE tu cuenta, movimientos, presupuestos, metas, billeteras y cuentas fijas. Esta acción no se puede deshacer.';

  @override
  String get deleteAccountConfirmTitle => '¿Estás completamente seguro?';

  @override
  String get deleteAccountConfirmBody => 'Confirma para eliminar definitivamente tu cuenta. No hay vuelta atrás.';

  @override
  String get deleteAccountFinal => 'Eliminar definitivamente';

  @override
  String get deleteAccountError => 'No se pudo abrir el enlace.';
}
