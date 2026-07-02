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

  @override
  String get authWelcomeBack => 'Bienvenido de nuevo';

  @override
  String get authLoginSubtitle => 'Inicia sesión para organizar tu saldo.';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordRequired => 'Ingresa tu contraseña';

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String get authForgotPassword => 'Olvidé mi contraseña';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authNoAccountSignUp => '¿No tienes cuenta? Regístrate';

  @override
  String get authEmailRequired => 'Ingresa tu correo electrónico';

  @override
  String get authEmailInvalid => 'Correo electrónico inválido';

  @override
  String get authSignupTitle => 'Crear cuenta';

  @override
  String get authSignupSubtitle => 'Comienza a organizar tu vida financiera.';

  @override
  String get authNameLabel => 'Nombre';

  @override
  String get authNameRequired => 'Ingresa tu nombre';

  @override
  String get authPasswordMinHelper => 'Mínimo de 6 caracteres';

  @override
  String get authPasswordMinLength => 'La contraseña debe tener al menos 6 caracteres';

  @override
  String get authSignUp => 'Registrarse';

  @override
  String get authAlreadyHaveAccount => 'Ya tengo una cuenta';

  @override
  String get authAccountCreatedConfirmEmail => '¡Cuenta creada! Confirma tu correo electrónico para iniciar sesión.';

  @override
  String get authForgotPasswordTitle => 'Recuperar contraseña';

  @override
  String get authForgotPasswordSubtitle => 'Te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get authSendLink => 'Enviar enlace';

  @override
  String get authResetLinkSent => 'Si el correo electrónico existe, hemos enviado un enlace de restablecimiento.';

  @override
  String get authUpdatePasswordTitle => 'Establecer nueva contraseña';

  @override
  String get authNewPasswordLabel => 'Nueva contraseña';

  @override
  String get authSavePassword => 'Guardar contraseña';

  @override
  String get authPasswordUpdated => 'Contraseña actualizada.';

  @override
  String get homeTabDashboard => 'Inicio';

  @override
  String get homeTabTransactions => 'Movimientos';

  @override
  String get homeTabBudget => 'Presupuesto';

  @override
  String get homeTabBills => 'Cuentas fijas';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name 👋';
  }

  @override
  String get homeGreetingEmpty => 'Hola';

  @override
  String homeGreetingA11y(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeFabAdd => 'Registrar';

  @override
  String get homeShowValues => 'Mostrar valores';

  @override
  String get homeHideValues => 'Ocultar valores';

  @override
  String get homeSearchTooltip => 'Búsqueda avanzada y filtros';

  @override
  String get homeNewCategory => 'Nueva categoría';

  @override
  String get homeNewBill => 'Nueva cuenta';

  @override
  String get drawerSectionAccount => 'Cuenta';

  @override
  String get drawerProfile => 'Perfil';

  @override
  String get drawerWallets => 'Carteras';

  @override
  String get drawerSavingsGoals => 'Metas de ahorro';

  @override
  String get drawerSectionAnalysis => 'Análisis';

  @override
  String get drawerReports => 'Informes';

  @override
  String get drawerCalendar => 'Calendario financiero';

  @override
  String get drawerInsights => 'Asistente e Insights';

  @override
  String get drawerSectionApp => 'App';

  @override
  String get drawerSettings => 'Configuración';

  @override
  String get drawerAbout => 'Acerca de';

  @override
  String get drawerLogout => 'Salir';

  @override
  String get drawerLogoutTitle => '¿Cerrar sesión?';

  @override
  String get drawerLogoutBody => 'Deberás iniciar sesión de nuevo para acceder a la app.';

  @override
  String get dashboardBalanceTitle => 'Saldo disponible';

  @override
  String get dashboardShowValues => 'Mostrar valores';

  @override
  String get dashboardHideValues => 'Ocultar valores';

  @override
  String get dashboardEditIncome => 'Editar ingresos';

  @override
  String get dashboardIncomeLabel => 'Ingresos';

  @override
  String get dashboardFixedBills => 'Gastos fijos';

  @override
  String get dashboardExpensesLabel => 'Gastos';

  @override
  String get dashboardAssistantTip => 'CONSEJO DEL ASISTENTE';

  @override
  String get dashboardSpentToday => 'Gasto hoy';

  @override
  String get dashboardThisWeek => 'Esta semana';

  @override
  String get dashboardCreditCards => 'Tarjetas de crédito';

  @override
  String get dashboardInvoice => 'Factura';

  @override
  String dashboardLimit(String value) {
    return 'Límite $value';
  }

  @override
  String dashboardPercentUsed(int percent) {
    return '$percent% usado';
  }

  @override
  String get dashboardUncategorized => 'Sin categoría';

  @override
  String get dashboardSpendingByCategory => 'Gastos por categoría';

  @override
  String get dashboardNoSpending => 'No hay gastos registrados este mes.';

  @override
  String get dashboardTotal => 'Total';

  @override
  String dashboardChartSemantics(String details) {
    return 'Gráfico de gastos por categoría. $details';
  }

  @override
  String get dashboardBudgetsByCategory => 'Presupuestos por categoría';

  @override
  String get txSearchHint => 'Buscar por descripción o categoría...';

  @override
  String get txClearSearch => 'Limpiar búsqueda';

  @override
  String get txFilterAll => 'Todos';

  @override
  String get txFilterExpenses => 'Gastos';

  @override
  String get txFilterIncomes => 'Ingresos';

  @override
  String get txEmptyMonth => 'No hay movimientos este mes.\nToca \"Registrar\" para añadir uno.';

  @override
  String get txEmptyFiltered => 'No se encontraron movimientos para los filtros seleccionados.';

  @override
  String get txNoCategory => 'Sin categoría';

  @override
  String get txIncomeLabel => 'Ingreso';

  @override
  String txInstallmentLabel(String label) {
    return 'cuota $label';
  }

  @override
  String get txHiddenValue => 'valor oculto';

  @override
  String get txDeleteTitle => 'Eliminar movimiento';

  @override
  String get txDeleteBody => '¿Deseas eliminar este movimiento?';

  @override
  String get txTransferDeleteTitle => 'Eliminar transferencia';

  @override
  String get txTransferDeleteBody =>
      'Este movimiento es parte de una transferencia. Ambas partes (salida y entrada) se eliminarán juntas.';

  @override
  String get txDeleteBoth => 'Eliminar ambas';

  @override
  String get txInstallmentDeleteTitle => 'Eliminar cuota';

  @override
  String get txInstallmentDeleteBody => 'Este movimiento es en cuotas. ¿Eliminar solo esta cuota o todas?';

  @override
  String get txDeleteOnlyThis => 'Solo esta';

  @override
  String get txDeleteAll => 'Todas';

  @override
  String get txInstallmentEditTitle => 'Compra en cuotas';

  @override
  String txInstallmentEditBody(int count) {
    return 'Esta compra tiene $count cuotas. ¿Qué deseas editar?';
  }

  @override
  String get txEditScopeOne => 'Solo esta cuota';

  @override
  String get txEditScopeAll => 'Todo el plan de cuotas';

  @override
  String get txAmountPositive => 'Ingresa un valor mayor que cero.';

  @override
  String get txEditPlanTitle => 'Editar plan de cuotas';

  @override
  String get txEditTitle => 'Editar movimiento';

  @override
  String get txNewTitle => 'Nuevo movimiento';

  @override
  String get txExpense => 'Gasto';

  @override
  String get txIncome => 'Ingreso';

  @override
  String get txAmountTotal => 'Monto total';

  @override
  String get txAmount => 'Monto';

  @override
  String get txDescriptionLabel => 'Descripción o título';

  @override
  String get txAccountLabel => 'Billetera o Tarjeta';

  @override
  String get txNoneSelected => 'Ninguno seleccionado';

  @override
  String get txCategoryLabel => 'Categoría de gasto';

  @override
  String get txInstallmentsLabel => 'Cuotas';

  @override
  String get txInstallmentsHelper => 'División mensual del monto total';

  @override
  String get txInstallmentCash => 'Al contado (1x)';

  @override
  String txInstallmentCount(int count) {
    return '${count}x en tarjeta/mensual';
  }

  @override
  String txInstallmentPreview(int count, String value) {
    return 'Serán $count cuotas de $value por mes';
  }

  @override
  String txDateLabel(String date) {
    return 'Fecha: $date';
  }

  @override
  String get txSavePlan => 'Guardar plan de cuotas';

  @override
  String get txSaveChanges => 'Guardar cambios';

  @override
  String get txSaveNew => 'Registrar transacción';

  @override
  String get txTransferDefaultDescription => 'Transferencia entre cuentas';

  @override
  String get txTransferSelectAccounts => 'Selecciona la cuenta de origen y la de destino.';

  @override
  String get txTransferSameAccount => 'Las cuentas de origen y destino deben ser diferentes.';

  @override
  String get txTransferTitle => 'Transferir / Pagar factura';

  @override
  String get txTransferSubtitle => 'Mueve saldo sin distorsionar gastos';

  @override
  String get txTransferSourceLabel => 'Cuenta de origen (Sale el valor)';

  @override
  String get txTransferDestLabel => 'Cuenta de destino (Entra el valor)';

  @override
  String get txTransferAmountLabel => 'Monto a transferir (R\$)';

  @override
  String get txTransferDescriptionLabel => 'Descripción o motivo';

  @override
  String get txTransferDescriptionHint => 'Ej.: Pago factura Nubank';

  @override
  String get txTransferSubmit => 'Realizar transferencia';
}
