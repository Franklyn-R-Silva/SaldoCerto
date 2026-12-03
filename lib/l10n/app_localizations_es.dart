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
  String get commonGotIt => 'Entendido';

  @override
  String get dashboardForecastTitle => 'Proyección del mes';

  @override
  String get dashboardForecastLeftoverLabel => 'Sobrante previsto a fin de mes, a este ritmo';

  @override
  String get dashboardForecastShortfallLabel => 'Faltante previsto a fin de mes, a este ritmo';

  @override
  String dashboardForecastFooter(int days, String spend) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda 1 día',
      zero: 'Último día del mes',
    );
    return '$_temp0 · gasto previsto $spend';
  }

  @override
  String get infoForecastTitle => '¿Cómo se hace la proyección?';

  @override
  String get infoForecastBody =>
      'Tomamos tu gasto variable hasta hoy, mantenemos el mismo ritmo hasta fin de mes y sumamos las cuentas fijas. Es una estimación: si moderas el gasto, te sobra más.';

  @override
  String get infoHintLabel => 'Ayuda';

  @override
  String get infoSpentTodayTitle => 'Gasto de hoy';

  @override
  String get infoSpentTodayBody =>
      'Solo los gastos registrados hoy. Ayuda a seguir el día y no reventar el presupuesto antes de fin de mes.';

  @override
  String get infoSpentWeekTitle => 'Gasto de la semana';

  @override
  String get infoSpentWeekBody =>
      'Los gastos de los últimos días de esta semana. Útil para notar semanas más pesadas y ajustar el resto del mes.';

  @override
  String get infoBudgetsByCategoryTitle => '¿Qué es el presupuesto por categoría?';

  @override
  String get infoBudgetsByCategoryBody =>
      'El límite de gasto mensual que defines por categoría (Comida, Transporte…). La barra muestra cuánto usaste. Al pasar del 100% aparece un aviso, pero aún puedes gastar si lo necesitas.';

  @override
  String get infoSpendingByCategoryTitle => 'Gastos por categoría';

  @override
  String get infoSpendingByCategoryBody =>
      'El gráfico muestra a dónde fue tu dinero este mes: qué categoría pesó más. Una forma rápida de ver dónde recortar.';

  @override
  String get infoTrendTitle => 'Tendencia de los últimos meses';

  @override
  String get infoTrendBody =>
      'Ingresos y gastos de los últimos meses lado a lado. Ayuda a ver si estás ahorrando, gastando más o estable en el tiempo.';

  @override
  String get infoCreditCardsTitle => 'Factura vs. límite de la tarjeta';

  @override
  String get infoCreditCardsBody =>
      'La factura es lo que ya gastaste en el ciclo actual. El límite es el tope que el banco permite. La factura puede estar baja y aún quedar límite: son cosas distintas.';

  @override
  String get infoTotalBudgetedTitle => '¿Qué es el \'total presupuestado\'?';

  @override
  String get infoTotalBudgetedBody =>
      'La suma de todos los límites que definiste en las categorías. Por debajo de tus ingresos queda dinero por asignar; por encima, tus presupuestos superan lo que ganas.';

  @override
  String get infoRecurringFixedTitle => '¿Qué son las cuentas fijas?';

  @override
  String get infoRecurringFixedBody =>
      'Gastos que se repiten cada mes con un valor conocido (alquiler, internet, gimnasio). Registrarlos como recurrentes los incluye en tu saldo sin volver a cargarlos.';

  @override
  String get infoRecurringIncomeTitle => 'Ingreso recurrente';

  @override
  String get infoRecurringIncomeBody =>
      'Ingresos que se repiten cada mes (sueldo, bono fijo, freelance recurrente). Registrarlos todos da una visión real de lo que entra y mejora el saldo.';

  @override
  String get infoMonthlyHistoryTitle => 'Historial mensual';

  @override
  String get infoMonthlyHistoryBody =>
      'Lista de tus meses con el total de cada uno. Toca un mes para ver el detalle. Sirve para comparar períodos y ver tendencias a largo plazo.';

  @override
  String get infoInsightsTitle => '¿Qué son los insights?';

  @override
  String get infoInsightsBody =>
      'Análisis automáticos de tu dinero: la app detecta patrones (una categoría que se disparó, ingreso que bajó, un gasto inusual) y te avisa para decidir mejor.';

  @override
  String get infoBalanceTitle => '¿Qué es el saldo?';

  @override
  String get infoBalanceBody =>
      'Es cuánto te queda para gastar este mes. Parte de tus ingresos y baja a medida que registras las cuentas fijas y los gastos. Si se pone en rojo, gastaste más de lo que ganaste en el mes.';

  @override
  String get info503020Title => '¿Qué es el método 50/30/20?';

  @override
  String get info503020Body =>
      'Una regla simple para dividir los ingresos: 50% para Necesidades (alquiler, comida, cuentas), 30% para Deseos (ocio, compras) y 20% para Ahorro. Las barras muestran cuánto usaste de cada parte respecto a la meta.';

  @override
  String get infoUnbudgetedTitle => '¿Qué es \'libre para presupuestar\'?';

  @override
  String get infoUnbudgetedBody =>
      'Es la parte de tu salario que aún no asignaste a ninguna categoría. Lo ideal es acercarse a cero — cada peso con un destino. Si queda negativo, los límites que definiste suman más de lo que ganas.';

  @override
  String get infoCategoryLimitTitle => '¿Qué es el límite mensual?';

  @override
  String get infoCategoryLimitBody =>
      'Es el tope que eliges para gastar en esa categoría durante el mes (su \'presupuesto\'). Déjalo en blanco si no quieres un tope. La app te avisa cuando te acercas o lo superas.';

  @override
  String get infoRolloverTitle => '¿Qué es la acumulación (rollover)?';

  @override
  String get infoRolloverBody =>
      'Si gastas menos que el límite en un mes, lo que sobra pasa al mes siguiente y aumenta el límite disponible. Útil para gastos que varían, como regalos o mantenimiento del auto.';

  @override
  String get infoEmergencyTitle => '¿Qué es el fondo de emergencia?';

  @override
  String get infoEmergencyBody =>
      'Es dinero guardado solo para imprevistos — perder el ingreso, una emergencia médica. La recomendación clásica es juntar de 3 a 6 meses de tus gastos. La app muestra cuántos meses ya tienes guardados.';

  @override
  String get infoInvoiceTitle => '¿Por qué la compra entra en esta factura?';

  @override
  String get infoInvoiceBody =>
      'En la tarjeta de crédito el dinero no sale enseguida: la compra entra en la factura abierta. Si compras después del día de cierre, cae en la factura del mes siguiente — por eso el monto cuenta en el mes en que cierra la factura, no el día de la compra.';

  @override
  String get infoFixedBillsTitle => 'Cuentas fijas × Gastos';

  @override
  String get infoFixedBillsBody =>
      'Las cuentas fijas son gastos que se repiten cada mes (alquiler, suscripciones). Los gastos son las compras del día a día que registras una a una. Ambos, sumados, salen de tus ingresos para formar el saldo del mes.';

  @override
  String get infoSavingsRateTitle => '¿Qué es la tasa de ahorro?';

  @override
  String get infoSavingsRateBody =>
      'Es el porcentaje de tus ingresos que quedó después de los gastos en el período. Cuanto más alto, mejor — una meta saludable es ahorrar alrededor del 20%.';

  @override
  String get infoTransferTitle => '¿Qué es una transferencia?';

  @override
  String get infoTransferBody =>
      'Es mover dinero entre tus propias billeteras o cuentas (ej.: de la cuenta corriente al ahorro). No es ingreso ni gasto, así que no cambia el saldo del mes.';

  @override
  String get infoBucketPerCategoryTitle => 'Grupo en 50/30/20';

  @override
  String get infoBucketPerCategoryBody =>
      'Elige si esta categoría es Necesidad, Deseo o Ahorro. Así el método sabe en cuál de los tres grupos sumar sus gastos.';

  @override
  String get budgetBucketSectionLabel => 'Grupo en el método 50/30/20';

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
  String get commonUndo => 'Deshacer';

  @override
  String get quickAddSaveFavorite => 'Guardar como favorito';

  @override
  String get quickAddSaveFavoriteDesc => 'Aparece en la barra de registro rápido';

  @override
  String get quickAddFavorite => 'Favorito';

  @override
  String quickAddLogged(String label) {
    return 'Registrado: $label';
  }

  @override
  String get quickAddRemoveTitle => 'Quitar favorito';

  @override
  String quickAddRemoveBody(String label) {
    return '¿Quitar el favorito \"$label\"?';
  }

  @override
  String get monthPickerTitle => 'Seleccionar mes';

  @override
  String get monthPickerThisMonth => 'Este mes';

  @override
  String get quickActionAdd => 'Nuevo movimiento';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsPrivacySection => 'Privacidad';

  @override
  String get settingsPrivacyMode => 'Modo Privacidad';

  @override
  String get settingsPrivacyModeDesc => 'Oculta saldos y montos en todas las pantallas';

  @override
  String get settingsAppLock => 'Bloqueo de la aplicación';

  @override
  String get settingsAppLockDesc => 'Requiere biometría al abrir y al volver a la app';

  @override
  String get settingsAppLockUnavailable => 'Biometría no disponible en este dispositivo';

  @override
  String get biometricPromptTitle => '¿Proteger tus datos?';

  @override
  String get biometricPromptMessage =>
      'Activa el bloqueo biométrico para exigir tu huella o rostro cada vez que abras SaldoCerto. Puedes cambiarlo luego en Ajustes › Privacidad.';

  @override
  String get biometricPromptEnable => 'Activar bloqueo';

  @override
  String get biometricPromptNotNow => 'Ahora no';

  @override
  String get biometricPromptEnabled => 'Bloqueo activado. 🔒';

  @override
  String get lockScreenPrompt => 'Autentícate para acceder a SaldoCerto';

  @override
  String get lockScreenUnlock => 'Desbloquear';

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
  String get settingsHelpSection => 'Ayuda';

  @override
  String get tutorialMenuTitle => 'Menú';

  @override
  String get tutorialMenuDesc => 'Toca aquí para abrir el menú con tu perfil, informes, configuración y más.';

  @override
  String get tutorialHideBalanceTitle => 'Ocultar valores';

  @override
  String get tutorialHideBalanceDesc => 'Oculta tus saldos e importes con un toque, ideal en lugares públicos.';

  @override
  String get tutorialTabDashboardTitle => 'Inicio';

  @override
  String get tutorialTabDashboardDesc => 'Tu resumen financiero: saldo disponible, gastos y el gráfico del mes.';

  @override
  String get tutorialTabTransactionsTitle => 'Movimientos';

  @override
  String get tutorialTabTransactionsDesc => 'Consulta y busca todos tus ingresos y gastos.';

  @override
  String get tutorialTabBudgetTitle => 'Presupuesto';

  @override
  String get tutorialTabBudgetDesc => 'Organiza tus gastos por categoría y controla los límites.';

  @override
  String get tutorialTabBillsTitle => 'Cuentas Fijas';

  @override
  String get tutorialTabBillsDesc => 'Registra cuentas recurrentes y recibe recordatorios de vencimiento.';

  @override
  String get tutorialAddTitle => 'Agregar';

  @override
  String get tutorialAddDesc => 'Toca + para registrar rápidamente un nuevo ingreso o gasto.';

  @override
  String get tutorialWelcomeTitle => '¡Bienvenido a SaldoCerto!';

  @override
  String get tutorialWelcomeDesc =>
      'Hagamos un recorrido rápido por las pantallas principales. Puedes omitirlo cuando quieras.';

  @override
  String get tutorialDoneTitle => '¡Todo listo!';

  @override
  String get tutorialDoneDesc =>
      'Usa esta barra para moverte entre Inicio, Movimientos, Presupuesto y Cuentas Fijas. ¡Que lo disfrutes!';

  @override
  String get tutorialNext => 'Siguiente';

  @override
  String get tutorialPrevious => 'Atrás';

  @override
  String get tutorialSkip => 'Omitir';

  @override
  String get tutorialGotIt => 'Entendido';

  @override
  String get tutorialPageTransactionsTitle => 'Movimientos';

  @override
  String get tutorialPageTransactionsP1 => 'Aquí están todos tus ingresos y gastos del mes.';

  @override
  String get tutorialPageTransactionsP2 => 'Toca + para agregar; desliza un elemento para editarlo o eliminarlo.';

  @override
  String get tutorialPageBudgetTitle => 'Presupuesto por categoría';

  @override
  String get tutorialPageBudgetP1 => 'Crea categorías con color, icono y límite mensual.';

  @override
  String get tutorialPageBudgetP2 => 'Controla cuánto gastaste en cada una y evita pasarte del límite.';

  @override
  String get tutorialPageBillsTitle => 'Cuentas fijas';

  @override
  String get tutorialPageBillsP1 => 'Registra cuentas e ingresos recurrentes con su día de vencimiento.';

  @override
  String get tutorialPageBillsP2 => 'Recibe recordatorios y mantén tu saldo del mes al día.';

  @override
  String get tutorialPageReportsTitle => 'Informes';

  @override
  String get tutorialPageReportsP1 => 'Mira la evolución de gastos e ingresos a lo largo de los meses.';

  @override
  String get tutorialPageReportsP2 => 'Compara períodos para entender a dónde va tu dinero.';

  @override
  String get tutorialPageGoalsTitle => 'Metas de ahorro';

  @override
  String get tutorialPageGoalsP1 => 'Define objetivos y un monto a guardar para cada uno.';

  @override
  String get tutorialPageGoalsP2 => 'Sigue el progreso y la estimación de cuándo los alcanzarás.';

  @override
  String get tutorialPageWalletsTitle => 'Billeteras';

  @override
  String get tutorialPageWalletsP1 => 'Organiza tu dinero por cuenta o billetera.';

  @override
  String get tutorialPageWalletsP2 => 'Mira el saldo real de cada una y el total consolidado.';

  @override
  String get helpTitle => 'Centro de ayuda';

  @override
  String get helpSubtitle => 'Resuelve tus dudas y aprende a usar cada función de SaldoCerto.';

  @override
  String get helpAiTitle => 'Pregunta a la IA';

  @override
  String get helpAiSubtitle => 'Pregunta cómo usar la app: dónde está algo, cómo hacerlo, qué es cada parte.';

  @override
  String get helpAiHint => 'Ej.: ¿cómo exporto mis datos?';

  @override
  String get helpAiError => 'No pude responder ahora. Inténtalo de nuevo o mira las guías abajo.';

  @override
  String helpOpenScreen(String screen) {
    return 'Abrir $screen';
  }

  @override
  String get helpSearchHint => 'Buscar ayuda y funciones';

  @override
  String get helpFaqSection => 'Preguntas frecuentes';

  @override
  String get helpGuideSection => 'Guía de funciones';

  @override
  String get helpPageTutorialsSection => 'Tutoriales por página';

  @override
  String get helpReplayTutorial => 'Ver el tutorial de nuevo';

  @override
  String helpNoResults(String query) {
    return 'No se encontró nada para \"$query\"';
  }

  @override
  String get helpFaqSalaryQ => '¿Cómo defino mi salario?';

  @override
  String get helpFaqSalaryA =>
      'En el primer acceso la app pide tu salario mensual. Luego puedes cambiarlo cuando quieras desde el menú, en Perfil. Es la base de tu saldo del mes.';

  @override
  String get helpFaqBalanceQ => '¿Qué es el \"saldo\"?';

  @override
  String get helpFaqBalanceA =>
      'Es cuánto queda de tu salario en el mes: tomamos el salario, sumamos los ingresos y restamos los gastos y las cuentas del período. Aparece destacado en la pantalla Inicio.';

  @override
  String get helpFaqCategoriesQ => '¿Cómo creo y organizo categorías?';

  @override
  String get helpFaqCategoriesA =>
      'En la pestaña Presupuesto creas categorías (p. ej. Mercado, Transporte), eliges color e icono y defines un límite de gasto. La app muestra cuánto se usó en cada una.';

  @override
  String get helpFaqAddTxQ => '¿Cómo registro un ingreso o un gasto?';

  @override
  String get helpFaqAddTxA =>
      'Toca el botón + en las pestañas Inicio o Movimientos, elige si es ingreso o gasto e indica el importe, la categoría, la fecha y una descripción. Puedes editarlo o borrarlo después.';

  @override
  String get helpFaqRecurringQ => '¿Cómo funcionan las cuentas fijas?';

  @override
  String get helpFaqRecurringA =>
      'En la pestaña Cuentas Fijas registras gastos que se repiten cada mes (alquiler, suscripciones) con su día de vencimiento. La app puede recordártelo antes de cada vencimiento.';

  @override
  String get helpFaqWalletsQ => '¿Qué son las carteras/cuentas?';

  @override
  String get helpFaqWalletsA =>
      'En Carteras (desde el menú) separas tu dinero por origen —cuenta, efectivo, ahorros— y vinculas cada movimiento a una para seguir los saldos por separado.';

  @override
  String get helpFaqGoalsQ => '¿Cómo uso las metas de ahorro?';

  @override
  String get helpFaqGoalsA =>
      'En Metas (desde el menú) defines un objetivo con importe y plazo, registras los aportes y sigues una barra de progreso con una estimación de cuándo lo alcanzarás.';

  @override
  String get helpFaqNotificationsQ => '¿Cómo activo los recordatorios?';

  @override
  String get helpFaqNotificationsA =>
      'En Ajustes activas los recordatorios de cuentas por vencer, el resumen diario y las alertas de exceso de presupuesto, eligiendo los horarios. Debes permitir las notificaciones en el dispositivo.';

  @override
  String get helpFaqPrivacyQ => '¿Cómo oculto mis importes?';

  @override
  String get helpFaqPrivacyA =>
      'Toca el icono del ojo en la parte superior de la pantalla Inicio para ocultar todos los saldos e importes —útil en lugares públicos—. Tócalo de nuevo para mostrarlos.';

  @override
  String get helpFaqLanguageQ => '¿Puedo cambiar el idioma y la moneda?';

  @override
  String get helpFaqLanguageA =>
      'Sí. En Ajustes eliges el idioma (portugués, inglés o español) y la moneda con la que se muestran los importes.';

  @override
  String get helpFaqReportsQ => '¿Dónde veo los informes y el calendario?';

  @override
  String get helpFaqReportsA =>
      'En el menú encuentras Informes (gráficos por período y categoría), Calendario (movimientos por día) e Insights (consejos automáticos sobre tus gastos).';

  @override
  String get helpFaqSecurityQ => '¿Mis datos están seguros?';

  @override
  String get helpFaqSecurityA =>
      'Tus datos están en tu cuenta protegida y solo tú tienes acceso a ellos. Puedes cambiar la contraseña o eliminar la cuenta y todos los datos cuando quieras en Ajustes.';

  @override
  String get helpGuideDashboardTitle => 'Inicio (panel)';

  @override
  String get helpGuideDashboardBody =>
      'Muestra el saldo disponible del mes, el total gastado y un gráfico de gastos por categoría. Usa las flechas para cambiar de mes y el icono del ojo para ocultar los importes.';

  @override
  String get helpGuideTransactionsTitle => 'Movimientos';

  @override
  String get helpGuideTransactionsBody =>
      'Lista todos tus ingresos y gastos del mes. Toca + para añadir uno, usa la búsqueda para encontrar un movimiento y toca un elemento para editarlo o borrarlo.';

  @override
  String get helpGuideBudgetTitle => 'Presupuesto y categorías';

  @override
  String get helpGuideBudgetBody =>
      'Crea categorías con color, icono y límite de gasto. Sigue cuánto se ha usado en cada una y recibe una alerta cuando se supere un límite.';

  @override
  String get helpGuideRecurringTitle => 'Cuentas fijas';

  @override
  String get helpGuideRecurringBody =>
      'Registra gastos que se repiten cada mes con su día de vencimiento. Activa los recordatorios para que te avisen antes de cada vencimiento.';

  @override
  String get helpGuideWalletsTitle => 'Carteras';

  @override
  String get helpGuideWalletsBody =>
      'Separa tu dinero por origen (cuenta, efectivo, ahorros). Vincula cada movimiento a una cartera para seguir los saldos de forma independiente.';

  @override
  String get helpGuideGoalsTitle => 'Metas de ahorro';

  @override
  String get helpGuideGoalsBody =>
      'Define objetivos con importe y plazo, registra aportes y sigue el progreso con una estimación de cuándo alcanzarás cada meta.';

  @override
  String get helpGuideReportsTitle => 'Informes, calendario e insights';

  @override
  String get helpGuideReportsBody =>
      'Analiza tus gastos con gráficos por período y categoría, ve los movimientos día a día en el calendario y recibe consejos automáticos sobre tus hábitos financieros.';

  @override
  String get helpGuideNotificationsTitle => 'Notificaciones';

  @override
  String get helpGuideNotificationsBody =>
      'Activa los recordatorios de cuentas por vencer, el resumen diario y las alertas de exceso de presupuesto en Ajustes, eligiendo el horario de cada uno.';

  @override
  String get helpGuidePrivacyTitle => 'Privacidad y seguridad';

  @override
  String get helpGuidePrivacyBody =>
      'Oculta los importes con un toque en el icono del ojo. En Ajustes puedes cambiar la contraseña o eliminar permanentemente la cuenta y todos los datos.';

  @override
  String get helpGuideSettingsTitle => 'Ajustes y cuenta';

  @override
  String get helpGuideSettingsBody =>
      'Ajusta idioma, moneda, tema y notificaciones, repite este tutorial y gestiona tu cuenta. El menú lateral da acceso a todas las pantallas de la app.';

  @override
  String get settingsAppearanceDesc => 'Tema claro, oscuro o del sistema';

  @override
  String get settingsNotificationsDesc => 'Recordatorios de cuentas, resumen diario y alertas';

  @override
  String get settingsRegionTitle => 'Idioma y moneda';

  @override
  String get settingsRegionDesc => 'Idioma de la app y moneda mostrada';

  @override
  String get settingsPrivacySectionDesc => 'Oculta tus saldos e importes';

  @override
  String get settingsHelpDesc => 'Centro de ayuda y tutorial';

  @override
  String get settingsAccountDesc => 'Contraseña y eliminación de la cuenta';

  @override
  String get dataManagementTitle => 'Copia y restauración';

  @override
  String get dataManagementDesc => 'Exportar o restaurar tus datos';

  @override
  String get dataExportTitle => 'Exportar datos';

  @override
  String get dataExportDesc => 'Guardar una copia (JSON) de todo';

  @override
  String get dataExportCsvTitle => 'Exportar transacciones (CSV)';

  @override
  String get dataExportCsvDesc => 'Planilla de tus transacciones (Excel/Sheets)';

  @override
  String get dataExportCsvShareText => 'Mis transacciones de SaldoCerto';

  @override
  String get dataCsvDate => 'Fecha';

  @override
  String get dataCsvDescription => 'Descripción';

  @override
  String get dataCsvCategory => 'Categoría';

  @override
  String get dataCsvAccount => 'Cuenta';

  @override
  String get dataCsvType => 'Tipo';

  @override
  String get dataCsvAmount => 'Importe';

  @override
  String get dataCsvTags => 'Etiquetas';

  @override
  String get dataCsvTypeIncome => 'Ingreso';

  @override
  String get dataCsvTypeExpense => 'Gasto';

  @override
  String get dataExportShareText => 'Copia de SaldoCerto';

  @override
  String get dataExportEmpty => 'Nada para exportar todavía.';

  @override
  String get dataImportTitle => 'Restaurar datos';

  @override
  String get dataImportDesc => 'Importar desde una copia (pegar el JSON)';

  @override
  String get dataImportPasteTitle => 'Restaurar copia';

  @override
  String get dataImportPasteWarning =>
      'Esto combina los datos de la copia en tu cuenta actual (por id). Requiere conexión.';

  @override
  String get dataImportPasteHint => 'Pega aquí el contenido del archivo de copia';

  @override
  String get dataImportRestore => 'Restaurar';

  @override
  String dataImportSuccess(int count) {
    return '$count elementos restaurados.';
  }

  @override
  String get dataImportInvalid => 'Copia inválida. Revisa el contenido pegado.';

  @override
  String get settingsPasswordGoogleTitle => 'Inicio de sesión con Google';

  @override
  String get settingsPasswordGoogleDesc =>
      'Iniciaste sesión con Google: tu contraseña la gestiona tu cuenta de Google.';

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
  String get authConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get authConfirmPasswordRequired => 'Confirma tu contraseña';

  @override
  String get authPasswordsDontMatch => 'Las contraseñas no coinciden';

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authHidePassword => 'Ocultar contraseña';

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
  String get drawerSearchHint => 'Buscar…';

  @override
  String get drawerNoResults => 'No se encontró nada en el menú.';

  @override
  String get drawerDarkMode => 'Modo oscuro';

  @override
  String get drawerExpand => 'Expandir menú';

  @override
  String get drawerCollapse => 'Contraer menú';

  @override
  String get drawerReportsOverview => 'Resumen';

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
  String drawerLogoutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios hechos sin conexión aún no se enviaron. Si cierras sesión ahora, se perderán.',
      one: '1 cambio hecho sin conexión aún no se envió. Si cierras sesión ahora, se perderá.',
    );
    return '$_temp0';
  }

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
  String get dashboardVariableExpensesLabel => 'Gastos variables';

  @override
  String get dashboardSafeTitle => 'Saldo seguro hoy';

  @override
  String get dashboardSafeBody => 'Puedes gastar esto hoy sin pasarte del mes.';

  @override
  String get dashboardSafeSpentOut => 'Ya usaste el límite de hoy. Aguanta hasta mañana.';

  @override
  String get dashboardSafeOverBudget => 'Ya te pasaste del presupuesto de este mes.';

  @override
  String get infoSafeTitle => '¿Qué es el saldo seguro de hoy?';

  @override
  String get infoSafeBody =>
      'Es lo que queda del mes dividido por los días restantes: cuánto puedes gastar hoy sin pasarte del presupuesto. Baja a medida que registras los gastos de hoy.';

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
  String cardInvoiceTitle(String month) {
    return 'Factura de $month';
  }

  @override
  String cardInvoiceClosingOn(String date) {
    return 'Cierra el $date';
  }

  @override
  String cardInvoiceDueOn(String date) {
    return 'Vence el $date';
  }

  @override
  String cardInvoiceBestDay(int day) {
    return 'Mejor día de compra: día $day';
  }

  @override
  String get cardInvoicePay => 'Pagar factura';

  @override
  String get cardInvoiceEmpty => 'Sin movimientos en esta factura.';

  @override
  String get cardInvoiceEdit => 'Editar tarjeta';

  @override
  String get dashboardUncategorized => 'Sin categoría';

  @override
  String get dashboardTrendTitle => 'Tendencia (6 meses)';

  @override
  String get dashboardSpendingByCategory => 'Gastos por categoría';

  @override
  String get dashboardToggleLegend => 'Mostrar/ocultar descripción';

  @override
  String get dashboardNoSpending => 'No hay gastos registrados este mes.';

  @override
  String get dashboardTotal => 'Total';

  @override
  String dashboardChartSemantics(String details) {
    return 'Gráfico de gastos por categoría. $details';
  }

  @override
  String get monthSwitcherPrev => 'Mes anterior';

  @override
  String get monthSwitcherNext => 'Mes siguiente';

  @override
  String get dashboardBudgetsByCategory => 'Presupuestos por categoría';

  @override
  String dashboardShowMore(int count) {
    return 'Ver $count más';
  }

  @override
  String get dashboardShowLess => 'Ver menos';

  @override
  String get method503020Title => 'Método 50/30/20';

  @override
  String get bucketNeeds => 'Necesidades';

  @override
  String get bucketWants => 'Deseos';

  @override
  String get bucketSavings => 'Ahorro';

  @override
  String get method503020PromptTitle => '¿Probar el método 50/30/20?';

  @override
  String get method503020PromptMessage =>
      'Divide tus ingresos en 50% necesidades, 30% deseos y 20% ahorro. Organizaremos tus categorías automáticamente — puedes ajustarlas luego en Ajustes.';

  @override
  String get method503020PromptEnable => 'Activar';

  @override
  String get method503020Toggle => 'Método 50/30/20';

  @override
  String get method503020ToggleDesc => 'Metas por grupo (50% necesidades · 30% deseos · 20% ahorro)';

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
  String get txFilterMenuTooltip => 'Filtrar y mostrar';

  @override
  String get txHideTags => 'Ocultar etiquetas';

  @override
  String get txExpandText => 'Texto completo';

  @override
  String get txEmptyMonth => 'No hay movimientos este mes.\nToca \"Registrar\" para añadir uno.';

  @override
  String get txEmptyFiltered => 'No se encontraron movimientos para los filtros seleccionados.';

  @override
  String get txClearFilters => 'Borrar filtros';

  @override
  String get txDayToday => 'Hoy';

  @override
  String get txDayYesterday => 'Ayer';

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
  String get txBudgetAlertTitle => '¿Confirmás este gasto?';

  @override
  String txBudgetAlertOverBody(String amount, String category) {
    return 'Esto te deja $amount en rojo en $category. ¿Seguimos?';
  }

  @override
  String txBudgetAlertNearBody(int percent, String category, String amount) {
    return 'Esto usa el $percent% de tu presupuesto de $category. Quedan $amount. ¿Seguimos?';
  }

  @override
  String get txBudgetAlertConfirm => 'Gastar igual';

  @override
  String get settingsWeeklyReview => 'Resumen semanal';

  @override
  String get settingsWeeklyReviewDesc => 'Cada domingo, un resumen de tu semana: lo que aguantaste y lo que se te fue.';

  @override
  String get settingsWeeklyReviewTime => 'Hora del resumen';

  @override
  String get notifWeeklyChannelName => 'Resumen semanal';

  @override
  String get notifWeeklyChannelDesc => 'Un resumen de tu semana los domingos.';

  @override
  String get notifWeeklyTitle => '¿Cómo fue tu semana?';

  @override
  String get notifWeeklyBody => 'Mirá lo que aguantaste y lo que se te fue — y empezá la semana con control.';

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
  String get txTransfer => 'Transferencia';

  @override
  String a11yColorOption(int index) {
    return 'Color $index';
  }

  @override
  String get txAmountTotal => 'Monto total';

  @override
  String get txAmount => 'Monto';

  @override
  String get txDescriptionLabel => 'Descripción o título';

  @override
  String get txTagsLabel => 'Etiquetas';

  @override
  String get txTagsHint => 'Agregar etiqueta';

  @override
  String get txTagsAdd => 'Agregar etiqueta';

  @override
  String get txTagFilterAll => 'Todas';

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
  String txInstallmentEndsOn(String month) {
    return 'Última cuota en $month';
  }

  @override
  String txCardInvoiceInfo(String month, String due) {
    return 'Entra en la factura de $month · vence $due';
  }

  @override
  String get txAmountParcel => 'Valor de la cuota';

  @override
  String get txInstallmentByTotal => 'Total';

  @override
  String get txInstallmentByParcel => 'Cuota';

  @override
  String get txInstallmentCashPrice => 'Precio de contado (opcional)';

  @override
  String txInstallmentPreviewTotal(int count, String parcel, String total) {
    return '${count}x de $parcel · total $total';
  }

  @override
  String txInstallmentInterest(String amount) {
    return 'Intereses: $amount';
  }

  @override
  String txInstallmentInterestRate(String amount, String rate) {
    return 'Intereses: $amount · ~$rate%/mes';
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

  @override
  String get onboardingTitle => 'Vamos a empezar con SaldoCerto 🚀';

  @override
  String get onboardingSubtitle =>
      'Dinos tu ingreso mensual y SaldoCerto te muestra cuánto puedes gastar hoy sin pasarte del mes.';

  @override
  String get onboardingPrivacyNote => 'Privado: nunca te pedimos acceso a tu banco.';

  @override
  String get onboardingSalaryLabel => 'Ingreso mensual neto (R\$)';

  @override
  String get onboardingCategoriesTitle => 'Categorías iniciales';

  @override
  String get onboardingCategoriesHint => 'Toca para activar o desactivar las categorías que quieres seguir:';

  @override
  String get onboardingFinishButton => 'Finalizar y Comenzar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Volver';

  @override
  String get onboardingNotifTitle => 'Mantente al día 🔔';

  @override
  String get onboardingNotifSubtitle =>
      'Activa los recordatorios para no perder el vencimiento de tus cuentas y mantener tus registros al día. Puedes ajustar todo después en Configuración.';

  @override
  String get onboardingNotifEnable => '¿Deseas recibir recordatorios?';

  @override
  String get profileTitle => 'Perfil de Usuario';

  @override
  String get profileUpdateSuccess => '¡Perfil actualizado con éxito!';

  @override
  String get profileDefaultName => 'Usuario SaldoCerto';

  @override
  String get profileActiveAccount => 'Cuenta Activa';

  @override
  String get profilePersonalInfo => 'Información personal';

  @override
  String get profileFullNameLabel => 'Nombre completo';

  @override
  String get profileFullNameValidation => 'Ingrese su nombre';

  @override
  String get editNameTitle => 'Editar nombre';

  @override
  String get profileExpectedMonthlyIncomeLabel => 'Ingreso mensual esperado';

  @override
  String get profileSaveChanges => 'Guardar cambios';

  @override
  String get profileMonthlyIncome => 'Ingreso mensual';

  @override
  String get profileMonthlyIncomeSubtitle => 'Actualiza tu salario/ingreso del mes.';

  @override
  String get budgetEmptyMessage => 'Aún no hay categorías.\nCrea categorías para organizar tus gastos.';

  @override
  String get budgetNewCategory => 'Nueva categoría';

  @override
  String get budgetExpectedIncome => 'Ingreso esperado';

  @override
  String get budgetTotalBudgeted => 'Total presupuestado';

  @override
  String get budgetExceeded => 'Excedido';

  @override
  String get budgetFreeToBudget => 'Libre para presupuestar';

  @override
  String get budgetSuggestLimitsButton => 'Sugerir límites';

  @override
  String get budgetSuggestLimitsTitle => '¿Repartir tu salario entre las categorías?';

  @override
  String get budgetSuggestLimitsBody =>
      'Voy a sugerir un límite mensual para las categorías que aún no lo tienen, repartiendo el resto de tus ingresos entre ellas. Puedes ajustar cualquier valor después.';

  @override
  String get budgetSuggestLimitsConfirm => 'Repartir';

  @override
  String budgetSuggestLimitsDone(int count) {
    return '$count categorías con límite sugerido';
  }

  @override
  String get budgetSuggestLimitsNothing => 'Nada que sugerir ahora — define tu salario o ajusta las categorías.';

  @override
  String budgetSpentOfLimit(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String budgetSpentNoLimit(String spent) {
    return '$spent gastado (sin límite)';
  }

  @override
  String budgetExceededBy(String amount) {
    return 'Excedido en $amount';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Queda $amount';
  }

  @override
  String budgetRolloverBadge(String amount) {
    return '+$amount acumulado';
  }

  @override
  String get categoryRolloverToggle => 'Acumular sobrante';

  @override
  String get categoryRolloverToggleSubtitle => 'El sobrante del mes anterior se suma a este presupuesto';

  @override
  String get budgetEdit => 'Editar';

  @override
  String get budgetDeleteCategoryTitle => 'Eliminar categoría';

  @override
  String budgetDeleteCategoryConfirm(String name) {
    return '¿Eliminar \"$name\"? Las transacciones vinculadas a ella quedarán sin categoría.';
  }

  @override
  String get budgetEditCategory => 'Editar categoría';

  @override
  String get budgetNewCategoryTitle => 'Nueva categoría';

  @override
  String get budgetCategoryNameLabel => 'Nombre de la categoría';

  @override
  String get budgetCategoryNameRequired => 'Ingresa un nombre';

  @override
  String get budgetMonthlyLimitLabel => 'Límite mensual planificado (R\$)';

  @override
  String get budgetInvalidValue => 'Valor inválido';

  @override
  String get budgetIconLabel => 'Icono representativo';

  @override
  String get budgetColorLabel => 'Color temático';

  @override
  String get budgetSaveChanges => 'Guardar cambios';

  @override
  String get budgetAddCategory => 'Agregar categoría';

  @override
  String get goalsTitle => 'Metas de ahorro';

  @override
  String get emergencyFundTitle => 'Fondo de emergencia';

  @override
  String emergencyFundMonths(String months) {
    return '$months meses guardados';
  }

  @override
  String emergencyFundRecommended(String value) {
    return 'Recomendado: $value (6 meses de gastos)';
  }

  @override
  String get emergencyFundSet => 'Definir como reserva';

  @override
  String get emergencyFundUnset => 'Quitar reserva';

  @override
  String get goalsTargetDateOptional => 'Fecha objetivo (opcional)';

  @override
  String goalsTargetDateSet(String date) {
    return 'Fecha objetivo: $date';
  }

  @override
  String get goalsClearTargetDate => 'Quitar fecha';

  @override
  String goalsPaceForecast(String date, String value) {
    return 'Meta en $date · guarda $value/mes';
  }

  @override
  String goalsPaceOverdue(String value) {
    return 'Vencida · faltan $value';
  }

  @override
  String get goalsNewGoal => 'Nueva meta';

  @override
  String get goalsEmpty => 'Aún no hay metas.\nCrea una meta para guardar lo que sobra del salario.';

  @override
  String get goalsAchieved => '¡Meta lograda! 🎉';

  @override
  String goalsProgressPercent(int percent) {
    return '$percent% del objetivo';
  }

  @override
  String goalsForecast(int months) {
    String _temp0 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months meses', one: '$months mes');
    return 'Previsión: con el excedente actual, termina en ~$_temp0!';
  }

  @override
  String goalsOfAmount(String amount) {
    return ' de $amount';
  }

  @override
  String goalsRemainingAmount(String amount) {
    return 'Faltan $amount';
  }

  @override
  String get goalsSaveAmount => 'Guardar importe';

  @override
  String get goalsDeleteTitle => 'Eliminar meta';

  @override
  String goalsDeleteConfirm(String name) {
    return '¿Deseas eliminar \"$name\"?';
  }

  @override
  String get goalsEdit => 'Editar';

  @override
  String get goalsEditGoal => 'Editar meta';

  @override
  String get goalsNameLabel => 'Nombre';

  @override
  String get goalsNameHint => 'Reserva, viaje...';

  @override
  String get goalsNameRequired => 'Ingresa un nombre';

  @override
  String get goalsTargetLabel => 'Monto de la meta';

  @override
  String get goalsCreateGoal => 'Crear meta';

  @override
  String goalsDepositTitle(String name) {
    return 'Guardar en \"$name\"';
  }

  @override
  String get goalsDeposit => 'Guardar';

  @override
  String get recurringEmptyMessage =>
      'Aún no hay cuentas fijas.\nAgrega alquiler, suscripciones y otras cuentas mensuales.';

  @override
  String get recurringNewBill => 'Nueva cuenta';

  @override
  String get recurringFixedCommitments => 'Compromisos Fijos';

  @override
  String get recurringMonthlyActiveTotal => 'Total mensual de cuentas activas';

  @override
  String get recurringMonthlyIncomeTotal => 'Ingresos recurrentes';

  @override
  String get recurringTypeExpense => 'Gasto';

  @override
  String get recurringTypeIncome => 'Ingreso';

  @override
  String get recurringPausedBadge => 'PAUSADA';

  @override
  String recurringDueOnDay(int day) {
    return 'vence el día $day';
  }

  @override
  String recurringReceiveOnDay(int day) {
    return 'se recibe el día $day';
  }

  @override
  String get recurringStatusPausedPeriod => 'Pausada · período';

  @override
  String get recurringStatusPausedPermanent => 'Pausada · permanente';

  @override
  String recurringStatusPermanent(String due) {
    return 'Permanente · $due';
  }

  @override
  String recurringStatusInstallment(int current, int total, String due) {
    return 'Cuota $current/$total · $due';
  }

  @override
  String recurringStatusStartsIn(String month) {
    return 'Comienza en $month';
  }

  @override
  String recurringStatusEndedIn(String month) {
    return 'Finalizada en $month';
  }

  @override
  String recurringStatusPeriod(String due) {
    return 'Período · $due';
  }

  @override
  String get recurringStartMonthHelp => 'Mes inicial';

  @override
  String get recurringDeleteTitle => 'Eliminar cuenta';

  @override
  String recurringDeleteConfirm(String name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get recurringEditTitle => 'Editar cuenta fija';

  @override
  String get recurringNewTitle => 'Nueva cuenta fija';

  @override
  String get recurringNameLabel => 'Nombre';

  @override
  String get recurringNameHint => 'Alquiler, Netflix, financiación...';

  @override
  String get recurringNameRequired => 'Ingresa un nombre';

  @override
  String get recurringDueDayLabel => 'Día de vencimiento';

  @override
  String recurringDayOption(int day) {
    return 'Día $day';
  }

  @override
  String get recurringCategoryLabel => 'Categoría';

  @override
  String get recurringNoCategory => 'Sin categoría';

  @override
  String get recurringTypePermanent => 'Permanente';

  @override
  String get recurringTypePeriod => 'Período';

  @override
  String recurringStartMonthButton(String month) {
    return 'Mes inicial: $month';
  }

  @override
  String recurringActiveSinceButton(String month) {
    return 'Vigente desde: $month';
  }

  @override
  String get recurringMonthsCountLabel => 'Cantidad de meses';

  @override
  String recurringMonthsOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count meses', one: '$count mes');
    return '$_temp0';
  }

  @override
  String recurringActiveUntil(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cuotas', one: '$count cuota');
    return 'Activa hasta $month ($_temp0)';
  }

  @override
  String get recurringAdd => 'Agregar';

  @override
  String get recurringResume => 'Reanudar';

  @override
  String get recurringPause => 'Pausar';

  @override
  String get accountTypeChecking => 'Cuenta corriente';

  @override
  String get accountTypeSavings => 'Ahorros';

  @override
  String get accountTypeCash => 'Efectivo';

  @override
  String get accountTypeCreditCard => 'Tarjeta de crédito';

  @override
  String get accountsTitle => 'Carteras y cuentas';

  @override
  String get accountsTransferTooltip => 'Transferir / Pagar factura';

  @override
  String get accountsNew => 'Nueva cuenta';

  @override
  String get accountsEmpty => 'Aún no hay cuentas.\nCrea cuentas, carteras o tarjetas para separar tu dinero.';

  @override
  String get accountsTransferButton => 'Transferir saldo o pagar factura';

  @override
  String accountsMonthMovement(String income, String expense) {
    return 'Mes: +$income / -$expense';
  }

  @override
  String get accountsMonthInvoice => 'Factura del mes';

  @override
  String accountsLimit(String amount) {
    return 'Límite $amount';
  }

  @override
  String accountsClosingDaySuffix(int day) {
    return ' · cierra el día $day';
  }

  @override
  String accountsDueDaySuffix(int day) {
    return ' · vence el día $day';
  }

  @override
  String get accountsEditTitle => 'Editar cuenta';

  @override
  String get accountsNewTitle => 'Nueva cuenta';

  @override
  String get accountsNameLabel => 'Nombre';

  @override
  String get accountsNameHint => 'Nubank, Cartera, Itaú...';

  @override
  String get accountsNameRequired => 'Ingresa un nombre';

  @override
  String get accountsTypeLabel => 'Tipo de cuenta';

  @override
  String get accountsCardLimitLabel => 'Límite de la tarjeta';

  @override
  String get accountsOpeningBalanceLabel => 'Saldo inicial';

  @override
  String get accountsOpeningBalanceHint => 'Saldo actual de esta cuenta';

  @override
  String get accountsBalanceLabel => 'Saldo';

  @override
  String get accountsTotalBalance => 'Saldo total';

  @override
  String get accountsOpeningDayLabel => 'Día de apertura';

  @override
  String get accountsClosingDayLabel => 'Día de cierre';

  @override
  String get accountsDueDayLabel => 'Día de vencimiento';

  @override
  String accountsCardCycleSummary(int open, int close, int due) {
    return 'Abre el día $open · cierra el día $close · vence el día $due';
  }

  @override
  String accountsDayOption(int day) {
    return 'Día $day';
  }

  @override
  String get accountsCardCycleHelp => 'La factura abre el día siguiente al cierre y vence en el día de vencimiento.';

  @override
  String get accountsCardOpen => 'Abierta';

  @override
  String get accountsCardClosed => 'Cerrada';

  @override
  String accountsCardClosesIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Cierra en $days días',
      one: 'Cierra mañana',
      zero: 'Cierra hoy',
    );
    return '$_temp0';
  }

  @override
  String accountsCardDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence en $days días',
      one: 'Vence mañana',
      zero: 'Vence hoy',
    );
    return '$_temp0';
  }

  @override
  String accountsCardClosingDay(int day) {
    return 'cierra el día $day';
  }

  @override
  String accountsCardDueDay(int day) {
    return 'vence el día $day';
  }

  @override
  String get accountsColorLabel => 'Color identificador';

  @override
  String get accountsIconLabel => 'Icono';

  @override
  String get accountsSaveChanges => 'Guardar cambios';

  @override
  String get accountsCreate => 'Crear cuenta';

  @override
  String get insightsTitle => 'Asistente e Insights';

  @override
  String get insightsAssistantTitle => 'Asistente Inteligente';

  @override
  String get insightsAssistantSubtitle =>
      'Recomendaciones y alertas automáticas en tiempo real basadas en tu comportamiento.';

  @override
  String get insightsSectionAnalysesAlerts => 'ANÁLISIS Y ALERTAS DEL MES';

  @override
  String get insightsEmpty => 'Aún no hay análisis para este mes. Registra movimientos y los insights aparecerán aquí.';

  @override
  String get searchHint => 'Buscar por descripción, importe...';

  @override
  String get searchFilterIncomes => 'Ingresos';

  @override
  String get searchFilterExpenses => 'Gastos';

  @override
  String get searchWalletHint => 'Cartera';

  @override
  String get searchAllWallets => 'Todas las carteras';

  @override
  String get searchCategoryHint => 'Categoría';

  @override
  String get searchAllCategories => 'Todas las categorías';

  @override
  String get searchEmpty => 'No se encontraron movimientos.\nIntenta cambiar los filtros o el texto buscado.';

  @override
  String get searchClearFilters => 'Limpiar filtros';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count resultados', one: '1 resultado');
    return '$_temp0';
  }

  @override
  String get aboutTitle => 'Acerca de SaldoCerto';

  @override
  String get aboutOpenLinkError => 'No se pudo abrir el enlace.';

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get aboutDescription =>
      'Organiza tus finanzas con precisión a partir de tu salario: define metas, registra transacciones mensuales y controla tu saldo disponible en tiempo real.';

  @override
  String get aboutPrivacyPolicy => 'Política de Privacidad';

  @override
  String get calendarTitle => 'Calendario Financiero';

  @override
  String get calendarCollapse => 'Contraer calendario';

  @override
  String get calendarExpand => 'Mostrar calendario';

  @override
  String get calendarWeekdaySun => 'Dom';

  @override
  String get calendarWeekdayMon => 'Lun';

  @override
  String get calendarWeekdayTue => 'Mar';

  @override
  String get calendarWeekdayWed => 'Mié';

  @override
  String get calendarWeekdayThu => 'Jue';

  @override
  String get calendarWeekdayFri => 'Vie';

  @override
  String get calendarWeekdaySat => 'Sáb';

  @override
  String calendarDayHeader(int day, String month) {
    return 'Día $day de $month';
  }

  @override
  String calendarDaySummary(int txCount, int billCount) {
    String _temp0 = intl.Intl.pluralLogic(
      txCount,
      locale: localeName,
      other: '$txCount movimientos',
      one: '1 movimiento',
    );
    String _temp1 = intl.Intl.pluralLogic(
      billCount,
      locale: localeName,
      other: '$billCount cuentas fijas',
      one: '1 cuenta fija',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get calendarNoActivity => 'Sin movimientos en este día.';

  @override
  String get calendarBillsDueSection => 'Cuentas Fijas por Vencer';

  @override
  String get calendarLegendIncome => 'Ingresos';

  @override
  String get calendarLegendExpense => 'Gastos';

  @override
  String get calendarLegendBills => 'Cuentas';

  @override
  String get calendarTransactionsSection => 'Movimientos Realizados';

  @override
  String get calendarTransactionFallback => 'Movimiento';

  @override
  String get reportsTitle => 'Análisis e Informes';

  @override
  String get tagReportTitle => 'Gastos por etiqueta';

  @override
  String get tagReportEmpty => 'No hay movimientos con etiqueta este mes.';

  @override
  String get categoryTrendTitle => 'Tendencia por categoría';

  @override
  String get categoryTrendNoCategories => 'Crea categorías para seguir la tendencia de gastos.';

  @override
  String get categoryTrendPickHint => 'Categoría';

  @override
  String get categoryTrendLast6 => 'Últimos 6 meses';

  @override
  String get categoryTrendEmpty => 'Sin gastos en esta categoría en los últimos 6 meses.';

  @override
  String get categoryTrendMonthlyAverage => 'Promedio mensual';

  @override
  String get categoryTrendTotal6 => 'Total (6 meses)';

  @override
  String get categoryTrendVsAverage => 'Tendencia';

  @override
  String categoryTrendSemantics(String summary) {
    return 'Tendencia de gastos: $summary';
  }

  @override
  String get infoCategoryTrendTitle => 'Tendencia por categoría';

  @override
  String get infoCategoryTrendBody =>
      'Muestra cuánto gastaste en esta categoría en cada uno de los últimos 6 meses, incluidas las cuentas fijas activas. Úsalo para ver si un gasto sube o baja con el tiempo.';

  @override
  String get annualRecapTitle => 'Tu año en números';

  @override
  String get annualRecapEmpty => 'Sin datos para este año.';

  @override
  String get annualRecapSavingsRate => 'Tasa de ahorro';

  @override
  String get annualRecapMonthlySpend => 'Gasto por mes';

  @override
  String get annualRecapTopCategories => 'Mayores categorías';

  @override
  String get annualRecapTopTags => 'Mayores etiquetas';

  @override
  String get reportsExportTooltip => 'Exportar';

  @override
  String reportsTrendSemantics(String details) {
    return 'Gráfico de gastos e ingresos de los últimos 6 meses. $details';
  }

  @override
  String get reportsExportCsv => 'Exportar CSV';

  @override
  String get reportsExportPdf => 'Exportar PDF';

  @override
  String get reportsEmpty => 'No hay historial disponible para generar informes.';

  @override
  String get reportsLast6Months => 'Gastos e ingresos de los últimos 6 meses';

  @override
  String get reportsMonthlyHistory => 'Historial mensual detallado';

  @override
  String reportsPeriodRange(String start, String end) {
    return 'Período: $start a $end';
  }

  @override
  String reportsReportOf(String month) {
    return 'Informe de $month';
  }

  @override
  String get reportsNothingToExport => 'No hay movimientos en el período para exportar.';

  @override
  String get reportsChooseCustomPeriod => 'Elegir período personalizado';

  @override
  String get reportsChange => 'Cambiar';

  @override
  String get reportsClearPeriod => 'Borrar período';

  @override
  String get reportsPeriodLoadError => 'Error al cargar el período.';

  @override
  String get reportsIncome => 'Ingresos';

  @override
  String get reportsExpenses => 'Gastos';

  @override
  String get reportsBalance => 'Saldo';

  @override
  String get reportsEntries => 'Movimientos';

  @override
  String get reportsExecutiveSummary => 'Resumen Ejecutivo del Período';

  @override
  String get reportsMonthlyAverage => 'Promedio Mensual';

  @override
  String reportsHighestSpending(String month) {
    return 'Mayor Gasto ($month)';
  }

  @override
  String reportsLowestSpending(String month) {
    return 'Menor Gasto ($month)';
  }

  @override
  String insightLimitExceededTitle(String category) {
    return 'Presupuesto superado en $category';
  }

  @override
  String insightLimitExceededDesc(String spent, String limit) {
    return 'Has gastado $spent, superando el límite planificado de $limit.';
  }

  @override
  String insightLimitWarningTitle(String category) {
    return 'Atención al límite de $category';
  }

  @override
  String insightLimitWarningDesc(int percent, String spent) {
    return 'Ya has consumido el $percent% ($spent) de tu presupuesto mensual para esta categoría.';
  }

  @override
  String insightUpcomingBillsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuentas vencen pronto',
      one: '1 cuenta vence pronto',
    );
    return '$_temp0';
  }

  @override
  String insightUpcomingBillsDesc(String amount) {
    return 'Tienes cuentas fijas que suman $amount por vencer en los próximos 5 días.';
  }

  @override
  String get insightExpenseOverIncomeTitle => 'Gastos superiores a los ingresos';

  @override
  String insightExpenseOverIncomeDesc(String amount, String amount2) {
    return 'Tus gastos de este mes ($amount) ya superan tus ingresos registrados ($amount2).';
  }

  @override
  String get insightHealthySavingsTitle => 'Excelente salud financiera';

  @override
  String insightHealthySavingsDesc(int percent) {
    return 'Solo has comprometido el $percent% de tus ingresos hasta ahora, manteniendo un margen seguro para ahorrar.';
  }

  @override
  String get insightDuplicateIncomeTitle => 'Ingreso parecido a tu salario';

  @override
  String insightDuplicateIncomeDesc(String amount) {
    return 'Tienes un ingreso recurrente de $amount cercano a tu salario registrado. Revisa que no estés contando el mismo ingreso dos veces.';
  }

  @override
  String get insightLowSavingsTitle => 'Tu ahorro está bajo';

  @override
  String insightLowSavingsDesc(int percent) {
    return 'Este mes ahorraste solo el $percent% de tus ingresos. Una meta saludable es ahorrar alrededor del 20%.';
  }

  @override
  String insightBucketOverTargetTitle(String bucket) {
    return 'Grupo $bucket sobre la meta';
  }

  @override
  String insightBucketOverTargetDesc(String bucket, int percent, int target) {
    return 'Ya comprometiste el $percent% de tus ingresos en $bucket — la meta del método 50/30/20 es $target%.';
  }

  @override
  String insightAtypicalExpenseTitle(String category) {
    return 'Gasto fuera de lo habitual en $category';
  }

  @override
  String insightAtypicalExpenseDesc(String item, String amount, int times, String average) {
    return '$item de $amount fue cerca de $times× el promedio de $average de esta categoría este mes. Conviene revisarlo.';
  }

  @override
  String get insightAllGoodTitle => '¡Todo bajo control!';

  @override
  String get insightAllGoodDesc =>
      'Tu flujo de caja y presupuestos están dentro de lo planificado para este mes. ¡Sigue así!';

  @override
  String get errAuthGeneric => 'Error de autenticación.';

  @override
  String get errAuthGoogle => 'Error al iniciar sesión con Google.';

  @override
  String get errAuthGoogleToken => 'No se pudo obtener el token de Google.';

  @override
  String get errAuthInvalidLogin => 'Correo o contraseña inválidos.';

  @override
  String get errAuthAlreadyRegistered => 'Este correo ya está registrado.';

  @override
  String get errAuthWeakPassword => 'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get errAuthEmailNotConfirmed => 'Confirma tu correo antes de iniciar sesión.';

  @override
  String get errAuthSessionExpired => 'Sesión expirada. Inicia sesión de nuevo.';

  @override
  String get errNetwork => 'Sin conexión. Inténtalo de nuevo.';

  @override
  String get errDataGeneric => 'Ocurrió un error al procesar los datos. Inténtalo más tarde.';

  @override
  String get errDataDuplicate => 'Este registro ya existe o está en conflicto.';

  @override
  String get errDataMissingField => 'Por favor, completa todos los campos obligatorios.';

  @override
  String get errDataForeignKey => 'No se pudo completar la operación debido a una dependencia de datos.';

  @override
  String get errDataPermission => 'No tienes permiso para realizar esta operación.';

  @override
  String get errDataNotFound => 'No se encontró el registro solicitado.';

  @override
  String get errDataSessionExpired => 'Tu sesión expiró. Inicia sesión de nuevo.';

  @override
  String get errUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get notifTestChannelName => 'Pruebas y alertas del sistema';

  @override
  String get notifTestChannelDesc => 'Canal para prueba instantánea de notificaciones';

  @override
  String get notifTestTitle => 'Prueba — SaldoCerto';

  @override
  String get notifTestBody => '¡Tus notificaciones están activas y funcionando perfectamente!';

  @override
  String get notifBudgetChannelName => 'Alertas de presupuesto';

  @override
  String get notifBudgetChannelDesc => 'Avisa cuando una categoría supera el límite del mes';

  @override
  String notifBudgetTitle(String category) {
    return 'Presupuesto superado: $category';
  }

  @override
  String notifBudgetBody(String spent, String limit, String category) {
    return 'Gastaste $spent de $limit en $category este mes.';
  }

  @override
  String get notifBillsChannelName => 'Cuentas fijas';

  @override
  String get notifBillsChannelDesc => 'Recordatorios de vencimiento de cuentas fijas';

  @override
  String notifBillReminderTitle(String name) {
    return 'Recordatorio: $name';
  }

  @override
  String notifBillDueToday(int day) {
    return 'vence hoy (día $day)';
  }

  @override
  String notifBillDueInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vence en $days días (día $day)',
      one: 'vence en $days día (día $day)',
    );
    return '$_temp0';
  }

  @override
  String notifBillBody(String name, String advance, String amount) {
    return '$name $advance — $amount';
  }

  @override
  String get notifDailyChannelName => 'Recordatorio diario';

  @override
  String get notifDailyChannelDesc => 'Recordatorio diario para registrar gastos';

  @override
  String get notifDailyTitle => 'Resumen — SaldoCerto';

  @override
  String get notifDailyBody => '¿Qué tal dedicar 1 minuto a registrar tus gastos de hoy?';

  @override
  String get notifCardChannelName => 'Facturas de tarjeta';

  @override
  String get notifCardChannelDesc => 'Avisos antes de que las facturas cierren y venzan';

  @override
  String notifCardClosingTitle(String name) {
    return 'Factura por cerrar: $name';
  }

  @override
  String notifCardDueTitle(String name) {
    return 'Factura por vencer: $name';
  }

  @override
  String notifCardClosesToday(int day) {
    return 'Cierra hoy (día $day)';
  }

  @override
  String notifCardClosesInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Cierra en $days días (día $day)',
      one: 'Cierra en 1 día (día $day)',
    );
    return '$_temp0';
  }

  @override
  String notifCardDueToday(int day) {
    return 'Vence hoy (día $day)';
  }

  @override
  String notifCardDueInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence en $days días (día $day)',
      one: 'Vence en 1 día (día $day)',
    );
    return '$_temp0';
  }

  @override
  String get settingsCardReminder => 'Recordatorio de factura de tarjeta';

  @override
  String get settingsCardReminderDesc => 'Avisa antes de que la factura cierre y venza (usa la hora de recordatorio)';

  @override
  String get exportColDate => 'Fecha';

  @override
  String get exportColDescription => 'Descripción';

  @override
  String get exportColCategory => 'Categoría';

  @override
  String get exportColType => 'Tipo';

  @override
  String get exportColAmount => 'Monto';

  @override
  String get exportStatCount => 'Transacciones';

  @override
  String get exportCsvShareText => 'Transacciones — SaldoCerto';

  @override
  String get exportPdfShareText => 'Informe — SaldoCerto';

  @override
  String get onboardingCategoryHousing => 'Vivienda';

  @override
  String get onboardingCategoryFood => 'Alimentación';

  @override
  String get onboardingCategoryTransport => 'Transporte';

  @override
  String get onboardingCategoryHealth => 'Salud';

  @override
  String get onboardingCategoryLeisure => 'Ocio';

  @override
  String get onboardingCategoryBills => 'Cuentas';

  @override
  String get onboardingCategorySavings => 'Ahorro';

  @override
  String get onboarding503020Toggle => 'Usar el método 50/30/20';

  @override
  String get onboarding503020Desc =>
      'Divide tus ingresos en 50% necesidades, 30% deseos y 20% ahorro. Puedes activarlo/desactivarlo luego.';

  @override
  String get configMissingTitle => 'Configuración ausente.';

  @override
  String get configMissingBody =>
      'Verifica que el archivo .env exista en la raíz del proyecto con las variables SUPABASE_URL y SUPABASE_ANON_KEY.';

  @override
  String get commonRetry => 'Intentar de nuevo';

  @override
  String get currencyRealName => 'Real brasileño';

  @override
  String get currencyDollarName => 'Dólar estadounidense';

  @override
  String get currencyEuroName => 'Euro';

  @override
  String get currencyPoundName => 'Libra';

  @override
  String get offlineBannerTitle => 'Sin conexión — mostrando datos guardados';

  @override
  String offlineBannerPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios pendientes',
      one: '1 cambio pendiente',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerSyncing => 'Sincronizando…';

  @override
  String get helpReplayOne => 'Ver de nuevo';

  @override
  String get helpReplayOneScheduled => 'Tutorial reactivado — aparecerá la próxima vez que abras esa pantalla.';

  @override
  String get tutorialPageCalendarTitle => 'Calendario financiero';

  @override
  String get tutorialCalendarMonthTitle => 'Muévete entre meses';

  @override
  String get tutorialCalendarMonthDesc =>
      'Usa las flechas para cambiar de mes. Todo el calendario — los puntos de cada día y el resumen de abajo — se ajusta al mes seleccionado, para revisar el pasado o planear el futuro.';

  @override
  String get tutorialCalendarLegendTitle => 'Lee los puntos';

  @override
  String get tutorialCalendarLegendDesc =>
      'Cada día muestra hasta tres marcadores: verde para ingresos, rojo para gastos y naranja para cuentas fijas por vencer. Detecta de un vistazo los días con movimiento o pagos.';

  @override
  String get tutorialCalendarDayTitle => 'Detalle del día';

  @override
  String get tutorialCalendarDayDesc =>
      'Toca cualquier día para ver, abajo, las cuentas por vencer y las transacciones de esa fecha. Toca un elemento para editarlo al instante.';

  @override
  String get tutorialPageInsightsTitle => 'Asistente e Insights';

  @override
  String get tutorialInsightsBannerTitle => 'Tu asistente financiero';

  @override
  String get tutorialInsightsBannerDesc =>
      'Este panel analiza la actividad del mes y genera consejos automáticos, sin configurar nada. Cuanto más registres, más útiles serán las recomendaciones.';

  @override
  String get tutorialInsightsCardTitle => 'Análisis y alertas';

  @override
  String get tutorialInsightsCardDesc =>
      'Cada tarjeta es un insight. El color marca el tono: naranja es una alerta que requiere atención, verde es algo positivo y azul es información neutra. Úsalos para ajustar tus gastos antes de cerrar el mes.';

  @override
  String get tutorialInsightsMonthTitle => 'Analiza otro mes';

  @override
  String get tutorialInsightsMonthDesc =>
      'Cambia el mes arriba para recalcular todos los insights de ese período. Ideal para comparar tu evolución.';

  @override
  String get tutorialPageSearchTitle => 'Búsqueda avanzada';

  @override
  String get tutorialSearchFieldTitle => 'Busca por texto o importe';

  @override
  String get tutorialSearchFieldDesc =>
      'Escribe parte de una descripción o un importe para encontrar cualquier transacción, de cualquier mes. La búsqueda ignora acentos y mayúsculas.';

  @override
  String get tutorialSearchTypeTitle => 'Filtra por tipo';

  @override
  String get tutorialSearchTypeDesc =>
      'Toca Ingresos o Gastos para limitar los resultados a un solo tipo. Toca de nuevo para quitar el filtro.';

  @override
  String get tutorialSearchFiltersTitle => 'Combina filtros y edita';

  @override
  String get tutorialSearchFiltersDesc =>
      'Refina más por cartera y categoría — todos los filtros funcionan juntos (Y). Los resultados aparecen en esta lista; toca cualquiera para abrir y editar la transacción.';

  @override
  String get tutorialPageProfileTitle => 'Tu perfil';

  @override
  String get tutorialPageProfileP1 =>
      'Personaliza tu nombre y avatar — aparecen en el saludo de la pantalla de inicio.';

  @override
  String get tutorialPageProfileP2 =>
      'El ingreso mensual es la base de toda la app: define tu saldo disponible y el total que puedes repartir entre los presupuestos.';

  @override
  String get tutorialPageProfileP3 => 'Toca Guardar cambios para aplicar. Puedes ajustar tu ingreso cuando cambie.';

  @override
  String get settingsRemoveAds => 'Quitar anuncios';

  @override
  String get settingsRemoveAdsDesc => 'Compra única para quitar los anuncios';

  @override
  String get settingsRemoveAdsOwnedDesc => 'Activo — ¡gracias por el apoyo!';

  @override
  String get removeAdsTitle => 'Quitar anuncios';

  @override
  String get removeAdsSubtitle => 'Apoya la app y úsala sin anuncios.';

  @override
  String get removeAdsBenefit1 => 'Sin banners de anuncios en la app';

  @override
  String get removeAdsBenefit2 => 'Compra única — sin suscripción';

  @override
  String get removeAdsBenefit3 => 'Ayuda a mantener la app en marcha';

  @override
  String removeAdsBuy(String price) {
    return 'Quitar por $price';
  }

  @override
  String get removeAdsBuyGeneric => 'Quitar anuncios';

  @override
  String get removeAdsAlreadyOwned => 'Ya quitaste los anuncios. ¡Gracias! 💚';

  @override
  String get removeAdsUnavailable => 'Tienda no disponible ahora. Inténtalo más tarde.';

  @override
  String get removeAdsSuccess => 'Anuncios eliminados. ¡Gracias por el apoyo!';

  @override
  String get proSuccess => '¡Bienvenido a Pro! Sin anuncios y con las novedades. 💛';

  @override
  String get removeAdsError => 'No se pudo completar la compra.';

  @override
  String proBuy(String price) {
    return 'Pro por $price';
  }

  @override
  String get proSubtitle => 'Sin anuncios + nuevas funciones próximamente';

  @override
  String get proOwned => 'Tienes Pro. ¡Gracias! 💚';

  @override
  String get settingsPlans => 'Versiones de la app';

  @override
  String get settingsPlansDesc => 'Gratis, Sin anuncios o Pro';

  @override
  String get plansTitle => 'Elige tu plan';

  @override
  String get plansSubtitle => 'Compra única — sin suscripción. Restaura cuando quieras.';

  @override
  String get planFreeTitle => 'Gratis';

  @override
  String get planFreePrice => '\$ 0';

  @override
  String get planFreeDesc => 'Todo lo esencial, con anuncios.';

  @override
  String get planNoAdsTitle => 'Sin anuncios';

  @override
  String get planNoAdsDesc => 'Todo lo de Gratis, sin los anuncios.';

  @override
  String get planProTitle => 'Pro';

  @override
  String get planProDesc => 'Sin anuncios y nuevas funciones próximamente.';

  @override
  String get planCurrent => 'Tu plan actual';

  @override
  String get planChoose => 'Elegir';

  @override
  String get plansRecommended => 'Recomendado';

  @override
  String get plansReassurance => 'Compra única · Sin suscripción · Restaura cuando quieras';

  @override
  String get premiumTitle => 'Hazte Premium';

  @override
  String get premiumSubtitle => 'Desbloquea todo lo que se acumula con el tiempo — sin anuncios, sin pedir tu banco.';

  @override
  String get premiumAlready => 'Ya eres Premium. ¡Gracias! 💚';

  @override
  String get premiumPriceLabel => 'pago único';

  @override
  String get premiumPixTitle => 'Pagar con Pix';

  @override
  String get premiumPixHint => 'Copia el código y pégalo en la app de tu banco (Pix copia y pega).';

  @override
  String get premiumCopyCode => 'Copiar código Pix';

  @override
  String get premiumCopied => '¡Código Pix copiado!';

  @override
  String get premiumStripeButton => 'Pagar con tarjeta (Stripe)';

  @override
  String get premiumManualNote => 'Tras el pago, tu acceso Premium se activa en hasta 24h.';

  @override
  String get premiumFeatureReports => 'Informes anuales e historial completo';

  @override
  String get premiumFeatureGoals => 'Metas y reservas ilimitadas';

  @override
  String get premiumFeatureCategories => 'Categorías ilimitadas';

  @override
  String get premiumFeatureExport => 'Exporta tus datos (CSV/PDF)';

  @override
  String get planFreeFeature1 => 'Todas las funciones esenciales';

  @override
  String get planFreeFeature2 => 'Muestra anuncios';

  @override
  String get planNoAdsFeature1 => 'Todo lo del plan Gratis';

  @override
  String get planNoAdsFeature2 => 'Navega sin ningún anuncio';

  @override
  String get planProFeature1 => 'Todo, sin anuncios';

  @override
  String get planProFeature2 => 'Nuevas funciones Pro en el futuro — sin pagar de nuevo';

  @override
  String get planProFeature3 => 'Apoya el desarrollo de la app 💚';

  @override
  String get planProFeatureColor => '🎨 Color de la app personalizado';

  @override
  String get plansComingSoonTitle => 'Próximamente en Pro 🚀';

  @override
  String get plansComingSoon1 => '📊 Informes avanzados';

  @override
  String get plansComingSoon2 => '📄 Exportación avanzada (PDF/Excel)';

  @override
  String get plansComingSoon3 => '📥 Importar extracto (CSV/OFX)';

  @override
  String get plansFaqTitle => 'Preguntas frecuentes';

  @override
  String get plansFaqQ1 => '¿Es un pago único?';

  @override
  String get plansFaqA1 => 'Sí. Pagas una vez y es tuyo para siempre — sin suscripción.';

  @override
  String get plansFaqQ2 => '¿Lo pierdo si cambio de teléfono?';

  @override
  String get plansFaqA2 => 'No. Solo inicia sesión con la misma cuenta de Google y tu plan vuelve.';

  @override
  String get plansFaqQ3 => '¿Puedo probar antes?';

  @override
  String get plansFaqA3 => 'La app es gratis. El plan solo quita los anuncios y desbloquea los extras.';

  @override
  String get plansLaunchOffer => '🔥 Oferta de lanzamiento';

  @override
  String get dashboardRemoveAdsTitle => '¿Cansado de los anuncios?';

  @override
  String get dashboardRemoveAdsCta => 'Ver planes';

  @override
  String get settingsAccentColor => 'Color de acento';

  @override
  String get settingsAccentColorDesc => 'Personaliza el color de la app';

  @override
  String get settingsProBadge => 'Pro';

  @override
  String get gettingStartedTitle => 'Primeros pasos';

  @override
  String gettingStartedProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get gettingStartedDismiss => 'Descartar';

  @override
  String get gettingStartedTxTitle => 'Registra tu primera transacción';

  @override
  String get gettingStartedBudgetTitle => 'Crear un presupuesto';

  @override
  String get gettingStartedRecurringTitle => 'Agregar una cuenta recurrente';

  @override
  String get gettingStartedGoalTitle => 'Crear una meta';

  @override
  String get drawerAssistant => 'Asistente';

  @override
  String get assistantTitle => 'Pregúntale a SaldoCerto';

  @override
  String get assistantInputHint => 'Pregunta sobre tus finanzas…';

  @override
  String get assistantSendTooltip => 'Enviar';

  @override
  String get assistantDraftTitle => 'Nuevo movimiento';

  @override
  String get assistantDraftDone => '¡Agregado!';

  @override
  String get assistantDraftCancelled => 'Cancelado';

  @override
  String get assistantDraftDescription => 'Descripción';

  @override
  String get assistantDraftCategory => 'Categoría';

  @override
  String get assistantDraftAccount => 'Cuenta';

  @override
  String get assistantDraftDate => 'Fecha';

  @override
  String get assistantDraftNoCategory => 'Sin categoría';

  @override
  String get assistantDraftExpense => 'Gasto';

  @override
  String get assistantDraftIncome => 'Ingreso';

  @override
  String get assistantDraftConfirm => 'Confirmar';

  @override
  String get assistantDraftEdit => 'Editar';

  @override
  String get assistantDraftCancel => 'Cancelar';

  @override
  String get assistantDraftError => 'No pude agregarlo ahora. Inténtalo de nuevo.';

  @override
  String get assistantThinking => 'Pensando…';

  @override
  String get assistantError => 'No pude responder ahora. Inténtalo de nuevo.';

  @override
  String get assistantEmptyTitle => 'Pregúntale a SaldoCerto';

  @override
  String get assistantEmptyBody => 'Pregunta sobre tus gastos y saldo. Por ejemplo:';

  @override
  String get assistantExample1 => '¿Cuánto gasté en el supermercado este mes?';

  @override
  String get assistantExample2 => '¿Cuál es mi saldo?';

  @override
  String get assistantExample3 => '¿A este ritmo, cerraré el mes en rojo?';

  @override
  String get assistantHistory => 'Historial';

  @override
  String get assistantNewChat => 'Nueva conversación';

  @override
  String get assistantHistoryEmpty => 'Aún no hay conversaciones guardadas.';

  @override
  String get assistantDeleteChat => 'Borrar conversación';

  @override
  String get assistantDeleteChatConfirm => '¿Borrar esta conversación? No se puede deshacer.';

  @override
  String get assistantSuggestions => 'Recomendaciones';

  @override
  String get assistantSuggestBalance => '¿Cuál es mi saldo este mes?';

  @override
  String get assistantSuggestTop => '¿Cuáles fueron mis mayores gastos?';

  @override
  String get assistantSuggestForecast => '¿A este ritmo, cerraré el mes en rojo?';

  @override
  String assistantSuggestCategory(String category) {
    return '¿Cuánto gasté en $category este mes?';
  }

  @override
  String get assistantCopy => 'Copiar respuesta';

  @override
  String get assistantCopied => 'Copiado';

  @override
  String get assistantRegenerate => 'Rehacer';

  @override
  String get assistantSearch => 'Buscar conversaciones';

  @override
  String get assistantLike => 'Útil';

  @override
  String get assistantDislike => 'No útil';

  @override
  String get assistantRename => 'Renombrar';

  @override
  String get assistantRenameHint => 'Nombre de la conversación';

  @override
  String get assistantSuggestCompare => '¿Cómo se compara este mes con el anterior?';

  @override
  String assistantSuggestListCategory(String category) {
    return 'Lista mis compras de $category';
  }

  @override
  String get assistantSuggestLeftover => '¿Cuánto sobró para el resto del mes?';

  @override
  String get assistantSuggestBiggest => '¿Cuál fue mi mayor gasto este mes?';

  @override
  String get assistantSuggestForecastMonth => '¿Cuál es la previsión para el fin de mes?';

  @override
  String get assistantSuggestDiff => '¿Cuál es la diferencia entre este mes y el anterior?';

  @override
  String get assistantSuggestRemaining => '¿Cuánto me queda para gastar?';

  @override
  String get assistantSuggestTop5 => 'Muéstrame mis 5 mayores gastos';

  @override
  String get assistantSuggestPace => 'A este ritmo, ¿cómo cierro el mes?';

  @override
  String get assistantSuggestCompareSpend => 'Compara mis gastos con el mes pasado';

  @override
  String get assistantSuggestBalanceLeft => '¿Cuánto me queda este mes?';

  @override
  String get assistantSuggestTopCategories => '¿Qué categorías tuvieron los mayores gastos?';

  @override
  String get assistantSuggestNegative => '¿Terminaré el mes en rojo?';

  @override
  String get reportProblem => 'Reportar un problema';

  @override
  String get reportSend => 'Reportar';

  @override
  String get reportCrashPrompt => 'La app se cerró inesperadamente la última vez.';

  @override
  String get reportThanks => 'Abriendo el correo para enviar el reporte…';

  @override
  String get companySwitchTooltip => 'Cambiar Personal / Empresa';

  @override
  String get companyPersonal => 'Personal';

  @override
  String get companyNew => 'Nueva empresa';

  @override
  String get companyNameLabel => 'Nombre de la empresa';

  @override
  String get companyCnpjLabel => 'CNPJ (opcional)';

  @override
  String get companyTaxRegimeLabel => 'Régimen tributario';

  @override
  String get companyRegimeNone => 'Prefiero no indicar';

  @override
  String get companyRegimeMei => 'MEI';

  @override
  String get companyRegimeSimples => 'Simples Nacional';

  @override
  String get companyCreate => 'Crear empresa';

  @override
  String get companyFallbackTitle => 'Empresa';

  @override
  String get companyTabHome => 'Inicio';

  @override
  String get companyTabEntries => 'Movimientos';

  @override
  String get companyTabPayablesFull => 'Por pagar/cobrar';

  @override
  String get companyTabPayables => 'Por pagar';

  @override
  String get companyTabManage => 'Gestión';

  @override
  String get companyTabCalendar => 'Calendario';

  @override
  String get companyAssistant => 'Asistente';

  @override
  String get companyNoneTitle => 'Aún no hay empresa';

  @override
  String get companyNoneBody => 'Crea tu primera empresa para empezar a controlar el flujo de caja.';

  @override
  String get companyNoEntries => 'Sin movimientos este mes.';

  @override
  String get companyNothingPending => 'Nada pendiente. 🎉';

  @override
  String companyDueOn(String date) {
    return 'Vence el $date';
  }

  @override
  String get companyNoDueDate => 'Sin vencimiento';

  @override
  String get companyMarkReceived => 'Cobrado';

  @override
  String get companyMarkPaid => 'Pagado';

  @override
  String get companyEntryNew => 'Nuevo movimiento';

  @override
  String get companyOut => 'Salida';

  @override
  String get companyIn => 'Entrada';

  @override
  String get companyAmount => 'Importe';

  @override
  String get companyDescription => 'Descripción';

  @override
  String get companyIsPayable => 'Es una cuenta por pagar/cobrar (pendiente)';

  @override
  String get companySetDueDate => 'Definir vencimiento';

  @override
  String get companySave => 'Guardar';

  @override
  String get companyCashFlowTitle => 'Flujo de caja del mes';

  @override
  String get companyInflows => 'Entradas';

  @override
  String get companyOutflows => 'Salidas';

  @override
  String get companyOperatingBalance => 'Saldo operativo';

  @override
  String get companyMonthResult => 'Resultado del mes';

  @override
  String get companyMargin => 'Margen';

  @override
  String get companyPayablesTitle => 'Por pagar/cobrar';

  @override
  String get companyNoPending => 'Sin movimientos pendientes.';

  @override
  String get companyToPay => 'Por pagar';

  @override
  String get companyToReceive => 'Por cobrar';

  @override
  String companyBillingTitle(String regime) {
    return 'Facturación e impuestos · $regime';
  }

  @override
  String get companyMonthRevenue => 'Ingresos del mes';

  @override
  String companyAnnualProjection(String annualized, String ceiling) {
    return 'Proyección anual $annualized de $ceiling';
  }

  @override
  String get companyTaxReserve => 'Reserva de impuestos (estimada)';

  @override
  String get companyEstimateDisclaimer => 'Estimación aproximada — no es un cálculo oficial.';

  @override
  String companyCeilingWarning(String pct) {
    return 'Proyección anual al $pct% del techo del régimen.';
  }

  @override
  String companyCeilingExceeded(String pct) {
    return 'Proyección anual por encima del techo del régimen ($pct%).';
  }

  @override
  String get companyMembersTitle => 'Miembros';

  @override
  String get companyRoleOwner => 'Dueño';

  @override
  String get companyRoleAdmin => 'Administrador';

  @override
  String get companyRoleMember => 'Colaborador';

  @override
  String get companyRoleFinanceiro => 'Finanzas';

  @override
  String get companyRoleGestor => 'Gestor';

  @override
  String get companyMemberEditTitle => 'Editar miembro';

  @override
  String get companyMemberRoleLabel => 'Rol';

  @override
  String get companyMemberManagerLabel => 'Aprobador';

  @override
  String get companyMemberManagerNone => 'Dueño o administrador';

  @override
  String get companyMemberCostCenterLabel => 'Centro de costo';

  @override
  String get companyMemberApprovalLimitLabel => 'Límite de aprobación';

  @override
  String get companyMemberApprovalLimitHint => 'Vacío = sin límite';

  @override
  String get companyMemberSaved => 'Miembro actualizado';

  @override
  String get companyCostCentersTitle => 'Centros de costo';

  @override
  String get companyCostCenterNew => 'Nuevo centro de costo';

  @override
  String get companyCostCenterEdit => 'Editar centro de costo';

  @override
  String get companyCostCenterNameLabel => 'Nombre';

  @override
  String get companyCostCenterCodeLabel => 'Código (opcional)';

  @override
  String get companyCostCenterKindLabel => 'Tipo';

  @override
  String get companyCostCenterKindDepartment => 'Departamento';

  @override
  String get companyCostCenterKindProject => 'Proyecto';

  @override
  String get companyCostCenterBudgetLabel => 'Presupuesto mensual (opcional)';

  @override
  String get companyCostCenterActiveLabel => 'Activo';

  @override
  String get companyCostCenterInactive => 'Inactivo';

  @override
  String get companyCostCenterEmpty => 'Aún no hay centros de costo';

  @override
  String get companyCostCenterDeleteConfirm =>
      '¿Eliminar este centro de costo? Los registros existentes quedarán sin asignación.';

  @override
  String get companyCostCenterNone => 'Sin centro de costo';

  @override
  String get companyCostCenterRequired => 'Elige un centro de costo';

  @override
  String get companyAccessModeTitle => 'Jerarquía y aprobación';

  @override
  String get companyAccessModeFlat => 'Todos ven todo';

  @override
  String get companyAccessModeFlatDesc => 'Cualquier miembro lee y registra en toda la empresa.';

  @override
  String get companyAccessModeHierarchy => 'Por rol y jefatura';

  @override
  String get companyAccessModeHierarchyDesc =>
      'El colaborador solo ve lo que registró, y los gastos pasan por aprobación.';

  @override
  String get companyRequireCostCenterLabel => 'Exigir centro de costo';

  @override
  String get companyRequireCostCenterDesc => 'Ningún registro puede guardarse sin asignación.';

  @override
  String get companyApprovalsTitle => 'Aprobaciones';

  @override
  String get companyApprovalsEmpty => 'Nada esperando tu aprobación';

  @override
  String get companyApprovalApprove => 'Aprobar';

  @override
  String get companyApprovalReject => 'Rechazar';

  @override
  String get companyApprovalMarkPaid => 'Marcar como pagado';

  @override
  String get companyApprovalSubmit => 'Enviar a aprobación';

  @override
  String get companyApprovalRejectTitle => 'Rechazar gasto';

  @override
  String get companyApprovalRejectReasonLabel => 'Motivo del rechazo';

  @override
  String get companyApprovalApproved => 'Gasto aprobado';

  @override
  String get companyApprovalRejected => 'Gasto rechazado';

  @override
  String get companyApprovalPaid => 'Gasto marcado como pagado';

  @override
  String get companyApprovalSubmitted => 'Enviado a aprobación';

  @override
  String get companyApprovalStatusDraft => 'Borrador';

  @override
  String get companyApprovalStatusSubmitted => 'En aprobación';

  @override
  String get companyApprovalStatusApproved => 'Aprobado';

  @override
  String get companyApprovalStatusRejected => 'Rechazado';

  @override
  String get companyApprovalStatusPaid => 'Pagado';

  @override
  String get companyApprovalHistoryTitle => 'Historial';

  @override
  String get companyMyExpensesTitle => 'Mis gastos';

  @override
  String get companyMyExpensesEmpty => 'No tienes gastos en aprobación';

  @override
  String get companyYou => '(tú)';

  @override
  String get companyGenerateInvite => 'Generar invitación';

  @override
  String get companyInviteCodeTitle => 'Código de invitación';

  @override
  String get companyInviteCodeHint => 'Comparte este código. Caduca en 7 días.';

  @override
  String get companyCopyCode => 'Copiar código';

  @override
  String get companyCodeCopied => 'Código copiado.';

  @override
  String get companyLeave => 'Salir de la empresa';

  @override
  String get companyLeaveConfirm => '¿Salir de esta empresa? Perderás el acceso a sus datos.';

  @override
  String get companyJoinByCode => 'Unirse con código';

  @override
  String get companyJoinTitle => 'Unirse a una empresa';

  @override
  String get companyJoinCodeLabel => 'Código de invitación';

  @override
  String get companyJoin => 'Unirse';

  @override
  String get companyJoined => 'Te uniste a la empresa.';

  @override
  String get companyInviteInvalid => 'Invitación inválida o caducada.';

  @override
  String get companyCategories => 'Categorías';

  @override
  String get companyNewCategory => 'Nueva categoría';

  @override
  String get companyCategoryName => 'Nombre de la categoría';

  @override
  String get companyNoCategories => 'Aún no hay categorías.';

  @override
  String get companyNoCategory => 'Sin categoría';

  @override
  String get companyCategoryLabel => 'Categoría (opcional)';

  @override
  String get companyDelete => 'Eliminar';

  @override
  String get companyEditEntry => 'Editar movimiento';

  @override
  String get companyOverduePayable => 'Vencidas por pagar';

  @override
  String get companyOverdueReceivable => 'Vencidas por cobrar';

  @override
  String get companyDeleteEntry => '¿Eliminar este movimiento? No se puede deshacer.';

  @override
  String get companyEntryDeleted => 'Movimiento eliminado.';

  @override
  String get companyInviteByEmail => 'Invitar por correo';

  @override
  String get companyInviteEmailLabel => 'Correo del invitado';

  @override
  String get companyInviteSent => 'Invitación enviada por correo.';

  @override
  String get companyRecurring => 'Recurrentes';

  @override
  String get companyReports => 'Informes';

  @override
  String get companyMembers => 'Miembros';

  @override
  String get companySettings => 'Configuración de la empresa';

  @override
  String get companySwitchCompany => 'Cambiar de empresa';

  @override
  String get companyComingSoon => 'Próximamente';

  @override
  String get companySettingsSaved => 'Empresa actualizada.';

  @override
  String get companyOnlyOwnerEdit => 'Solo el propietario o un administrador puede editar los datos de la empresa.';

  @override
  String get companyRecurringNew => 'Nuevo recurrente';

  @override
  String get companyRecurringNameLabel => 'Nombre';

  @override
  String get companyRecurringEmpty => 'Aún no hay cuentas recurrentes.';

  @override
  String get companyRecurringDueDay => 'Día de vencimiento';

  @override
  String get companyRecurringGenerate => 'Generar movimientos del mes';

  @override
  String get companyRecurringNothing => 'Nada que generar este mes.';

  @override
  String get companyRecurringGeneratedOk => 'Movimientos del mes generados.';

  @override
  String get companyDreTitle => 'Estado de resultados (gerencial)';

  @override
  String get companyDreGrossRevenue => 'Ingresos brutos';

  @override
  String get companyDreExpenses => 'Gastos';

  @override
  String get companyDreResult => 'Resultado';

  @override
  String get companyDreEmpty => 'Sin movimientos este mes.';

  @override
  String get companyDreTaxNote => 'Impuestos no deducidos — ver la estimación en el panel de la empresa.';

  @override
  String get companyCnaeLabel => 'CNAE (opcional)';

  @override
  String get companyEmailLabel => 'Correo de la empresa (opcional)';

  @override
  String get companyPhoneLabel => 'Teléfono (opcional)';

  @override
  String get companyLogoTitle => 'Logo de la empresa';

  @override
  String get companyLogoChange => 'Cambiar logo';

  @override
  String get companyLogoPresets => 'Iconos predefinidos';

  @override
  String get companyLogoUpload => 'Subir una foto';

  @override
  String get companyLogoHint => 'JPG, PNG o WebP, hasta 5 MB. La imagen se reduce antes de subirla.';

  @override
  String get companyLogoRemove => 'Quitar logo';

  @override
  String get companyLogoSaved => 'Logo actualizado.';

  @override
  String get companyLogoTooLarge => 'La imagen supera 5 MB. Elige una más pequeña.';

  @override
  String get companyMonthlyDas => 'DAS mensual (estimación)';

  @override
  String get companyPaymentMethod => 'Forma de pago';

  @override
  String get companyPaymentNone => 'Sin especificar';

  @override
  String get companyProLabore => 'Pro-labore';

  @override
  String get companyProLaboreIncluded => 'Pro-labore (incluido)';

  @override
  String get companyEditCategory => 'Editar categoría';

  @override
  String get companyCategoryLimitField => 'Límite mensual (opcional)';

  @override
  String companyCategoryLimit(String value) {
    return 'Límite: $value';
  }

  @override
  String get companyCashFlowProjectionTitle => 'Flujo de caja proyectado';

  @override
  String get companyCashFlowOverdue => 'Vencidos';

  @override
  String get companyCashFlowNext7 => 'Próximos 7 días';

  @override
  String get companyCashFlowNext30 => '8 a 30 días';

  @override
  String get companyCashFlowLater => 'Después de 30 días';

  @override
  String get companyCashFlowNoDate => 'Sin vencimiento';

  @override
  String get companyCashFlowNet => 'Saldo proyectado';

  @override
  String get companyCashFlowNote => 'Estimación basada en los apuntes pendientes.';

  @override
  String get companyAssistantHint => 'Pregunta sobre la empresa…';

  @override
  String get companyAssistantError => 'No pude responder ahora. Inténtalo de nuevo.';

  @override
  String get companyAssistantEmpty => 'Pregunta sobre la caja, las cuentas y los gastos de la empresa.';

  @override
  String get companyAssistantQ1 => '¿Cuál es el resultado del mes?';

  @override
  String get companyAssistantQ2 => '¿Cuánto tengo por pagar?';

  @override
  String get companyAssistantQ3 => '¿Cuánto tengo por cobrar?';

  @override
  String get companyAssistantQ4 => '¿Cuáles son mis mayores gastos?';

  @override
  String get companyArchive => 'Archivar empresa';

  @override
  String get companyDangerZone => 'Zona de peligro';

  @override
  String get companyArchiveConfirmTitle => '¿Archivar empresa?';

  @override
  String get companyArchiveConfirmBody =>
      'La empresa desaparecerá de la lista de todos los participantes. Los datos se conservan, pero se cierra el acceso.';

  @override
  String companyArchiveTypeName(String name) {
    return 'Escribe \"$name\" para confirmar';
  }

  @override
  String get companyArchived => 'Empresa archivada.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get drawerSectionTools => 'Herramientas';

  @override
  String get drawerCalculators => 'Calculadoras';

  @override
  String get calcTitle => 'Calculadoras';

  @override
  String get calcTabShelf => 'Mercado';

  @override
  String get calcTabFuel => 'Combustible';

  @override
  String get calcDimensionMass => 'Peso';

  @override
  String get calcDimensionVolume => 'Volumen';

  @override
  String get calcDimensionCount => 'Unidades';

  @override
  String get calcProductA => 'Producto A';

  @override
  String get calcProductB => 'Producto B';

  @override
  String get calcPrice => 'Precio';

  @override
  String get calcQuantity => 'Cantidad';

  @override
  String get calcUnitGram => 'g';

  @override
  String get calcUnitKilogram => 'kg';

  @override
  String get calcUnitMilliliter => 'ml';

  @override
  String get calcUnitLiter => 'L';

  @override
  String get calcUnitCount => 'ud';

  @override
  String get calcPer100g => 'por 100 g';

  @override
  String get calcPerKg => 'por kg';

  @override
  String get calcPer100ml => 'por 100 ml';

  @override
  String get calcPerLiter => 'por litro';

  @override
  String get calcPerUnit => 'por unidad';

  @override
  String get calcShelfIdle => 'Ingresa precio y cantidad de ambos productos para comparar.';

  @override
  String calcShelfWinner(String product, String percent, String reference) {
    return '$product sale $percent más barato $reference';
  }

  @override
  String calcShelfTie(String reference) {
    return 'Empate: ambos cuestan lo mismo $reference';
  }

  @override
  String calcShelfSaved(String amount, String quantity) {
    return 'Ahorras $amount en el paquete de $quantity';
  }

  @override
  String get calcErrorInvalidNumber => 'Número inválido';

  @override
  String get calcErrorNonPositive => 'Ingresa un valor mayor que cero';

  @override
  String get calcErrorIncompatibleUnits => 'Unidades incompatibles';

  @override
  String get calcInvalidHint => 'Corrige el campo resaltado para ver el resultado.';

  @override
  String get calcHowTitle => '¿Cómo se calcula?';

  @override
  String get calcShelfHowBody =>
      'Dividimos el precio de cada producto por su cantidad y comparamos el costo en la misma medida (por 100 g, kg, 100 ml, litro o unidad). El porcentaje muestra cuánto menos cuesta el más barato que el más caro.';

  @override
  String get calcFuelModeEthanol => 'Etanol × Gasolina';

  @override
  String get calcFuelModeGrades => 'Común × Aditivada';

  @override
  String get calcEthanolPrice => 'Etanol (litro)';

  @override
  String get calcGasolinePrice => 'Gasolina (litro)';

  @override
  String get calcUseMyCar => 'Usar el consumo de mi auto';

  @override
  String get calcUseMyCarHint => 'Más preciso que la regla del 70%';

  @override
  String get calcEthanolKmPerLiter => 'Etanol (km/l)';

  @override
  String get calcGasolineKmPerLiter => 'Gasolina (km/l)';

  @override
  String get calcFuelIdle => 'Ingresa los precios por litro para comparar.';

  @override
  String get calcFuelGoEthanol => 'Carga etanol';

  @override
  String get calcFuelGoGasoline => 'Carga gasolina';

  @override
  String get calcFuelEither => 'Da igual';

  @override
  String calcFuelSavings(String percent) {
    return '$percent más barato por km recorrido';
  }

  @override
  String calcFuelEitherBody(String percent) {
    return 'La diferencia por km recorrido es de solo $percent.';
  }

  @override
  String calcFuelRatio(String ratio, String threshold) {
    return 'El etanol cuesta $ratio de la gasolina (límite: $threshold)';
  }

  @override
  String calcFuelCostPerKm(String ethanol, String gasoline) {
    return 'Costo por km: etanol $ethanol · gasolina $gasoline';
  }

  @override
  String get calcFuelSwappedWarning => 'Revisa el consumo: el etanol suele rendir menos km/l que la gasolina.';

  @override
  String get calcFuelHowBody =>
      'Según la regla estándar, el etanol conviene cuando cuesta hasta el 70% de la gasolina, porque rinde cerca de un 30% menos por litro. Con el consumo de tu auto, el límite pasa a ser km/l del etanol ÷ km/l de la gasolina.';

  @override
  String get calcRegularPrice => 'Gasolina común (litro)';

  @override
  String get calcPremiumPrice => 'Gasolina aditivada (litro)';

  @override
  String get calcTankLiters => 'Tanque (litros)';

  @override
  String get calcTankHint => 'Opcional: para calcular el tanque lleno';

  @override
  String get calcGradesIdle => 'Ingresa el precio de la común y de la aditivada.';

  @override
  String calcGradesPremiumMore(String percent) {
    return 'La aditivada cuesta $percent más';
  }

  @override
  String calcGradesPremiumLess(String percent) {
    return 'La aditivada está $percent más barata';
  }

  @override
  String get calcGradesTie => 'Mismo precio por litro';

  @override
  String calcGradesPerLiter(String amount) {
    return '$amount de diferencia por litro';
  }

  @override
  String calcGradesTank(String liters, String amount) {
    return 'Tanque de $liters L: $amount de diferencia';
  }

  @override
  String calcGradesTankTotals(String regular, String premium) {
    return 'Común $regular · Aditivada $premium';
  }

  @override
  String get calcGradesHowBody =>
      'Comparamos el precio por litro de ambas y multiplicamos la diferencia por la capacidad del tanque para mostrar cuánto más (o menos) pagas para llenarlo.';

  @override
  String get calcExportExpense => 'Registrar como gasto';

  @override
  String get calcExportShoppingList => 'Añadir a la lista de compras';

  @override
  String get calcExpenseShelf => 'Compra en el mercado';

  @override
  String calcExpenseFuel(String fuel) {
    return 'Carga de combustible ($fuel)';
  }

  @override
  String get calcFuelEthanol => 'etanol';

  @override
  String get calcFuelGasoline => 'gasolina';

  @override
  String get calcFuelRegular => 'gasolina común';

  @override
  String get calcFuelPremium => 'gasolina aditivada';

  @override
  String calcExpenseSaved(String description, String amount) {
    return '$description · ahorro de $amount';
  }
}
