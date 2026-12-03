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
  String get commonGotIt => 'Entendi';

  @override
  String get dashboardForecastTitle => 'Projeção do mês';

  @override
  String get dashboardForecastLeftoverLabel => 'Sobra prevista no fim do mês, neste ritmo';

  @override
  String get dashboardForecastShortfallLabel => 'Falta prevista no fim do mês, neste ritmo';

  @override
  String dashboardForecastFooter(int days, String spend) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias',
      one: 'Falta 1 dia',
      zero: 'Último dia do mês',
    );
    return '$_temp0 · gasto previsto $spend';
  }

  @override
  String get infoForecastTitle => 'Como é feita a projeção?';

  @override
  String get infoForecastBody =>
      'Pegamos o seu gasto variável até hoje, mantemos o mesmo ritmo até o fim do mês e somamos as contas fixas. É uma estimativa: segurando os gastos, sobra mais.';

  @override
  String get infoHintLabel => 'Ajuda';

  @override
  String get infoSpentTodayTitle => 'Gasto de hoje';

  @override
  String get infoSpentTodayBody =>
      'Soma só das despesas lançadas hoje. Serve para acompanhar o dia e não estourar o orçamento antes do fim do mês.';

  @override
  String get infoSpentWeekTitle => 'Gasto da semana';

  @override
  String get infoSpentWeekBody =>
      'Soma das despesas dos últimos dias desta semana. Útil para perceber semanas mais pesadas e ajustar o resto do mês.';

  @override
  String get infoBudgetsByCategoryTitle => 'O que é orçamento por categoria?';

  @override
  String get infoBudgetsByCategoryBody =>
      'É o limite de gasto que você define por categoria (Alimentação, Transporte…). A barra mostra quanto já usou. Ao passar de 100% aparece um aviso — mas você ainda pode gastar se precisar.';

  @override
  String get infoSpendingByCategoryTitle => 'Despesas por categoria';

  @override
  String get infoSpendingByCategoryBody =>
      'O gráfico mostra para onde foi seu dinheiro no mês: qual categoria pesou mais. Serve para enxergar rápido onde dá para cortar.';

  @override
  String get infoTrendTitle => 'Tendência dos últimos meses';

  @override
  String get infoTrendBody =>
      'Entradas e saídas dos últimos meses lado a lado. Ajuda a ver se você está economizando, gastando mais ou estável ao longo do tempo.';

  @override
  String get infoCreditCardsTitle => 'Fatura x limite do cartão';

  @override
  String get infoCreditCardsBody =>
      'Fatura é o quanto você já gastou no ciclo atual. Limite é o teto que o banco libera. A fatura pode estar baixa e ainda sobrar limite — são coisas diferentes.';

  @override
  String get infoTotalBudgetedTitle => 'O que é \'total orçado\'?';

  @override
  String get infoTotalBudgetedBody =>
      'Soma de todos os limites que você definiu para as categorias. Se for menor que sua renda, sobra dinheiro a distribuir; se for maior, seus orçamentos passam do que você ganha.';

  @override
  String get infoRecurringFixedTitle => 'O que são contas fixas?';

  @override
  String get infoRecurringFixedBody =>
      'Despesas que se repetem todo mês com valor conhecido (aluguel, internet, academia). Registrar como recorrentes garante que entrem no cálculo do saldo sem você precisar lançar toda vez.';

  @override
  String get infoRecurringIncomeTitle => 'Renda recorrente';

  @override
  String get infoRecurringIncomeBody =>
      'Entradas que se repetem todo mês (salário, bônus fixo, freela recorrente). Registrar todas dá uma visão real de quanto entra e melhora o cálculo do saldo.';

  @override
  String get infoMonthlyHistoryTitle => 'Histórico mensal';

  @override
  String get infoMonthlyHistoryBody =>
      'Lista dos seus meses com o total de cada um. Toque num mês para ver o detalhe. Serve para comparar períodos e enxergar tendências de longo prazo.';

  @override
  String get infoInsightsTitle => 'O que são insights?';

  @override
  String get infoInsightsBody =>
      'Análises automáticas do seu dinheiro: o app detecta padrões (categoria que disparou, renda que caiu, gasto fora do comum) e te avisa, para você decidir melhor.';

  @override
  String get infoBalanceTitle => 'O que é o saldo?';

  @override
  String get infoBalanceBody =>
      'É quanto ainda sobra para você gastar este mês. Começa na sua renda e vai diminuindo conforme você lança as contas fixas e os gastos. Se ficar vermelho, você gastou mais do que ganhou no mês.';

  @override
  String get info503020Title => 'O que é o método 50/30/20?';

  @override
  String get info503020Body =>
      'Uma regra simples para dividir a renda: 50% para Necessidades (aluguel, mercado, contas), 30% para Desejos (lazer, compras) e 20% para Poupança. As barras mostram quanto de cada parte você já usou em relação à meta.';

  @override
  String get infoUnbudgetedTitle => 'O que é \'livre para orçar\'?';

  @override
  String get infoUnbudgetedBody =>
      'É a parte do seu salário que você ainda não distribuiu em nenhuma categoria. O ideal é chegar perto de zero — cada real com um destino. Se ficar negativo, os limites que você definiu somam mais do que você ganha.';

  @override
  String get infoCategoryLimitTitle => 'O que é o limite mensal?';

  @override
  String get infoCategoryLimitBody =>
      'É o teto que você escolhe para gastar naquela categoria no mês (o \'orçamento\' dela). Pode deixar em branco se não quiser um teto. O app avisa quando você se aproxima ou passa desse valor.';

  @override
  String get infoRolloverTitle => 'O que é acúmulo (rollover)?';

  @override
  String get infoRolloverBody =>
      'Se você gastar menos que o limite num mês, a sobra passa para o mês seguinte e aumenta o limite disponível. Útil para gastos que variam, como presentes ou manutenção do carro.';

  @override
  String get infoEmergencyTitle => 'O que é a reserva de emergência?';

  @override
  String get infoEmergencyBody =>
      'É um dinheiro guardado só para imprevistos — perder a renda, uma emergência médica. A recomendação clássica é juntar de 3 a 6 meses dos seus gastos. O app mostra quantos meses você já tem guardado.';

  @override
  String get infoInvoiceTitle => 'Por que a compra entra nesta fatura?';

  @override
  String get infoInvoiceBody =>
      'No cartão de crédito o gasto não sai na hora: ele entra na fatura que está aberta. Se você compra depois do dia de fechamento, cai na fatura do mês seguinte — por isso o valor conta no mês em que a fatura fecha, não no dia da compra.';

  @override
  String get infoFixedBillsTitle => 'Contas fixas × Gastos';

  @override
  String get infoFixedBillsBody =>
      'Contas fixas são despesas que se repetem todo mês (aluguel, assinaturas). Gastos são as compras do dia a dia que você registra uma a uma. As duas, somadas, saem da sua renda para formar o saldo do mês.';

  @override
  String get infoSavingsRateTitle => 'O que é a taxa de poupança?';

  @override
  String get infoSavingsRateBody =>
      'É a porcentagem da sua renda que sobrou depois dos gastos no período. Quanto maior, melhor — uma meta saudável é guardar cerca de 20%.';

  @override
  String get infoTransferTitle => 'O que é uma transferência?';

  @override
  String get infoTransferBody =>
      'É mover dinheiro entre as suas próprias carteiras ou contas (ex.: da conta corrente para a poupança). Não é ganho nem gasto, então não altera o saldo do mês.';

  @override
  String get infoBucketPerCategoryTitle => 'Grupo no 50/30/20';

  @override
  String get infoBucketPerCategoryBody =>
      'Escolha se esta categoria é Necessidade, Desejo ou Poupança. É assim que o método sabe em qual dos três grupos somar os gastos dela.';

  @override
  String get budgetBucketSectionLabel => 'Grupo no método 50/30/20';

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
  String get commonUndo => 'Desfazer';

  @override
  String get quickAddSaveFavorite => 'Salvar como favorito';

  @override
  String get quickAddSaveFavoriteDesc => 'Aparece na faixa de lançamento rápido';

  @override
  String get quickAddFavorite => 'Favorito';

  @override
  String quickAddLogged(String label) {
    return 'Lançado: $label';
  }

  @override
  String get quickAddRemoveTitle => 'Remover favorito';

  @override
  String quickAddRemoveBody(String label) {
    return 'Remover o favorito \"$label\"?';
  }

  @override
  String get monthPickerTitle => 'Selecionar mês';

  @override
  String get monthPickerThisMonth => 'Este mês';

  @override
  String get quickActionAdd => 'Novo lançamento';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsPrivacySection => 'Privacidade';

  @override
  String get settingsPrivacyMode => 'Modo Privacidade';

  @override
  String get settingsPrivacyModeDesc => 'Oculta saldos e valores em todas as telas';

  @override
  String get settingsAppLock => 'Bloqueio do aplicativo';

  @override
  String get settingsAppLockDesc => 'Exige biometria ao abrir e ao voltar para o app';

  @override
  String get settingsAppLockUnavailable => 'Biometria indisponível neste dispositivo';

  @override
  String get biometricPromptTitle => 'Proteger seus dados?';

  @override
  String get biometricPromptMessage =>
      'Ative o bloqueio por biometria para exigir sua digital ou rosto sempre que abrir o SaldoCerto. Você pode mudar isso depois em Configurações › Privacidade.';

  @override
  String get biometricPromptEnable => 'Ativar bloqueio';

  @override
  String get biometricPromptNotNow => 'Agora não';

  @override
  String get biometricPromptEnabled => 'Bloqueio ativado. 🔒';

  @override
  String get lockScreenPrompt => 'Autentique-se para acessar o SaldoCerto';

  @override
  String get lockScreenUnlock => 'Desbloquear';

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
  String get settingsHelpSection => 'Ajuda';

  @override
  String get tutorialMenuTitle => 'Menu';

  @override
  String get tutorialMenuDesc => 'Toque aqui para abrir o menu com perfil, relatórios, configurações e mais.';

  @override
  String get tutorialHideBalanceTitle => 'Ocultar valores';

  @override
  String get tutorialHideBalanceDesc => 'Esconda seus saldos e valores com um toque, ideal em locais públicos.';

  @override
  String get tutorialTabDashboardTitle => 'Início';

  @override
  String get tutorialTabDashboardDesc => 'Seu resumo financeiro: saldo disponível, gastos e gráfico do mês.';

  @override
  String get tutorialTabTransactionsTitle => 'Lançamentos';

  @override
  String get tutorialTabTransactionsDesc => 'Veja e busque todas as suas receitas e despesas.';

  @override
  String get tutorialTabBudgetTitle => 'Orçamento';

  @override
  String get tutorialTabBudgetDesc => 'Organize seus gastos por categoria e acompanhe os limites.';

  @override
  String get tutorialTabBillsTitle => 'Contas Fixas';

  @override
  String get tutorialTabBillsDesc => 'Cadastre contas recorrentes e receba lembretes de vencimento.';

  @override
  String get tutorialAddTitle => 'Adicionar';

  @override
  String get tutorialAddDesc => 'Toque no + para registrar uma nova receita ou despesa rapidamente.';

  @override
  String get tutorialWelcomeTitle => 'Bem-vindo ao SaldoCerto!';

  @override
  String get tutorialWelcomeDesc =>
      'Vamos fazer um tour rápido pelas principais telas do app. Você pode pular quando quiser.';

  @override
  String get tutorialDoneTitle => 'Tudo pronto!';

  @override
  String get tutorialDoneDesc =>
      'Use esta barra para navegar entre Início, Lançamentos, Orçamento e Contas Fixas. Bom uso!';

  @override
  String get tutorialNext => 'Próximo';

  @override
  String get tutorialPrevious => 'Anterior';

  @override
  String get tutorialSkip => 'Pular';

  @override
  String get tutorialGotIt => 'Entendi';

  @override
  String get tutorialPageTransactionsTitle => 'Lançamentos';

  @override
  String get tutorialPageTransactionsP1 => 'Aqui ficam todas as suas receitas e despesas do mês.';

  @override
  String get tutorialPageTransactionsP2 => 'Toque no + para adicionar; deslize um item para editar ou excluir.';

  @override
  String get tutorialPageBudgetTitle => 'Orçamento por categoria';

  @override
  String get tutorialPageBudgetP1 => 'Crie categorias com cor, ícone e limite mensal.';

  @override
  String get tutorialPageBudgetP2 => 'Acompanhe quanto já gastou em cada uma e evite estourar o limite.';

  @override
  String get tutorialPageBillsTitle => 'Contas fixas';

  @override
  String get tutorialPageBillsP1 => 'Cadastre contas e receitas recorrentes com o dia de vencimento.';

  @override
  String get tutorialPageBillsP2 => 'Receba lembretes e mantenha o saldo do mês sempre em dia.';

  @override
  String get tutorialPageReportsTitle => 'Relatórios';

  @override
  String get tutorialPageReportsP1 => 'Veja a evolução de gastos e receitas ao longo dos meses.';

  @override
  String get tutorialPageReportsP2 => 'Compare períodos para entender para onde vai o seu dinheiro.';

  @override
  String get tutorialPageGoalsTitle => 'Metas de economia';

  @override
  String get tutorialPageGoalsP1 => 'Defina objetivos e um valor a guardar para cada um.';

  @override
  String get tutorialPageGoalsP2 => 'Acompanhe o progresso e a estimativa de quando vai alcançá-los.';

  @override
  String get tutorialPageWalletsTitle => 'Carteiras';

  @override
  String get tutorialPageWalletsP1 => 'Organize seu dinheiro por conta ou carteira.';

  @override
  String get tutorialPageWalletsP2 => 'Veja o saldo real de cada uma e o total consolidado.';

  @override
  String get helpTitle => 'Central de Ajuda';

  @override
  String get helpSubtitle => 'Tire suas dúvidas e aprenda a usar cada recurso do SaldoCerto.';

  @override
  String get helpAiTitle => 'Tire dúvidas com a IA';

  @override
  String get helpAiSubtitle => 'Pergunte como usar o app: onde fica algo, como fazer, o que é cada parte.';

  @override
  String get helpAiHint => 'Ex.: como exporto meus dados?';

  @override
  String get helpAiError => 'Não consegui responder agora. Tente de novo ou veja os guias abaixo.';

  @override
  String helpOpenScreen(String screen) {
    return 'Abrir $screen';
  }

  @override
  String get helpSearchHint => 'Buscar dúvidas e funções';

  @override
  String get helpFaqSection => 'Perguntas frequentes';

  @override
  String get helpGuideSection => 'Guia de funções';

  @override
  String get helpPageTutorialsSection => 'Tutoriais por página';

  @override
  String get helpReplayTutorial => 'Rever tutorial interativo';

  @override
  String helpNoResults(String query) {
    return 'Nada encontrado para \"$query\"';
  }

  @override
  String get helpFaqSalaryQ => 'Como defino meu salário?';

  @override
  String get helpFaqSalaryA =>
      'No primeiro acesso o app pede seu salário mensal. Depois, você pode alterá-lo a qualquer momento no menu, em Perfil. Ele é a base do seu saldo do mês.';

  @override
  String get helpFaqBalanceQ => 'O que é o \"saldo\"?';

  @override
  String get helpFaqBalanceA =>
      'É quanto ainda resta do seu salário no mês: pegamos o salário, somamos as receitas e subtraímos as despesas e contas do período. Ele aparece em destaque na tela Início.';

  @override
  String get helpFaqCategoriesQ => 'Como crio e organizo categorias?';

  @override
  String get helpFaqCategoriesA =>
      'Na aba Orçamento você cria categorias (ex.: Mercado, Transporte), escolhe cor e ícone e define um limite de gasto. O app mostra quanto já foi usado em cada uma.';

  @override
  String get helpFaqAddTxQ => 'Como registro uma receita ou despesa?';

  @override
  String get helpFaqAddTxA =>
      'Toque no botão + nas abas Início ou Lançamentos, escolha se é receita ou despesa, informe o valor, a categoria, a data e uma descrição. É possível editar ou excluir depois.';

  @override
  String get helpFaqRecurringQ => 'Como funcionam as contas fixas?';

  @override
  String get helpFaqRecurringA =>
      'Na aba Contas Fixas você cadastra gastos que se repetem todo mês (aluguel, assinaturas) com o dia de vencimento. O app pode lembrar você antes de cada vencimento.';

  @override
  String get helpFaqWalletsQ => 'O que são as carteiras/contas?';

  @override
  String get helpFaqWalletsA =>
      'Em Carteiras (no menu) você separa seu dinheiro por origem — conta corrente, dinheiro, poupança — e vincula cada lançamento a uma delas para acompanhar os saldos separadamente.';

  @override
  String get helpFaqGoalsQ => 'Como uso as metas de economia?';

  @override
  String get helpFaqGoalsA =>
      'Em Metas (no menu) você define um objetivo com valor e prazo, registra os aportes e acompanha uma barra de progresso com uma estimativa de quando vai alcançá-lo.';

  @override
  String get helpFaqNotificationsQ => 'Como ativo os lembretes?';

  @override
  String get helpFaqNotificationsA =>
      'Em Configurações você liga os lembretes de contas a vencer, o resumo diário e os alertas de estouro de orçamento, escolhendo os horários. É preciso permitir notificações no aparelho.';

  @override
  String get helpFaqPrivacyQ => 'Como escondo meus valores?';

  @override
  String get helpFaqPrivacyA =>
      'Toque no ícone de olho no topo da tela Início para ocultar todos os saldos e valores — útil em locais públicos. Toque de novo para mostrar.';

  @override
  String get helpFaqLanguageQ => 'Posso mudar o idioma e a moeda?';

  @override
  String get helpFaqLanguageA =>
      'Sim. Em Configurações você escolhe o idioma (português, inglês ou espanhol) e a moeda usada na exibição dos valores.';

  @override
  String get helpFaqReportsQ => 'Onde vejo relatórios e o calendário?';

  @override
  String get helpFaqReportsA =>
      'No menu você encontra Relatórios (gráficos por período e categoria), Calendário (lançamentos por dia) e Insights (dicas automáticas sobre seus gastos).';

  @override
  String get helpFaqSecurityQ => 'Meus dados estão seguros?';

  @override
  String get helpFaqSecurityA =>
      'Seus dados ficam na sua conta protegida e só você tem acesso a eles. Você pode alterar a senha ou excluir a conta e todos os dados a qualquer momento em Configurações.';

  @override
  String get helpGuideDashboardTitle => 'Início (painel)';

  @override
  String get helpGuideDashboardBody =>
      'Mostra o saldo disponível do mês, o total gasto e um gráfico dos gastos por categoria. Use as setas para trocar de mês e o ícone de olho para ocultar os valores.';

  @override
  String get helpGuideTransactionsTitle => 'Lançamentos';

  @override
  String get helpGuideTransactionsBody =>
      'Lista todas as suas receitas e despesas do mês. Toque em + para adicionar, use a busca para encontrar um lançamento e toque em um item para editar ou excluir.';

  @override
  String get helpGuideBudgetTitle => 'Orçamento e categorias';

  @override
  String get helpGuideBudgetBody =>
      'Crie categorias com cor, ícone e limite de gasto. Acompanhe quanto já foi usado em cada uma e receba um alerta quando um limite for ultrapassado.';

  @override
  String get helpGuideRecurringTitle => 'Contas fixas';

  @override
  String get helpGuideRecurringBody =>
      'Cadastre gastos que se repetem todo mês com o dia de vencimento. Ative os lembretes para ser avisado antes de cada conta vencer.';

  @override
  String get helpGuideWalletsTitle => 'Carteiras';

  @override
  String get helpGuideWalletsBody =>
      'Separe seu dinheiro por origem (conta, dinheiro, poupança). Vincule cada lançamento a uma carteira para acompanhar os saldos de forma independente.';

  @override
  String get helpGuideGoalsTitle => 'Metas de economia';

  @override
  String get helpGuideGoalsBody =>
      'Defina objetivos com valor e prazo, registre aportes e acompanhe o progresso com uma estimativa de quando você vai alcançar cada meta.';

  @override
  String get helpGuideReportsTitle => 'Relatórios, calendário e insights';

  @override
  String get helpGuideReportsBody =>
      'Analise seus gastos com gráficos por período e categoria, veja os lançamentos dia a dia no calendário e receba dicas automáticas sobre seus hábitos financeiros.';

  @override
  String get helpGuideNotificationsTitle => 'Notificações';

  @override
  String get helpGuideNotificationsBody =>
      'Ligue lembretes de contas a vencer, resumo diário e alertas de estouro de orçamento em Configurações, escolhendo os horários de cada um.';

  @override
  String get helpGuidePrivacyTitle => 'Privacidade e segurança';

  @override
  String get helpGuidePrivacyBody =>
      'Oculte os valores com um toque no ícone de olho. Em Configurações você altera a senha ou exclui permanentemente a conta e todos os dados.';

  @override
  String get helpGuideSettingsTitle => 'Configurações e conta';

  @override
  String get helpGuideSettingsBody =>
      'Ajuste idioma, moeda, tema e notificações, reveja este tutorial e gerencie sua conta. O menu lateral dá acesso a todas as telas do app.';

  @override
  String get settingsAppearanceDesc => 'Tema claro, escuro ou do sistema';

  @override
  String get settingsNotificationsDesc => 'Lembretes de contas, resumo diário e alertas';

  @override
  String get settingsRegionTitle => 'Idioma e moeda';

  @override
  String get settingsRegionDesc => 'Idioma do app e moeda exibida';

  @override
  String get settingsPrivacySectionDesc => 'Oculte seus saldos e valores';

  @override
  String get settingsHelpDesc => 'Central de ajuda e tutorial';

  @override
  String get settingsAccountDesc => 'Senha e exclusão da conta';

  @override
  String get dataManagementTitle => 'Backup e restauração';

  @override
  String get dataManagementDesc => 'Exportar ou restaurar seus dados';

  @override
  String get dataExportTitle => 'Exportar dados';

  @override
  String get dataExportDesc => 'Salvar um backup (JSON) de tudo';

  @override
  String get dataExportCsvTitle => 'Exportar transações (CSV)';

  @override
  String get dataExportCsvDesc => 'Planilha das suas transações (Excel/Sheets)';

  @override
  String get dataExportCsvShareText => 'Minhas transações do SaldoCerto';

  @override
  String get dataCsvDate => 'Data';

  @override
  String get dataCsvDescription => 'Descrição';

  @override
  String get dataCsvCategory => 'Categoria';

  @override
  String get dataCsvAccount => 'Conta';

  @override
  String get dataCsvType => 'Tipo';

  @override
  String get dataCsvAmount => 'Valor';

  @override
  String get dataCsvTags => 'Etiquetas';

  @override
  String get dataCsvTypeIncome => 'Receita';

  @override
  String get dataCsvTypeExpense => 'Despesa';

  @override
  String get dataExportShareText => 'Backup do SaldoCerto';

  @override
  String get dataExportEmpty => 'Nada para exportar ainda.';

  @override
  String get dataImportTitle => 'Restaurar dados';

  @override
  String get dataImportDesc => 'Importar de um backup (colar o JSON)';

  @override
  String get dataImportPasteTitle => 'Restaurar backup';

  @override
  String get dataImportPasteWarning =>
      'Isto mescla os dados do backup na sua conta atual (por id). Precisa de conexão.';

  @override
  String get dataImportPasteHint => 'Cole aqui o conteúdo do arquivo de backup';

  @override
  String get dataImportRestore => 'Restaurar';

  @override
  String dataImportSuccess(int count) {
    return '$count itens restaurados.';
  }

  @override
  String get dataImportInvalid => 'Backup inválido. Verifique o conteúdo colado.';

  @override
  String get settingsPasswordGoogleTitle => 'Login pelo Google';

  @override
  String get settingsPasswordGoogleDesc => 'Você entrou com o Google — sua senha é gerenciada pela sua Conta Google.';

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
  String get authWelcomeBack => 'Bem-vindo de volta';

  @override
  String get authLoginSubtitle => 'Entre para organizar seu saldo.';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Senha';

  @override
  String get authPasswordRequired => 'Informe sua senha';

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authForgotPassword => 'Esqueci minha senha';

  @override
  String get authContinueWithGoogle => 'Continuar com Google';

  @override
  String get authNoAccountSignUp => 'Não tem conta? Cadastre-se';

  @override
  String get authEmailRequired => 'Informe seu e-mail';

  @override
  String get authEmailInvalid => 'E-mail inválido';

  @override
  String get authSignupTitle => 'Criar conta';

  @override
  String get authSignupSubtitle => 'Comece a organizar sua vida financeira.';

  @override
  String get authNameLabel => 'Nome';

  @override
  String get authNameRequired => 'Informe seu nome';

  @override
  String get authPasswordMinHelper => 'Mínimo de 6 caracteres';

  @override
  String get authPasswordMinLength => 'A senha deve ter no mínimo 6 caracteres';

  @override
  String get authConfirmPasswordLabel => 'Confirmar senha';

  @override
  String get authConfirmPasswordRequired => 'Confirme sua senha';

  @override
  String get authPasswordsDontMatch => 'As senhas não coincidem';

  @override
  String get authShowPassword => 'Mostrar senha';

  @override
  String get authHidePassword => 'Ocultar senha';

  @override
  String get authSignUp => 'Cadastrar';

  @override
  String get authAlreadyHaveAccount => 'Já tenho conta';

  @override
  String get authAccountCreatedConfirmEmail => 'Conta criada! Confirme seu e-mail para entrar.';

  @override
  String get authForgotPasswordTitle => 'Recuperar senha';

  @override
  String get authForgotPasswordSubtitle => 'Enviaremos um link para redefinir sua senha.';

  @override
  String get authSendLink => 'Enviar link';

  @override
  String get authResetLinkSent => 'Se o e-mail existir, enviamos um link de redefinição.';

  @override
  String get authUpdatePasswordTitle => 'Definir nova senha';

  @override
  String get authNewPasswordLabel => 'Nova senha';

  @override
  String get authSavePassword => 'Salvar senha';

  @override
  String get authPasswordUpdated => 'Senha atualizada.';

  @override
  String get homeTabDashboard => 'Início';

  @override
  String get homeTabTransactions => 'Lançamentos';

  @override
  String get homeTabBudget => 'Orçamento';

  @override
  String get homeTabBills => 'Contas Fixas';

  @override
  String homeGreeting(String name) {
    return 'Olá, $name 👋';
  }

  @override
  String get homeGreetingEmpty => 'Olá';

  @override
  String homeGreetingA11y(String name) {
    return 'Olá, $name';
  }

  @override
  String get homeFabAdd => 'Lançar';

  @override
  String get homeShowValues => 'Mostrar valores';

  @override
  String get homeHideValues => 'Ocultar valores';

  @override
  String get homeSearchTooltip => 'Busca avançada e filtros';

  @override
  String get homeNewCategory => 'Nova categoria';

  @override
  String get homeNewBill => 'Nova conta';

  @override
  String get drawerSectionAccount => 'Conta';

  @override
  String get drawerProfile => 'Perfil';

  @override
  String get drawerWallets => 'Carteiras';

  @override
  String get drawerSavingsGoals => 'Metas de economia';

  @override
  String get drawerSectionAnalysis => 'Análise';

  @override
  String get drawerReports => 'Relatórios';

  @override
  String get drawerCalendar => 'Calendário Financeiro';

  @override
  String get drawerInsights => 'Assistente & Insights';

  @override
  String get drawerSectionApp => 'App';

  @override
  String get drawerSearchHint => 'Buscar…';

  @override
  String get drawerNoResults => 'Nada encontrado no menu.';

  @override
  String get drawerDarkMode => 'Modo escuro';

  @override
  String get drawerExpand => 'Expandir menu';

  @override
  String get drawerCollapse => 'Recolher menu';

  @override
  String get drawerReportsOverview => 'Visão geral';

  @override
  String get drawerSettings => 'Configurações';

  @override
  String get drawerAbout => 'Sobre';

  @override
  String get drawerLogout => 'Sair';

  @override
  String get drawerLogoutTitle => 'Sair da conta?';

  @override
  String get drawerLogoutBody => 'Você precisará entrar novamente para acessar o app.';

  @override
  String drawerLogoutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações feitas sem internet ainda não foram enviadas. Se sair agora, elas serão perdidas.',
      one: '1 alteração feita sem internet ainda não foi enviada. Se sair agora, ela será perdida.',
    );
    return '$_temp0';
  }

  @override
  String get dashboardBalanceTitle => 'Saldo disponível';

  @override
  String get dashboardShowValues => 'Mostrar valores';

  @override
  String get dashboardHideValues => 'Ocultar valores';

  @override
  String get dashboardEditIncome => 'Editar renda';

  @override
  String get dashboardIncomeLabel => 'Entradas';

  @override
  String get dashboardFixedBills => 'Contas fixas';

  @override
  String get dashboardExpensesLabel => 'Gastos';

  @override
  String get dashboardVariableExpensesLabel => 'Gastos variáveis';

  @override
  String get dashboardSafeTitle => 'Saldo seguro hoje';

  @override
  String get dashboardSafeBody => 'Pode gastar isso hoje sem estourar o mês.';

  @override
  String get dashboardSafeSpentOut => 'Você já usou o limite de hoje. Segure até amanhã.';

  @override
  String get dashboardSafeOverBudget => 'Você já passou do orçamento deste mês.';

  @override
  String get infoSafeTitle => 'O que é o saldo seguro de hoje?';

  @override
  String get infoSafeBody =>
      'É quanto ainda sobra no mês dividido pelos dias que faltam — o quanto dá para gastar hoje sem furar o orçamento. Diminui conforme você lança os gastos de hoje.';

  @override
  String get dashboardAssistantTip => 'DICA DO ASSISTENTE';

  @override
  String get dashboardSpentToday => 'Gasto hoje';

  @override
  String get dashboardThisWeek => 'Esta semana';

  @override
  String get dashboardCreditCards => 'Cartões de crédito';

  @override
  String get dashboardInvoice => 'Fatura';

  @override
  String dashboardLimit(String value) {
    return 'Limite $value';
  }

  @override
  String dashboardPercentUsed(int percent) {
    return '$percent% usado';
  }

  @override
  String cardInvoiceTitle(String month) {
    return 'Fatura de $month';
  }

  @override
  String cardInvoiceClosingOn(String date) {
    return 'Fecha em $date';
  }

  @override
  String cardInvoiceDueOn(String date) {
    return 'Vence em $date';
  }

  @override
  String cardInvoiceBestDay(int day) {
    return 'Melhor dia de compra: dia $day';
  }

  @override
  String get cardInvoicePay => 'Pagar fatura';

  @override
  String get cardInvoiceEmpty => 'Nenhum lançamento nesta fatura.';

  @override
  String get cardInvoiceEdit => 'Editar cartão';

  @override
  String get dashboardUncategorized => 'Sem categoria';

  @override
  String get dashboardTrendTitle => 'Tendência (6 meses)';

  @override
  String get dashboardSpendingByCategory => 'Gastos por categoria';

  @override
  String get dashboardToggleLegend => 'Mostrar/ocultar descrição';

  @override
  String get dashboardNoSpending => 'Nenhum gasto registrado neste mês.';

  @override
  String get dashboardTotal => 'Total';

  @override
  String dashboardChartSemantics(String details) {
    return 'Gráfico de gastos por categoria. $details';
  }

  @override
  String get monthSwitcherPrev => 'Mês anterior';

  @override
  String get monthSwitcherNext => 'Próximo mês';

  @override
  String get dashboardBudgetsByCategory => 'Orçamentos por categoria';

  @override
  String dashboardShowMore(int count) {
    return 'Ver mais ($count)';
  }

  @override
  String get dashboardShowLess => 'Ver menos';

  @override
  String get method503020Title => 'Método 50/30/20';

  @override
  String get bucketNeeds => 'Necessidades';

  @override
  String get bucketWants => 'Desejos';

  @override
  String get bucketSavings => 'Poupança';

  @override
  String get method503020PromptTitle => 'Experimentar o método 50/30/20?';

  @override
  String get method503020PromptMessage =>
      'Divide sua renda em 50% necessidades, 30% desejos e 20% poupança. Vamos organizar suas categorias automaticamente — você ajusta depois em Configurações.';

  @override
  String get method503020PromptEnable => 'Ativar';

  @override
  String get method503020Toggle => 'Método 50/30/20';

  @override
  String get method503020ToggleDesc => 'Metas por balde (50% necessidades · 30% desejos · 20% poupança)';

  @override
  String get txSearchHint => 'Buscar por descrição ou categoria...';

  @override
  String get txClearSearch => 'Limpar busca';

  @override
  String get txFilterAll => 'Todos';

  @override
  String get txFilterExpenses => 'Despesas';

  @override
  String get txFilterIncomes => 'Receitas';

  @override
  String get txFilterMenuTooltip => 'Filtrar e exibir';

  @override
  String get txHideTags => 'Esconder etiquetas';

  @override
  String get txExpandText => 'Texto completo';

  @override
  String get txEmptyMonth => 'Nenhum lançamento neste mês.\nToque em \"Lançar\" para adicionar.';

  @override
  String get txEmptyFiltered => 'Nenhum lançamento encontrado para os filtros selecionados.';

  @override
  String get txClearFilters => 'Limpar filtros';

  @override
  String get txDayToday => 'Hoje';

  @override
  String get txDayYesterday => 'Ontem';

  @override
  String get txNoCategory => 'Sem categoria';

  @override
  String get txIncomeLabel => 'Receita';

  @override
  String txInstallmentLabel(String label) {
    return 'parcela $label';
  }

  @override
  String get txHiddenValue => 'valor oculto';

  @override
  String get txDeleteTitle => 'Excluir lançamento';

  @override
  String get txDeleteBody => 'Deseja excluir este lançamento?';

  @override
  String get txTransferDeleteTitle => 'Excluir transferência';

  @override
  String get txTransferDeleteBody =>
      'Este lançamento faz parte de uma transferência. As duas pernas (saída e entrada) serão excluídas juntas.';

  @override
  String get txDeleteBoth => 'Excluir ambas';

  @override
  String get txInstallmentDeleteTitle => 'Excluir parcela';

  @override
  String get txInstallmentDeleteBody => 'Este lançamento é parcelado. Excluir só esta parcela ou todas?';

  @override
  String get txDeleteOnlyThis => 'Só esta';

  @override
  String get txDeleteAll => 'Todas';

  @override
  String get txInstallmentEditTitle => 'Compra parcelada';

  @override
  String txInstallmentEditBody(int count) {
    return 'Esta compra tem $count parcelas. O que deseja editar?';
  }

  @override
  String get txEditScopeOne => 'Só esta parcela';

  @override
  String get txEditScopeAll => 'Todo o parcelamento';

  @override
  String get txAmountPositive => 'Informe um valor maior que zero.';

  @override
  String get txBudgetAlertTitle => 'Confirma esse gasto?';

  @override
  String txBudgetAlertOverBody(String amount, String category) {
    return 'Isso te deixa $amount no vermelho em $category. Confirma mesmo?';
  }

  @override
  String txBudgetAlertNearBody(int percent, String category, String amount) {
    return 'Isso usa $percent% do orçamento de $category. Restam $amount. Confirma?';
  }

  @override
  String get txBudgetAlertConfirm => 'Gastar assim mesmo';

  @override
  String get settingsWeeklyReview => 'Fechamento semanal';

  @override
  String get settingsWeeklyReviewDesc =>
      'Todo domingo, um resumo de como foi sua semana: o que você segurou e o que estourou.';

  @override
  String get settingsWeeklyReviewTime => 'Horário do fechamento';

  @override
  String get notifWeeklyChannelName => 'Fechamento semanal';

  @override
  String get notifWeeklyChannelDesc => 'Resumo da sua semana aos domingos.';

  @override
  String get notifWeeklyTitle => 'Como foi sua semana?';

  @override
  String get notifWeeklyBody => 'Veja o que você segurou e o que estourou — e comece a nova semana no controle.';

  @override
  String get txEditPlanTitle => 'Editar Parcelamento';

  @override
  String get txEditTitle => 'Editar Lançamento';

  @override
  String get txNewTitle => 'Novo Lançamento';

  @override
  String get txExpense => 'Despesa';

  @override
  String get txIncome => 'Receita';

  @override
  String get txTransfer => 'Transferência';

  @override
  String a11yColorOption(int index) {
    return 'Cor $index';
  }

  @override
  String get txAmountTotal => 'Valor total';

  @override
  String get txAmount => 'Valor';

  @override
  String get txDescriptionLabel => 'Descrição ou título';

  @override
  String get txTagsLabel => 'Etiquetas';

  @override
  String get txTagsHint => 'Adicionar etiqueta';

  @override
  String get txTagsAdd => 'Adicionar etiqueta';

  @override
  String get txTagFilterAll => 'Todas';

  @override
  String get txAccountLabel => 'Carteira ou Cartão';

  @override
  String get txNoneSelected => 'Nenhum selecionado';

  @override
  String get txCategoryLabel => 'Categoria de gasto';

  @override
  String get txInstallmentsLabel => 'Parcelas';

  @override
  String get txInstallmentsHelper => 'Divisão mensal do valor total';

  @override
  String get txInstallmentCash => 'À vista (1x)';

  @override
  String txInstallmentCount(int count) {
    return '${count}x no cartão/mensal';
  }

  @override
  String txInstallmentPreview(int count, String value) {
    return 'Serão $count parcelas de $value por mês';
  }

  @override
  String txInstallmentEndsOn(String month) {
    return 'Última parcela em $month';
  }

  @override
  String txCardInvoiceInfo(String month, String due) {
    return 'Entra na fatura de $month · vence $due';
  }

  @override
  String get txAmountParcel => 'Valor da parcela';

  @override
  String get txInstallmentByTotal => 'Total';

  @override
  String get txInstallmentByParcel => 'Parcela';

  @override
  String get txInstallmentCashPrice => 'Valor à vista (opcional)';

  @override
  String txInstallmentPreviewTotal(int count, String parcel, String total) {
    return '${count}x de $parcel · total $total';
  }

  @override
  String txInstallmentInterest(String amount) {
    return 'Juros: $amount';
  }

  @override
  String txInstallmentInterestRate(String amount, String rate) {
    return 'Juros: $amount · ~$rate% ao mês';
  }

  @override
  String txDateLabel(String date) {
    return 'Data: $date';
  }

  @override
  String get txSavePlan => 'Salvar Parcelamento';

  @override
  String get txSaveChanges => 'Salvar Alterações';

  @override
  String get txSaveNew => 'Lançar Transação';

  @override
  String get txTransferDefaultDescription => 'Transferência entre contas';

  @override
  String get txTransferSelectAccounts => 'Selecione a conta de origem e a de destino.';

  @override
  String get txTransferSameAccount => 'A conta de origem e destino devem ser diferentes.';

  @override
  String get txTransferTitle => 'Transferir / Pagar Fatura';

  @override
  String get txTransferSubtitle => 'Movimente saldo sem distorcer despesas';

  @override
  String get txTransferSourceLabel => 'Conta de Origem (Sai o valor)';

  @override
  String get txTransferDestLabel => 'Conta de Destino (Entra o valor)';

  @override
  String get txTransferAmountLabel => 'Valor a transferir (R\$)';

  @override
  String get txTransferDescriptionLabel => 'Descrição ou Motivo';

  @override
  String get txTransferDescriptionHint => 'Ex.: Pagamento Fatura Nubank';

  @override
  String get txTransferSubmit => 'Realizar Transferência';

  @override
  String get onboardingTitle => 'Vamos começar o SaldoCerto 🚀';

  @override
  String get onboardingSubtitle =>
      'Diga sua renda mensal e o SaldoCerto te mostra quanto você pode gastar hoje sem furar o mês.';

  @override
  String get onboardingPrivacyNote => 'Privado: a gente nunca pede o acesso ao seu banco.';

  @override
  String get onboardingSalaryLabel => 'Renda mensal líquida (R\$)';

  @override
  String get onboardingCategoriesTitle => 'Categorias iniciais';

  @override
  String get onboardingCategoriesHint => 'Toque para ativar ou desativar as categorias que deseja acompanhar:';

  @override
  String get onboardingFinishButton => 'Concluir e Começar';

  @override
  String get onboardingNext => 'Avançar';

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get onboardingNotifTitle => 'Fique por dentro 🔔';

  @override
  String get onboardingNotifSubtitle =>
      'Ative lembretes para não perder o vencimento das contas e manter seus registros em dia. Você pode ajustar tudo depois nas Configurações.';

  @override
  String get onboardingNotifEnable => 'Deseja receber lembretes?';

  @override
  String get profileTitle => 'Perfil do Usuário';

  @override
  String get profileUpdateSuccess => 'Perfil atualizado com sucesso!';

  @override
  String get profileDefaultName => 'Usuário SaldoCerto';

  @override
  String get profileActiveAccount => 'Conta Ativa';

  @override
  String get profilePersonalInfo => 'Informações pessoais';

  @override
  String get profileFullNameLabel => 'Nome completo';

  @override
  String get profileFullNameValidation => 'Informe seu nome';

  @override
  String get editNameTitle => 'Editar nome';

  @override
  String get profileExpectedMonthlyIncomeLabel => 'Renda mensal esperada';

  @override
  String get profileSaveChanges => 'Salvar alterações';

  @override
  String get profileMonthlyIncome => 'Renda mensal';

  @override
  String get profileMonthlyIncomeSubtitle => 'Atualize seu salário/renda do mês.';

  @override
  String get budgetEmptyMessage => 'Nenhuma categoria ainda.\nCrie categorias para organizar seus gastos.';

  @override
  String get budgetNewCategory => 'Nova categoria';

  @override
  String get budgetExpectedIncome => 'Renda esperada';

  @override
  String get budgetTotalBudgeted => 'Total orçado';

  @override
  String get budgetExceeded => 'Excedido';

  @override
  String get budgetFreeToBudget => 'Livre a orçar';

  @override
  String get budgetSuggestLimitsButton => 'Sugerir limites';

  @override
  String get budgetSuggestLimitsTitle => 'Distribuir seu salário nas categorias?';

  @override
  String get budgetSuggestLimitsBody =>
      'Vou sugerir um limite mensal para as categorias que ainda estão sem, dividindo o que sobra da sua renda entre elas. Você pode ajustar qualquer valor depois.';

  @override
  String get budgetSuggestLimitsConfirm => 'Distribuir';

  @override
  String budgetSuggestLimitsDone(int count) {
    return '$count categorias com limite sugerido';
  }

  @override
  String get budgetSuggestLimitsNothing => 'Nada a sugerir agora — defina seu salário ou ajuste as categorias.';

  @override
  String budgetSpentOfLimit(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String budgetSpentNoLimit(String spent) {
    return '$spent gasto (sem limite)';
  }

  @override
  String budgetExceededBy(String amount) {
    return 'Excedido em $amount';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Resta $amount';
  }

  @override
  String budgetRolloverBadge(String amount) {
    return '+$amount acumulado';
  }

  @override
  String get categoryRolloverToggle => 'Acumular sobra';

  @override
  String get categoryRolloverToggleSubtitle => 'A sobra do mês anterior soma a este orçamento';

  @override
  String get budgetEdit => 'Editar';

  @override
  String get budgetDeleteCategoryTitle => 'Excluir categoria';

  @override
  String budgetDeleteCategoryConfirm(String name) {
    return 'Excluir \"$name\"? Os lançamentos ligados a ela ficarão sem categoria.';
  }

  @override
  String get budgetEditCategory => 'Editar Categoria';

  @override
  String get budgetNewCategoryTitle => 'Nova Categoria';

  @override
  String get budgetCategoryNameLabel => 'Nome da categoria';

  @override
  String get budgetCategoryNameRequired => 'Informe um nome';

  @override
  String get budgetMonthlyLimitLabel => 'Limite mensal planejado (R\$)';

  @override
  String get budgetInvalidValue => 'Valor inválido';

  @override
  String get budgetIconLabel => 'Ícone representativo';

  @override
  String get budgetColorLabel => 'Cor temática';

  @override
  String get budgetSaveChanges => 'Salvar Alterações';

  @override
  String get budgetAddCategory => 'Adicionar Categoria';

  @override
  String get goalsTitle => 'Metas de Economia';

  @override
  String get emergencyFundTitle => 'Reserva de emergência';

  @override
  String emergencyFundMonths(String months) {
    return '$months meses guardados';
  }

  @override
  String emergencyFundRecommended(String value) {
    return 'Recomendado: $value (6 meses de despesa)';
  }

  @override
  String get emergencyFundSet => 'Definir como reserva';

  @override
  String get emergencyFundUnset => 'Remover reserva';

  @override
  String get goalsTargetDateOptional => 'Data-alvo (opcional)';

  @override
  String goalsTargetDateSet(String date) {
    return 'Data-alvo: $date';
  }

  @override
  String get goalsClearTargetDate => 'Remover data';

  @override
  String goalsPaceForecast(String date, String value) {
    return 'Meta em $date · guarde $value/mês';
  }

  @override
  String goalsPaceOverdue(String value) {
    return 'Prazo vencido · faltam $value';
  }

  @override
  String get goalsNewGoal => 'Nova meta';

  @override
  String get goalsEmpty => 'Nenhuma meta ainda.\nCrie uma meta para guardar o que sobra do salário.';

  @override
  String get goalsAchieved => 'Meta conquistada! 🎉';

  @override
  String goalsProgressPercent(int percent) {
    return '$percent% do objetivo';
  }

  @override
  String goalsForecast(int months) {
    String _temp0 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months meses', one: '$months mês');
    return 'Previsão: com a sobra atual, conclua em ~$_temp0!';
  }

  @override
  String goalsOfAmount(String amount) {
    return ' de $amount';
  }

  @override
  String goalsRemainingAmount(String amount) {
    return 'Faltam $amount';
  }

  @override
  String get goalsSaveAmount => 'Guardar valor';

  @override
  String get goalsDeleteTitle => 'Excluir meta';

  @override
  String goalsDeleteConfirm(String name) {
    return 'Deseja realmente excluir \"$name\"?';
  }

  @override
  String get goalsEdit => 'Editar';

  @override
  String get goalsEditGoal => 'Editar meta';

  @override
  String get goalsNameLabel => 'Nome';

  @override
  String get goalsNameHint => 'Reserva, viagem...';

  @override
  String get goalsNameRequired => 'Informe um nome';

  @override
  String get goalsTargetLabel => 'Valor da meta';

  @override
  String get goalsCreateGoal => 'Criar meta';

  @override
  String goalsDepositTitle(String name) {
    return 'Guardar em \"$name\"';
  }

  @override
  String get goalsDeposit => 'Guardar';

  @override
  String get recurringEmptyMessage =>
      'Nenhuma conta fixa cadastrada.\nAdicione aluguel, assinaturas e outras contas mensais.';

  @override
  String get recurringNewBill => 'Nova conta';

  @override
  String get recurringFixedCommitments => 'Compromissos Fixos';

  @override
  String get recurringMonthlyActiveTotal => 'Total mensal de contas ativas';

  @override
  String get recurringMonthlyIncomeTotal => 'Receitas recorrentes';

  @override
  String get recurringTypeExpense => 'Despesa';

  @override
  String get recurringTypeIncome => 'Receita';

  @override
  String get recurringPausedBadge => 'PAUSADA';

  @override
  String recurringDueOnDay(int day) {
    return 'vence dia $day';
  }

  @override
  String recurringReceiveOnDay(int day) {
    return 'recebe dia $day';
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
    return 'Parcela $current/$total · $due';
  }

  @override
  String recurringStatusStartsIn(String month) {
    return 'Começa em $month';
  }

  @override
  String recurringStatusEndedIn(String month) {
    return 'Encerrada em $month';
  }

  @override
  String recurringStatusPeriod(String due) {
    return 'Período · $due';
  }

  @override
  String get recurringStartMonthHelp => 'Mês inicial';

  @override
  String get recurringDeleteTitle => 'Excluir conta';

  @override
  String recurringDeleteConfirm(String name) {
    return 'Excluir \"$name\"?';
  }

  @override
  String get recurringEditTitle => 'Editar conta fixa';

  @override
  String get recurringNewTitle => 'Nova conta fixa';

  @override
  String get recurringNameLabel => 'Nome';

  @override
  String get recurringNameHint => 'Aluguel, Netflix, financiamento...';

  @override
  String get recurringNameRequired => 'Informe um nome';

  @override
  String get recurringDueDayLabel => 'Dia do vencimento';

  @override
  String recurringDayOption(int day) {
    return 'Dia $day';
  }

  @override
  String get recurringCategoryLabel => 'Categoria';

  @override
  String get recurringNoCategory => 'Sem categoria';

  @override
  String get recurringTypePermanent => 'Permanente';

  @override
  String get recurringTypePeriod => 'Período';

  @override
  String recurringStartMonthButton(String month) {
    return 'Mês inicial: $month';
  }

  @override
  String recurringActiveSinceButton(String month) {
    return 'Vigente desde: $month';
  }

  @override
  String get recurringMonthsCountLabel => 'Quantidade de meses';

  @override
  String recurringMonthsOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count meses');
    return '$_temp0';
  }

  @override
  String recurringActiveUntil(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count parcelas');
    return 'Ativa até $month ($_temp0)';
  }

  @override
  String get recurringAdd => 'Adicionar';

  @override
  String get recurringResume => 'Retomar';

  @override
  String get recurringPause => 'Pausar';

  @override
  String get accountTypeChecking => 'Conta corrente';

  @override
  String get accountTypeSavings => 'Poupança';

  @override
  String get accountTypeCash => 'Dinheiro';

  @override
  String get accountTypeCreditCard => 'Cartão de crédito';

  @override
  String get accountsTitle => 'Carteiras & Contas';

  @override
  String get accountsTransferTooltip => 'Transferir / Pagar fatura';

  @override
  String get accountsNew => 'Nova conta';

  @override
  String get accountsEmpty => 'Nenhuma conta ainda.\nCrie contas, carteiras ou cartões para separar seu dinheiro.';

  @override
  String get accountsTransferButton => 'Transferir saldo ou pagar fatura';

  @override
  String accountsMonthMovement(String income, String expense) {
    return 'Mês: +$income / -$expense';
  }

  @override
  String get accountsMonthInvoice => 'Fatura do mês';

  @override
  String accountsLimit(String amount) {
    return 'Limite $amount';
  }

  @override
  String accountsClosingDaySuffix(int day) {
    return ' · fecha dia $day';
  }

  @override
  String accountsDueDaySuffix(int day) {
    return ' · vence dia $day';
  }

  @override
  String get accountsEditTitle => 'Editar Conta';

  @override
  String get accountsNewTitle => 'Nova Conta';

  @override
  String get accountsNameLabel => 'Nome';

  @override
  String get accountsNameHint => 'Nubank, Carteira, Itaú...';

  @override
  String get accountsNameRequired => 'Informe um nome';

  @override
  String get accountsTypeLabel => 'Tipo de Conta';

  @override
  String get accountsCardLimitLabel => 'Limite do Cartão';

  @override
  String get accountsOpeningBalanceLabel => 'Saldo inicial';

  @override
  String get accountsOpeningBalanceHint => 'Saldo atual desta conta';

  @override
  String get accountsBalanceLabel => 'Saldo';

  @override
  String get accountsTotalBalance => 'Saldo total';

  @override
  String get accountsOpeningDayLabel => 'Dia Abertura';

  @override
  String get accountsClosingDayLabel => 'Dia Fechamento';

  @override
  String get accountsDueDayLabel => 'Dia Vencimento';

  @override
  String accountsCardCycleSummary(int open, int close, int due) {
    return 'Abre dia $open · fecha dia $close · vence dia $due';
  }

  @override
  String accountsDayOption(int day) {
    return 'Dia $day';
  }

  @override
  String get accountsCardCycleHelp => 'A fatura abre no dia seguinte ao fechamento e vence no dia de vencimento.';

  @override
  String get accountsCardOpen => 'Aberta';

  @override
  String get accountsCardClosed => 'Fechada';

  @override
  String accountsCardClosesIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Fecha em $days dias',
      one: 'Fecha amanhã',
      zero: 'Fecha hoje',
    );
    return '$_temp0';
  }

  @override
  String accountsCardDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence em $days dias',
      one: 'Vence amanhã',
      zero: 'Vence hoje',
    );
    return '$_temp0';
  }

  @override
  String accountsCardClosingDay(int day) {
    return 'fecha dia $day';
  }

  @override
  String accountsCardDueDay(int day) {
    return 'vence dia $day';
  }

  @override
  String get accountsColorLabel => 'Cor identificadora';

  @override
  String get accountsIconLabel => 'Ícone';

  @override
  String get accountsSaveChanges => 'Salvar Alterações';

  @override
  String get accountsCreate => 'Criar Conta';

  @override
  String get insightsTitle => 'Assistente & Insights';

  @override
  String get insightsAssistantTitle => 'Assistente Inteligente';

  @override
  String get insightsAssistantSubtitle =>
      'Recomendações e alertas automáticos em tempo real baseados no seu comportamento.';

  @override
  String get insightsSectionAnalysesAlerts => 'ANÁLISES E ALERTAS DO MÊS';

  @override
  String get insightsEmpty => 'Nenhuma análise para este mês ainda. Registre lançamentos e os insights aparecem aqui.';

  @override
  String get searchHint => 'Buscar por descrição, valor...';

  @override
  String get searchFilterIncomes => 'Receitas';

  @override
  String get searchFilterExpenses => 'Despesas';

  @override
  String get searchWalletHint => 'Carteira';

  @override
  String get searchAllWallets => 'Todas carteiras';

  @override
  String get searchCategoryHint => 'Categoria';

  @override
  String get searchAllCategories => 'Todas categorias';

  @override
  String get searchEmpty => 'Nenhum lançamento encontrado.\nTente alterar os filtros ou o texto buscado.';

  @override
  String get searchClearFilters => 'Limpar Filtros';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count resultados', one: '1 resultado');
    return '$_temp0';
  }

  @override
  String get aboutTitle => 'Sobre o SaldoCerto';

  @override
  String get aboutOpenLinkError => 'Não foi possível abrir o link.';

  @override
  String aboutVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get aboutDescription =>
      'Organize sua vida financeira com precisão a partir do seu salário: defina metas, registre transações mensais e acompanhe seu saldo disponível em tempo real.';

  @override
  String get aboutPrivacyPolicy => 'Política de Privacidade';

  @override
  String get calendarTitle => 'Calendário Financeiro';

  @override
  String get calendarCollapse => 'Recolher calendário';

  @override
  String get calendarExpand => 'Mostrar calendário';

  @override
  String get calendarWeekdaySun => 'Dom';

  @override
  String get calendarWeekdayMon => 'Seg';

  @override
  String get calendarWeekdayTue => 'Ter';

  @override
  String get calendarWeekdayWed => 'Qua';

  @override
  String get calendarWeekdayThu => 'Qui';

  @override
  String get calendarWeekdayFri => 'Sex';

  @override
  String get calendarWeekdaySat => 'Sáb';

  @override
  String calendarDayHeader(int day, String month) {
    return 'Dia $day de $month';
  }

  @override
  String calendarDaySummary(int txCount, int billCount) {
    String _temp0 = intl.Intl.pluralLogic(
      txCount,
      locale: localeName,
      other: '$txCount lançamentos',
      one: '1 lançamento',
    );
    String _temp1 = intl.Intl.pluralLogic(
      billCount,
      locale: localeName,
      other: '$billCount contas fixas',
      one: '1 conta fixa',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get calendarNoActivity => 'Nenhuma movimentação neste dia.';

  @override
  String get calendarBillsDueSection => 'Contas Fixas com Vencimento';

  @override
  String get calendarLegendIncome => 'Receitas';

  @override
  String get calendarLegendExpense => 'Despesas';

  @override
  String get calendarLegendBills => 'Contas';

  @override
  String get calendarTransactionsSection => 'Lançamentos Realizados';

  @override
  String get calendarTransactionFallback => 'Lançamento';

  @override
  String get reportsTitle => 'Análise & Relatórios';

  @override
  String get tagReportTitle => 'Gastos por etiqueta';

  @override
  String get tagReportEmpty => 'Nenhum lançamento com etiqueta neste mês.';

  @override
  String get categoryTrendTitle => 'Tendência por categoria';

  @override
  String get categoryTrendNoCategories => 'Crie categorias para acompanhar a tendência de gastos.';

  @override
  String get categoryTrendPickHint => 'Categoria';

  @override
  String get categoryTrendLast6 => 'Últimos 6 meses';

  @override
  String get categoryTrendEmpty => 'Sem gastos nesta categoria nos últimos 6 meses.';

  @override
  String get categoryTrendMonthlyAverage => 'Média mensal';

  @override
  String get categoryTrendTotal6 => 'Total (6 meses)';

  @override
  String get categoryTrendVsAverage => 'Tendência';

  @override
  String categoryTrendSemantics(String summary) {
    return 'Tendência de gastos: $summary';
  }

  @override
  String get infoCategoryTrendTitle => 'Tendência por categoria';

  @override
  String get infoCategoryTrendBody =>
      'Mostra quanto você gastou nesta categoria em cada um dos últimos 6 meses, incluindo contas fixas ativas. Use para ver se um gasto está subindo ou caindo ao longo do tempo.';

  @override
  String get annualRecapTitle => 'Seu ano em números';

  @override
  String get annualRecapEmpty => 'Sem dados neste ano.';

  @override
  String get annualRecapSavingsRate => 'Taxa de poupança';

  @override
  String get annualRecapMonthlySpend => 'Gasto por mês';

  @override
  String get annualRecapTopCategories => 'Maiores categorias';

  @override
  String get annualRecapTopTags => 'Maiores etiquetas';

  @override
  String get reportsExportTooltip => 'Exportar';

  @override
  String reportsTrendSemantics(String details) {
    return 'Gráfico de gastos e receitas dos últimos 6 meses. $details';
  }

  @override
  String get reportsExportCsv => 'Exportar CSV';

  @override
  String get reportsExportPdf => 'Exportar PDF';

  @override
  String get reportsEmpty => 'Nenhum histórico disponível para gerar relatórios.';

  @override
  String get reportsLast6Months => 'Gastos e receitas dos últimos 6 meses';

  @override
  String get reportsMonthlyHistory => 'Histórico mensal detalhado';

  @override
  String reportsPeriodRange(String start, String end) {
    return 'Período: $start a $end';
  }

  @override
  String reportsReportOf(String month) {
    return 'Relatório de $month';
  }

  @override
  String get reportsNothingToExport => 'Nenhum lançamento no período para exportar.';

  @override
  String get reportsChooseCustomPeriod => 'Escolher período personalizado';

  @override
  String get reportsChange => 'Alterar';

  @override
  String get reportsClearPeriod => 'Limpar período';

  @override
  String get reportsPeriodLoadError => 'Erro ao carregar o período.';

  @override
  String get reportsIncome => 'Receitas';

  @override
  String get reportsExpenses => 'Despesas';

  @override
  String get reportsBalance => 'Saldo';

  @override
  String get reportsEntries => 'Lançamentos';

  @override
  String get reportsExecutiveSummary => 'Resumo Executivo do Período';

  @override
  String get reportsMonthlyAverage => 'Média Mensal';

  @override
  String reportsHighestSpending(String month) {
    return 'Maior Gasto ($month)';
  }

  @override
  String reportsLowestSpending(String month) {
    return 'Menor Gasto ($month)';
  }

  @override
  String insightLimitExceededTitle(String category) {
    return 'Orçamento estourado em $category';
  }

  @override
  String insightLimitExceededDesc(String spent, String limit) {
    return 'Você gastou $spent, superando o limite planejado de $limit.';
  }

  @override
  String insightLimitWarningTitle(String category) {
    return 'Atenção ao limite de $category';
  }

  @override
  String insightLimitWarningDesc(int percent, String spent) {
    return 'Você já consumiu $percent% ($spent) do seu orçamento mensal para esta categoria.';
  }

  @override
  String insightUpcomingBillsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contas vencendo em breve',
      one: '1 conta vencendo em breve',
    );
    return '$_temp0';
  }

  @override
  String insightUpcomingBillsDesc(String amount) {
    return 'Você tem contas fixas somando $amount para vencer nos próximos 5 dias.';
  }

  @override
  String get insightExpenseOverIncomeTitle => 'Gastos acima da receita';

  @override
  String insightExpenseOverIncomeDesc(String amount, String amount2) {
    return 'Suas despesas neste mês ($amount) já superam sua renda cadastrada ($amount2).';
  }

  @override
  String get insightHealthySavingsTitle => 'Excelente saúde financeira';

  @override
  String insightHealthySavingsDesc(int percent) {
    return 'Você comprometeu apenas $percent% da sua renda até agora, mantendo margem segura para economias.';
  }

  @override
  String get insightDuplicateIncomeTitle => 'Renda parecida com o salário';

  @override
  String insightDuplicateIncomeDesc(String amount) {
    return 'Você tem uma entrada recorrente de $amount próxima do seu salário cadastrado. Confira se não está contando a mesma renda duas vezes.';
  }

  @override
  String get insightLowSavingsTitle => 'Sua poupança está baixa';

  @override
  String insightLowSavingsDesc(int percent) {
    return 'Você guardou só $percent% da sua renda neste mês. Uma meta saudável é poupar cerca de 20%.';
  }

  @override
  String insightBucketOverTargetTitle(String bucket) {
    return 'Balde $bucket acima da meta';
  }

  @override
  String insightBucketOverTargetDesc(String bucket, int percent, int target) {
    return 'Você já comprometeu $percent% da renda com $bucket — a meta do método 50/30/20 é $target%.';
  }

  @override
  String insightAtypicalExpenseTitle(String category) {
    return 'Gasto fora do padrão em $category';
  }

  @override
  String insightAtypicalExpenseDesc(String item, String amount, int times, String average) {
    return '$item de $amount foi cerca de $times× a média de $average desta categoria neste mês. Vale conferir se está tudo certo.';
  }

  @override
  String get insightAllGoodTitle => 'Tudo sob controle!';

  @override
  String get insightAllGoodDesc =>
      'Seu fluxo de caixa e orçamentos estão dentro do planejado para este mês. Continue assim!';

  @override
  String get errAuthGeneric => 'Falha na autenticação.';

  @override
  String get errAuthGoogle => 'Falha no login com Google.';

  @override
  String get errAuthGoogleToken => 'Não foi possível obter o token do Google.';

  @override
  String get errAuthInvalidLogin => 'E-mail ou senha inválidos.';

  @override
  String get errAuthAlreadyRegistered => 'Este e-mail já está cadastrado.';

  @override
  String get errAuthWeakPassword => 'A senha deve ter no mínimo 6 caracteres.';

  @override
  String get errAuthEmailNotConfirmed => 'Confirme seu e-mail antes de entrar.';

  @override
  String get errAuthSessionExpired => 'Sessão expirada. Entre novamente.';

  @override
  String get errNetwork => 'Sem conexão. Tente novamente.';

  @override
  String get errDataGeneric => 'Ocorreu um erro ao processar os dados. Tente novamente mais tarde.';

  @override
  String get errDataDuplicate => 'Este registro já existe ou está em conflito.';

  @override
  String get errDataMissingField => 'Por favor, preencha todos os campos obrigatórios.';

  @override
  String get errDataForeignKey => 'Não foi possível concluir a operação devido a uma dependência de dados.';

  @override
  String get errDataPermission => 'Você não tem permissão para realizar esta operação.';

  @override
  String get errDataNotFound => 'O registro solicitado não foi encontrado.';

  @override
  String get errDataSessionExpired => 'Sua sessão expirou. Por favor, faça login novamente.';

  @override
  String get errUnknown => 'Algo deu errado. Tente novamente.';

  @override
  String get notifTestChannelName => 'Testes e Alertas do Sistema';

  @override
  String get notifTestChannelDesc => 'Canal para teste instantâneo de notificações';

  @override
  String get notifTestTitle => 'Teste — SaldoCerto';

  @override
  String get notifTestBody => 'Suas notificações estão ativas e funcionando perfeitamente!';

  @override
  String get notifBudgetChannelName => 'Alertas de Orçamento';

  @override
  String get notifBudgetChannelDesc => 'Avisa quando uma categoria ultrapassa o limite do mês';

  @override
  String notifBudgetTitle(String category) {
    return 'Orçamento estourado: $category';
  }

  @override
  String notifBudgetBody(String spent, String limit, String category) {
    return 'Você gastou $spent de $limit em $category neste mês.';
  }

  @override
  String get notifBillsChannelName => 'Contas fixas';

  @override
  String get notifBillsChannelDesc => 'Lembretes de vencimento das contas fixas';

  @override
  String notifBillReminderTitle(String name) {
    return 'Lembrete: $name';
  }

  @override
  String notifBillDueToday(int day) {
    return 'vence hoje (dia $day)';
  }

  @override
  String notifBillDueInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vence em $days dias (dia $day)',
      one: 'vence em $days dia (dia $day)',
    );
    return '$_temp0';
  }

  @override
  String notifBillBody(String name, String advance, String amount) {
    return '$name $advance — $amount';
  }

  @override
  String get notifDailyChannelName => 'Lembrete Diário';

  @override
  String get notifDailyChannelDesc => 'Lembrete diário para registro de gastos';

  @override
  String get notifDailyTitle => 'Resumo — SaldoCerto';

  @override
  String get notifDailyBody => 'Que tal separar 1 minuto para registrar seus gastos de hoje?';

  @override
  String get notifCardChannelName => 'Faturas de cartão';

  @override
  String get notifCardChannelDesc => 'Lembretes de fechamento e vencimento das faturas';

  @override
  String notifCardClosingTitle(String name) {
    return 'Fatura fechando: $name';
  }

  @override
  String notifCardDueTitle(String name) {
    return 'Fatura vencendo: $name';
  }

  @override
  String notifCardClosesToday(int day) {
    return 'Fecha hoje (dia $day)';
  }

  @override
  String notifCardClosesInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Fecha em $days dias (dia $day)',
      one: 'Fecha em 1 dia (dia $day)',
    );
    return '$_temp0';
  }

  @override
  String notifCardDueToday(int day) {
    return 'Vence hoje (dia $day)';
  }

  @override
  String notifCardDueInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence em $days dias (dia $day)',
      one: 'Vence em 1 dia (dia $day)',
    );
    return '$_temp0';
  }

  @override
  String get settingsCardReminder => 'Lembrete de fatura do cartão';

  @override
  String get settingsCardReminderDesc => 'Avisa antes da fatura fechar e vencer (usa o horário dos lembretes)';

  @override
  String get exportColDate => 'Data';

  @override
  String get exportColDescription => 'Descrição';

  @override
  String get exportColCategory => 'Categoria';

  @override
  String get exportColType => 'Tipo';

  @override
  String get exportColAmount => 'Valor';

  @override
  String get exportStatCount => 'Lançamentos';

  @override
  String get exportCsvShareText => 'Lançamentos — SaldoCerto';

  @override
  String get exportPdfShareText => 'Relatório — SaldoCerto';

  @override
  String get onboardingCategoryHousing => 'Moradia';

  @override
  String get onboardingCategoryFood => 'Alimentação';

  @override
  String get onboardingCategoryTransport => 'Transporte';

  @override
  String get onboardingCategoryHealth => 'Saúde';

  @override
  String get onboardingCategoryLeisure => 'Lazer';

  @override
  String get onboardingCategoryBills => 'Contas';

  @override
  String get onboardingCategorySavings => 'Poupança';

  @override
  String get onboarding503020Toggle => 'Usar o método 50/30/20';

  @override
  String get onboarding503020Desc =>
      'Divide sua renda em 50% necessidades, 30% desejos e 20% poupança. Dá pra ligar/desligar depois.';

  @override
  String get configMissingTitle => 'Configuração ausente.';

  @override
  String get configMissingBody =>
      'Verifique se o arquivo .env existe na raiz do projeto contendo as variáveis SUPABASE_URL e SUPABASE_ANON_KEY.';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get currencyRealName => 'Real';

  @override
  String get currencyDollarName => 'Dólar';

  @override
  String get currencyEuroName => 'Euro';

  @override
  String get currencyPoundName => 'Libra';

  @override
  String get offlineBannerTitle => 'Sem conexão — mostrando dados salvos';

  @override
  String offlineBannerPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações pendentes',
      one: '1 alteração pendente',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerSyncing => 'Sincronizando…';

  @override
  String get helpReplayOne => 'Assistir de novo';

  @override
  String get helpReplayOneScheduled => 'Tutorial reativado — ele aparecerá na próxima vez que você abrir a tela.';

  @override
  String get tutorialPageCalendarTitle => 'Calendário financeiro';

  @override
  String get tutorialCalendarMonthTitle => 'Navegue pelos meses';

  @override
  String get tutorialCalendarMonthDesc =>
      'Use as setas para trocar de mês. Todo o calendário — os pontos nos dias e o resumo abaixo — se ajusta ao mês selecionado, então você pode revisar o passado ou planejar o próximo mês.';

  @override
  String get tutorialCalendarLegendTitle => 'Entenda os pontinhos';

  @override
  String get tutorialCalendarLegendDesc =>
      'Cada dia mostra até três marcadores: verde para receitas, vermelho para despesas e laranja para contas fixas a vencer. Assim você identifica de relance os dias com movimento ou com pagamentos programados.';

  @override
  String get tutorialCalendarDayTitle => 'Detalhe do dia';

  @override
  String get tutorialCalendarDayDesc =>
      'Toque em qualquer dia para ver, aqui embaixo, as contas que vencem e as transações lançadas naquela data. Toque em um item para editá-lo na hora.';

  @override
  String get tutorialPageInsightsTitle => 'Assistente & Insights';

  @override
  String get tutorialInsightsBannerTitle => 'Seu assistente financeiro';

  @override
  String get tutorialInsightsBannerDesc =>
      'Este painel analisa seus lançamentos do mês e gera dicas automáticas — sem você precisar configurar nada. Quanto mais você registra, mais úteis ficam as recomendações.';

  @override
  String get tutorialInsightsCardTitle => 'Análises e alertas';

  @override
  String get tutorialInsightsCardDesc =>
      'Cada cartão é um insight. A cor indica o tom: laranja é um alerta que pede atenção, verde é algo positivo e azul é uma informação neutra. Use-os para ajustar seus gastos antes de o mês fechar.';

  @override
  String get tutorialInsightsMonthTitle => 'Analise outro mês';

  @override
  String get tutorialInsightsMonthDesc =>
      'Troque o mês no topo para recalcular todos os insights sobre aquele período. Ótimo para comparar sua evolução ao longo do tempo.';

  @override
  String get tutorialPageSearchTitle => 'Busca avançada';

  @override
  String get tutorialSearchFieldTitle => 'Busque por texto ou valor';

  @override
  String get tutorialSearchFieldDesc =>
      'Digite parte da descrição ou um valor para encontrar qualquer transação, de qualquer mês. A busca ignora acentos e maiúsculas, então \'mercado\' encontra \'Mercado\'.';

  @override
  String get tutorialSearchTypeTitle => 'Filtre por tipo';

  @override
  String get tutorialSearchTypeDesc =>
      'Toque em Receitas ou Despesas para restringir os resultados a apenas um tipo. Toque de novo para remover o filtro.';

  @override
  String get tutorialSearchFiltersTitle => 'Combine filtros e edite';

  @override
  String get tutorialSearchFiltersDesc =>
      'Refine ainda mais por carteira e categoria — todos os filtros funcionam juntos (E). Os resultados aparecem nesta lista; toque em qualquer um para abrir e editar a transação.';

  @override
  String get tutorialPageProfileTitle => 'Seu perfil';

  @override
  String get tutorialPageProfileP1 => 'Personalize seu nome e avatar — eles aparecem na saudação da tela inicial.';

  @override
  String get tutorialPageProfileP2 =>
      'A renda mensal é a base de todo o app: define seu saldo disponível e o total que você pode distribuir entre os orçamentos.';

  @override
  String get tutorialPageProfileP3 =>
      'Toque em Salvar alterações para aplicar. Você pode ajustar sua renda sempre que ela mudar.';

  @override
  String get settingsRemoveAds => 'Remover anúncios';

  @override
  String get settingsRemoveAdsDesc => 'Compra única para tirar os anúncios';

  @override
  String get settingsRemoveAdsOwnedDesc => 'Ativo — obrigado pelo apoio!';

  @override
  String get removeAdsTitle => 'Remover anúncios';

  @override
  String get removeAdsSubtitle => 'Apoie o app e use tudo sem anúncios.';

  @override
  String get removeAdsBenefit1 => 'Sem banners de anúncio no app';

  @override
  String get removeAdsBenefit2 => 'Compra única — sem assinatura';

  @override
  String get removeAdsBenefit3 => 'Ajuda a manter o app funcionando';

  @override
  String removeAdsBuy(String price) {
    return 'Remover por $price';
  }

  @override
  String get removeAdsBuyGeneric => 'Remover anúncios';

  @override
  String get removeAdsAlreadyOwned => 'Você já removeu os anúncios. Obrigado! 💚';

  @override
  String get removeAdsUnavailable => 'Loja indisponível no momento. Tente novamente mais tarde.';

  @override
  String get removeAdsSuccess => 'Anúncios removidos. Obrigado pelo apoio!';

  @override
  String get proSuccess => 'Bem-vindo ao Pro! Sem anúncios e com as novidades. 💛';

  @override
  String get removeAdsError => 'Não foi possível concluir a compra.';

  @override
  String proBuy(String price) {
    return 'Pro por $price';
  }

  @override
  String get proSubtitle => 'Sem anúncios + novos recursos no futuro';

  @override
  String get proOwned => 'Você tem o Pro. Obrigado! 💚';

  @override
  String get settingsPlans => 'Versões do app';

  @override
  String get settingsPlansDesc => 'Grátis, Sem anúncios ou Pro';

  @override
  String get plansTitle => 'Escolha seu plano';

  @override
  String get plansSubtitle => 'Compra única — sem assinatura. Restaure a qualquer momento.';

  @override
  String get planFreeTitle => 'Grátis';

  @override
  String get planFreePrice => 'R\$ 0';

  @override
  String get planFreeDesc => 'Todos os recursos essenciais, com anúncios.';

  @override
  String get planNoAdsTitle => 'Sem anúncios';

  @override
  String get planNoAdsDesc => 'Tudo do Grátis, sem os anúncios.';

  @override
  String get planProTitle => 'Pro';

  @override
  String get planProDesc => 'Sem anúncios e novos recursos no futuro.';

  @override
  String get planCurrent => 'Seu plano atual';

  @override
  String get planChoose => 'Escolher';

  @override
  String get plansRecommended => 'Recomendado';

  @override
  String get plansReassurance => 'Compra única · Sem assinatura · Restaure quando quiser';

  @override
  String get premiumTitle => 'Seja Premium';

  @override
  String get premiumSubtitle => 'Desbloqueie tudo que compõe ao longo do tempo — sem anúncios, sem pedir seu banco.';

  @override
  String get premiumAlready => 'Você já é Premium. Obrigado! 💚';

  @override
  String get premiumPriceLabel => 'pagamento único';

  @override
  String get premiumPixTitle => 'Pagar com Pix';

  @override
  String get premiumPixHint => 'Copie o código e cole no seu app do banco (Pix Copia e Cola).';

  @override
  String get premiumCopyCode => 'Copiar código Pix';

  @override
  String get premiumCopied => 'Código Pix copiado!';

  @override
  String get premiumStripeButton => 'Pagar com cartão (Stripe)';

  @override
  String get premiumManualNote => 'Após o pagamento, seu acesso Premium é liberado em até 24h.';

  @override
  String get premiumFeatureReports => 'Relatórios anuais e histórico completo';

  @override
  String get premiumFeatureGoals => 'Metas e reservas ilimitadas';

  @override
  String get premiumFeatureCategories => 'Categorias ilimitadas';

  @override
  String get premiumFeatureExport => 'Exportar seus dados (CSV/PDF)';

  @override
  String get planFreeFeature1 => 'Todos os recursos essenciais';

  @override
  String get planFreeFeature2 => 'Exibe anúncios';

  @override
  String get planNoAdsFeature1 => 'Tudo do plano Grátis';

  @override
  String get planNoAdsFeature2 => 'Navegue sem nenhum anúncio';

  @override
  String get planProFeature1 => 'Tudo, sem anúncios';

  @override
  String get planProFeature2 => 'Novos recursos Pro no futuro — sem pagar de novo';

  @override
  String get planProFeature3 => 'Apoie o desenvolvimento do app 💚';

  @override
  String get planProFeatureColor => '🎨 Cor do app personalizada';

  @override
  String get plansComingSoonTitle => 'Em breve no Pro 🚀';

  @override
  String get plansComingSoon1 => '📊 Relatórios avançados';

  @override
  String get plansComingSoon2 => '📄 Exportação avançada (PDF/Excel)';

  @override
  String get plansComingSoon3 => '📥 Importar extrato (CSV/OFX)';

  @override
  String get plansFaqTitle => 'Perguntas frequentes';

  @override
  String get plansFaqQ1 => 'É pagamento único?';

  @override
  String get plansFaqA1 => 'Sim. Você paga uma vez e é seu para sempre — sem assinatura.';

  @override
  String get plansFaqQ2 => 'Perco se trocar de celular?';

  @override
  String get plansFaqA2 => 'Não. Basta entrar com a mesma conta Google e o plano volta.';

  @override
  String get plansFaqQ3 => 'Posso testar antes?';

  @override
  String get plansFaqA3 => 'O app é grátis. O plano só remove anúncios e libera os recursos extras.';

  @override
  String get plansLaunchOffer => '🔥 Oferta de lançamento';

  @override
  String get dashboardRemoveAdsTitle => 'Cansado dos anúncios?';

  @override
  String get dashboardRemoveAdsCta => 'Ver planos';

  @override
  String get settingsAccentColor => 'Cor de destaque';

  @override
  String get settingsAccentColorDesc => 'Personalize a cor do app';

  @override
  String get settingsProBadge => 'Pro';

  @override
  String get gettingStartedTitle => 'Primeiros passos';

  @override
  String gettingStartedProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get gettingStartedDismiss => 'Dispensar';

  @override
  String get gettingStartedTxTitle => 'Registrar 1ª transação';

  @override
  String get gettingStartedBudgetTitle => 'Criar um orçamento';

  @override
  String get gettingStartedRecurringTitle => 'Adicionar conta a pagar';

  @override
  String get gettingStartedGoalTitle => 'Criar uma meta';

  @override
  String get drawerAssistant => 'Assistente';

  @override
  String get assistantTitle => 'Pergunte ao SaldoCerto';

  @override
  String get assistantInputHint => 'Pergunte sobre suas finanças…';

  @override
  String get assistantSendTooltip => 'Enviar';

  @override
  String get assistantDraftTitle => 'Novo lançamento';

  @override
  String get assistantDraftDone => 'Lançado!';

  @override
  String get assistantDraftCancelled => 'Cancelado';

  @override
  String get assistantDraftDescription => 'Descrição';

  @override
  String get assistantDraftCategory => 'Categoria';

  @override
  String get assistantDraftAccount => 'Conta';

  @override
  String get assistantDraftDate => 'Data';

  @override
  String get assistantDraftNoCategory => 'Sem categoria';

  @override
  String get assistantDraftExpense => 'Despesa';

  @override
  String get assistantDraftIncome => 'Receita';

  @override
  String get assistantDraftConfirm => 'Confirmar';

  @override
  String get assistantDraftEdit => 'Editar';

  @override
  String get assistantDraftCancel => 'Cancelar';

  @override
  String get assistantDraftError => 'Não consegui lançar agora. Tente de novo.';

  @override
  String get assistantThinking => 'Pensando…';

  @override
  String get assistantError => 'Não consegui responder agora. Tente novamente.';

  @override
  String get assistantEmptyTitle => 'Pergunte ao SaldoCerto';

  @override
  String get assistantEmptyBody => 'Tire dúvidas sobre seus gastos e saldo. Por exemplo:';

  @override
  String get assistantExample1 => 'Quanto gastei com mercado esse mês?';

  @override
  String get assistantExample2 => 'Qual é o meu saldo?';

  @override
  String get assistantExample3 => 'Neste ritmo, fecho o mês no vermelho?';

  @override
  String get assistantHistory => 'Histórico';

  @override
  String get assistantNewChat => 'Nova conversa';

  @override
  String get assistantHistoryEmpty => 'Nenhuma conversa salva ainda.';

  @override
  String get assistantDeleteChat => 'Apagar conversa';

  @override
  String get assistantDeleteChatConfirm => 'Apagar esta conversa? Esta ação não pode ser desfeita.';

  @override
  String get assistantSuggestions => 'Recomendações';

  @override
  String get assistantSuggestBalance => 'Qual é o meu saldo este mês?';

  @override
  String get assistantSuggestTop => 'Quais foram meus maiores gastos?';

  @override
  String get assistantSuggestForecast => 'Neste ritmo, fecho o mês no vermelho?';

  @override
  String assistantSuggestCategory(String category) {
    return 'Quanto gastei com $category este mês?';
  }

  @override
  String get assistantCopy => 'Copiar resposta';

  @override
  String get assistantCopied => 'Copiado';

  @override
  String get assistantRegenerate => 'Refazer';

  @override
  String get assistantSearch => 'Pesquisar conversas';

  @override
  String get assistantLike => 'Útil';

  @override
  String get assistantDislike => 'Não útil';

  @override
  String get assistantRename => 'Renomear';

  @override
  String get assistantRenameHint => 'Nome da conversa';

  @override
  String get assistantSuggestCompare => 'Como este mês se compara ao anterior?';

  @override
  String assistantSuggestListCategory(String category) {
    return 'Liste minhas compras de $category';
  }

  @override
  String get assistantSuggestLeftover => 'Quanto sobrou para o resto do mês?';

  @override
  String get assistantSuggestBiggest => 'Qual foi minha maior despesa este mês?';

  @override
  String get assistantSuggestForecastMonth => 'Qual a previsão para o fim do mês?';

  @override
  String get assistantSuggestDiff => 'Qual a diferença entre este mês e o passado?';

  @override
  String get assistantSuggestRemaining => 'Quanto ainda me resta para gastar?';

  @override
  String get assistantSuggestTop5 => 'Mostre meus 5 maiores gastos';

  @override
  String get assistantSuggestPace => 'Como fecho o mês se continuar neste ritmo?';

  @override
  String get assistantSuggestCompareSpend => 'Compare meus gastos com os do mês passado';

  @override
  String get assistantSuggestBalanceLeft => 'Quanto me sobra este mês?';

  @override
  String get assistantSuggestTopCategories => 'Quais categorias tiveram os maiores gastos?';

  @override
  String get assistantSuggestNegative => 'Vou terminar o mês no vermelho?';

  @override
  String get reportProblem => 'Reportar um problema';

  @override
  String get reportSend => 'Reportar';

  @override
  String get reportCrashPrompt => 'O app fechou inesperadamente na última vez.';

  @override
  String get reportThanks => 'Abrindo o e-mail para o report…';

  @override
  String get companySwitchTooltip => 'Alternar Pessoal / Empresa';

  @override
  String get companyPersonal => 'Pessoal';

  @override
  String get companyNew => 'Nova empresa';

  @override
  String get companyNameLabel => 'Nome da empresa';

  @override
  String get companyCnpjLabel => 'CNPJ (opcional)';

  @override
  String get companyTaxRegimeLabel => 'Regime tributário';

  @override
  String get companyRegimeNone => 'Não informar';

  @override
  String get companyRegimeMei => 'MEI';

  @override
  String get companyRegimeSimples => 'Simples Nacional';

  @override
  String get companyCreate => 'Criar empresa';

  @override
  String get companyFallbackTitle => 'Empresa';

  @override
  String get companyTabHome => 'Início';

  @override
  String get companyTabEntries => 'Lançamentos';

  @override
  String get companyTabPayablesFull => 'A pagar/receber';

  @override
  String get companyTabPayables => 'A pagar';

  @override
  String get companyTabManage => 'Gestão';

  @override
  String get companyTabCalendar => 'Calendário';

  @override
  String get companyAssistant => 'Assistente';

  @override
  String get companyNoneTitle => 'Nenhuma empresa ainda';

  @override
  String get companyNoneBody => 'Crie a primeira empresa para começar a controlar o caixa.';

  @override
  String get companyNoEntries => 'Nenhum lançamento neste mês.';

  @override
  String get companyNothingPending => 'Nada pendente. 🎉';

  @override
  String companyDueOn(String date) {
    return 'Vence em $date';
  }

  @override
  String get companyNoDueDate => 'Sem vencimento';

  @override
  String get companyMarkReceived => 'Recebido';

  @override
  String get companyMarkPaid => 'Pago';

  @override
  String get companyEntryNew => 'Novo lançamento';

  @override
  String get companyOut => 'Saída';

  @override
  String get companyIn => 'Entrada';

  @override
  String get companyAmount => 'Valor';

  @override
  String get companyDescription => 'Descrição';

  @override
  String get companyIsPayable => 'É conta a pagar/receber (pendente)';

  @override
  String get companySetDueDate => 'Definir vencimento';

  @override
  String get companySave => 'Salvar';

  @override
  String get companyCashFlowTitle => 'Fluxo de caixa do mês';

  @override
  String get companyInflows => 'Entradas';

  @override
  String get companyOutflows => 'Saídas';

  @override
  String get companyOperatingBalance => 'Saldo operacional';

  @override
  String get companyMonthResult => 'Resultado do mês';

  @override
  String get companyMargin => 'Margem';

  @override
  String get companyPayablesTitle => 'Contas a pagar/receber';

  @override
  String get companyNoPending => 'Nenhum lançamento pendente.';

  @override
  String get companyToPay => 'A pagar';

  @override
  String get companyToReceive => 'A receber';

  @override
  String companyBillingTitle(String regime) {
    return 'Faturamento e impostos · $regime';
  }

  @override
  String get companyMonthRevenue => 'Receita do mês';

  @override
  String companyAnnualProjection(String annualized, String ceiling) {
    return 'Projeção anual $annualized de $ceiling';
  }

  @override
  String get companyTaxReserve => 'Reserva de imposto (estimada)';

  @override
  String get companyEstimateDisclaimer => 'Estimativa aproximada — não é cálculo oficial.';

  @override
  String companyCeilingWarning(String pct) {
    return 'Projeção anual em $pct% do teto do regime.';
  }

  @override
  String companyCeilingExceeded(String pct) {
    return 'Projeção anual acima do teto do regime ($pct%).';
  }

  @override
  String get companyMembersTitle => 'Membros';

  @override
  String get companyRoleOwner => 'Dono';

  @override
  String get companyRoleAdmin => 'Administrador';

  @override
  String get companyRoleMember => 'Colaborador';

  @override
  String get companyRoleFinanceiro => 'Financeiro';

  @override
  String get companyRoleGestor => 'Gestor';

  @override
  String get companyMemberEditTitle => 'Editar membro';

  @override
  String get companyMemberRoleLabel => 'Papel';

  @override
  String get companyMemberManagerLabel => 'Aprovador';

  @override
  String get companyMemberManagerNone => 'Dono ou administrador';

  @override
  String get companyMemberCostCenterLabel => 'Centro de custo';

  @override
  String get companyMemberApprovalLimitLabel => 'Alçada de aprovação';

  @override
  String get companyMemberApprovalLimitHint => 'Vazio = sem limite';

  @override
  String get companyMemberSaved => 'Membro atualizado';

  @override
  String get companyCostCentersTitle => 'Centros de custo';

  @override
  String get companyCostCenterNew => 'Novo centro de custo';

  @override
  String get companyCostCenterEdit => 'Editar centro de custo';

  @override
  String get companyCostCenterNameLabel => 'Nome';

  @override
  String get companyCostCenterCodeLabel => 'Código (opcional)';

  @override
  String get companyCostCenterKindLabel => 'Tipo';

  @override
  String get companyCostCenterKindDepartment => 'Departamento';

  @override
  String get companyCostCenterKindProject => 'Projeto';

  @override
  String get companyCostCenterBudgetLabel => 'Orçamento mensal (opcional)';

  @override
  String get companyCostCenterActiveLabel => 'Ativo';

  @override
  String get companyCostCenterInactive => 'Inativo';

  @override
  String get companyCostCenterEmpty => 'Nenhum centro de custo cadastrado';

  @override
  String get companyCostCenterDeleteConfirm =>
      'Excluir este centro de custo? Os lançamentos existentes ficam sem alocação.';

  @override
  String get companyCostCenterNone => 'Sem centro de custo';

  @override
  String get companyCostCenterRequired => 'Selecione um centro de custo';

  @override
  String get companyAccessModeTitle => 'Hierarquia e aprovação';

  @override
  String get companyAccessModeFlat => 'Todos veem tudo';

  @override
  String get companyAccessModeFlatDesc => 'Qualquer membro lê e lança em toda a empresa.';

  @override
  String get companyAccessModeHierarchy => 'Por papel e chefia';

  @override
  String get companyAccessModeHierarchyDesc => 'O colaborador vê só o que lançou, e as despesas passam por aprovação.';

  @override
  String get companyRequireCostCenterLabel => 'Exigir centro de custo';

  @override
  String get companyRequireCostCenterDesc => 'Nenhum lançamento pode ser salvo sem alocação.';

  @override
  String get companyApprovalsTitle => 'Aprovações';

  @override
  String get companyApprovalsEmpty => 'Nada aguardando sua aprovação';

  @override
  String get companyApprovalApprove => 'Aprovar';

  @override
  String get companyApprovalReject => 'Recusar';

  @override
  String get companyApprovalMarkPaid => 'Marcar como paga';

  @override
  String get companyApprovalSubmit => 'Enviar para aprovação';

  @override
  String get companyApprovalRejectTitle => 'Recusar despesa';

  @override
  String get companyApprovalRejectReasonLabel => 'Motivo da recusa';

  @override
  String get companyApprovalApproved => 'Despesa aprovada';

  @override
  String get companyApprovalRejected => 'Despesa recusada';

  @override
  String get companyApprovalPaid => 'Despesa marcada como paga';

  @override
  String get companyApprovalSubmitted => 'Enviada para aprovação';

  @override
  String get companyApprovalStatusDraft => 'Rascunho';

  @override
  String get companyApprovalStatusSubmitted => 'Em aprovação';

  @override
  String get companyApprovalStatusApproved => 'Aprovada';

  @override
  String get companyApprovalStatusRejected => 'Recusada';

  @override
  String get companyApprovalStatusPaid => 'Paga';

  @override
  String get companyApprovalHistoryTitle => 'Histórico';

  @override
  String get companyMyExpensesTitle => 'Minhas despesas';

  @override
  String get companyMyExpensesEmpty => 'Você não tem despesas em aprovação';

  @override
  String get companyYou => '(você)';

  @override
  String get companyGenerateInvite => 'Gerar convite';

  @override
  String get companyInviteCodeTitle => 'Código de convite';

  @override
  String get companyInviteCodeHint => 'Compartilhe este código. Ele expira em 7 dias.';

  @override
  String get companyCopyCode => 'Copiar código';

  @override
  String get companyCodeCopied => 'Código copiado.';

  @override
  String get companyLeave => 'Sair da empresa';

  @override
  String get companyLeaveConfirm => 'Sair desta empresa? Você perderá o acesso aos dados dela.';

  @override
  String get companyJoinByCode => 'Entrar com código';

  @override
  String get companyJoinTitle => 'Entrar em uma empresa';

  @override
  String get companyJoinCodeLabel => 'Código do convite';

  @override
  String get companyJoin => 'Entrar';

  @override
  String get companyJoined => 'Você entrou na empresa.';

  @override
  String get companyInviteInvalid => 'Convite inválido ou expirado.';

  @override
  String get companyCategories => 'Categorias';

  @override
  String get companyNewCategory => 'Nova categoria';

  @override
  String get companyCategoryName => 'Nome da categoria';

  @override
  String get companyNoCategories => 'Nenhuma categoria ainda.';

  @override
  String get companyNoCategory => 'Sem categoria';

  @override
  String get companyCategoryLabel => 'Categoria (opcional)';

  @override
  String get companyDelete => 'Excluir';

  @override
  String get companyEditEntry => 'Editar lançamento';

  @override
  String get companyOverduePayable => 'Vencidas a pagar';

  @override
  String get companyOverdueReceivable => 'Vencidas a receber';

  @override
  String get companyDeleteEntry => 'Excluir este lançamento? Esta ação não pode ser desfeita.';

  @override
  String get companyEntryDeleted => 'Lançamento excluído.';

  @override
  String get companyInviteByEmail => 'Convidar por e-mail';

  @override
  String get companyInviteEmailLabel => 'E-mail do convidado';

  @override
  String get companyInviteSent => 'Convite enviado por e-mail.';

  @override
  String get companyRecurring => 'Recorrentes';

  @override
  String get companyReports => 'Relatórios';

  @override
  String get companyMembers => 'Membros';

  @override
  String get companySettings => 'Configurações da empresa';

  @override
  String get companySwitchCompany => 'Trocar empresa';

  @override
  String get companyComingSoon => 'Em breve';

  @override
  String get companySettingsSaved => 'Empresa atualizada.';

  @override
  String get companyOnlyOwnerEdit => 'Apenas o proprietário ou administrador pode editar os dados da empresa.';

  @override
  String get companyRecurringNew => 'Nova recorrência';

  @override
  String get companyRecurringNameLabel => 'Nome';

  @override
  String get companyRecurringEmpty => 'Nenhuma conta recorrente ainda.';

  @override
  String get companyRecurringDueDay => 'Dia de vencimento';

  @override
  String get companyRecurringGenerate => 'Gerar lançamentos do mês';

  @override
  String get companyRecurringNothing => 'Nada a gerar neste mês.';

  @override
  String get companyRecurringGeneratedOk => 'Lançamentos do mês gerados.';

  @override
  String get companyDreTitle => 'DRE (gerencial)';

  @override
  String get companyDreGrossRevenue => 'Receita bruta';

  @override
  String get companyDreExpenses => 'Despesas';

  @override
  String get companyDreResult => 'Resultado';

  @override
  String get companyDreEmpty => 'Sem lançamentos no mês.';

  @override
  String get companyDreTaxNote => 'Impostos não deduzidos — estimativa no painel da empresa.';

  @override
  String get companyCnaeLabel => 'CNAE (opcional)';

  @override
  String get companyEmailLabel => 'E-mail da empresa (opcional)';

  @override
  String get companyPhoneLabel => 'Telefone (opcional)';

  @override
  String get companyLogoTitle => 'Logo da empresa';

  @override
  String get companyLogoChange => 'Alterar logo';

  @override
  String get companyLogoPresets => 'Ícones prontos';

  @override
  String get companyLogoUpload => 'Enviar foto';

  @override
  String get companyLogoHint => 'JPG, PNG ou WebP, até 5 MB. A imagem é reduzida antes do envio.';

  @override
  String get companyLogoRemove => 'Remover logo';

  @override
  String get companyLogoSaved => 'Logo atualizado.';

  @override
  String get companyLogoTooLarge => 'A imagem passa de 5 MB. Escolha uma menor.';

  @override
  String get companyMonthlyDas => 'DAS mensal (estimativa)';

  @override
  String get companyPaymentMethod => 'Forma de pagamento';

  @override
  String get companyPaymentNone => 'Não informar';

  @override
  String get companyProLabore => 'Pró-labore';

  @override
  String get companyProLaboreIncluded => 'Pró-labore (incluído)';

  @override
  String get companyEditCategory => 'Editar categoria';

  @override
  String get companyCategoryLimitField => 'Limite mensal (opcional)';

  @override
  String companyCategoryLimit(String value) {
    return 'Limite: $value';
  }

  @override
  String get companyCashFlowProjectionTitle => 'Fluxo de caixa projetado';

  @override
  String get companyCashFlowOverdue => 'Vencidos';

  @override
  String get companyCashFlowNext7 => 'Próximos 7 dias';

  @override
  String get companyCashFlowNext30 => '8 a 30 dias';

  @override
  String get companyCashFlowLater => 'Após 30 dias';

  @override
  String get companyCashFlowNoDate => 'Sem vencimento';

  @override
  String get companyCashFlowNet => 'Saldo projetado';

  @override
  String get companyCashFlowNote => 'Estimativa com base nos lançamentos pendentes.';

  @override
  String get companyAssistantHint => 'Pergunte sobre a empresa…';

  @override
  String get companyAssistantError => 'Não consegui responder agora. Tente de novo.';

  @override
  String get companyAssistantEmpty => 'Pergunte sobre o caixa, as contas e os gastos da empresa.';

  @override
  String get companyAssistantQ1 => 'Qual o resultado do mês?';

  @override
  String get companyAssistantQ2 => 'Quanto tenho a pagar?';

  @override
  String get companyAssistantQ3 => 'Quanto tenho a receber?';

  @override
  String get companyAssistantQ4 => 'Quais meus maiores gastos?';

  @override
  String get companyArchive => 'Arquivar empresa';

  @override
  String get companyDangerZone => 'Zona de perigo';

  @override
  String get companyArchiveConfirmTitle => 'Arquivar empresa?';

  @override
  String get companyArchiveConfirmBody =>
      'A empresa sairá das listas de todos os participantes. Os dados são preservados, mas o acesso é encerrado.';

  @override
  String companyArchiveTypeName(String name) {
    return 'Digite \"$name\" para confirmar';
  }

  @override
  String get companyArchived => 'Empresa arquivada.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get drawerSectionTools => 'Ferramentas';

  @override
  String get drawerCalculators => 'Calculadoras';

  @override
  String get calcTitle => 'Calculadoras';

  @override
  String get calcTabShelf => 'Mercado';

  @override
  String get calcTabFuel => 'Combustível';

  @override
  String get calcDimensionMass => 'Peso';

  @override
  String get calcDimensionVolume => 'Volume';

  @override
  String get calcDimensionCount => 'Unidade';

  @override
  String get calcProductA => 'Produto A';

  @override
  String get calcProductB => 'Produto B';

  @override
  String get calcPrice => 'Preço';

  @override
  String get calcQuantity => 'Quantidade';

  @override
  String get calcUnitGram => 'g';

  @override
  String get calcUnitKilogram => 'kg';

  @override
  String get calcUnitMilliliter => 'ml';

  @override
  String get calcUnitLiter => 'L';

  @override
  String get calcUnitCount => 'un';

  @override
  String get calcPer100g => 'por 100 g';

  @override
  String get calcPerKg => 'por kg';

  @override
  String get calcPer100ml => 'por 100 ml';

  @override
  String get calcPerLiter => 'por litro';

  @override
  String get calcPerUnit => 'por unidade';

  @override
  String get calcShelfIdle => 'Preencha preço e quantidade dos dois produtos para comparar.';

  @override
  String calcShelfWinner(String product, String percent, String reference) {
    return '$product sai $percent mais barato $reference';
  }

  @override
  String calcShelfTie(String reference) {
    return 'Empate: os dois custam o mesmo $reference';
  }

  @override
  String calcShelfSaved(String amount, String quantity) {
    return 'Economia de $amount na embalagem de $quantity';
  }

  @override
  String get calcErrorInvalidNumber => 'Número inválido';

  @override
  String get calcErrorNonPositive => 'Informe um valor maior que zero';

  @override
  String get calcErrorIncompatibleUnits => 'Unidades incompatíveis';

  @override
  String get calcInvalidHint => 'Corrija o campo destacado para ver o resultado.';

  @override
  String get calcHowTitle => 'Como é calculado?';

  @override
  String get calcShelfHowBody =>
      'Dividimos o preço de cada produto pela quantidade e comparamos o custo na mesma medida (por 100 g, kg, 100 ml, litro ou unidade). A porcentagem mostra quanto o mais barato custa a menos que o mais caro.';

  @override
  String get calcFuelModeEthanol => 'Etanol × Gasolina';

  @override
  String get calcFuelModeGrades => 'Comum × Aditivada';

  @override
  String get calcEthanolPrice => 'Etanol (litro)';

  @override
  String get calcGasolinePrice => 'Gasolina (litro)';

  @override
  String get calcUseMyCar => 'Usar o consumo do meu carro';

  @override
  String get calcUseMyCarHint => 'Mais preciso que a regra dos 70%';

  @override
  String get calcEthanolKmPerLiter => 'Etanol (km/l)';

  @override
  String get calcGasolineKmPerLiter => 'Gasolina (km/l)';

  @override
  String get calcFuelIdle => 'Informe os preços por litro para comparar.';

  @override
  String get calcFuelGoEthanol => 'Abasteça com etanol';

  @override
  String get calcFuelGoGasoline => 'Abasteça com gasolina';

  @override
  String get calcFuelEither => 'Tanto faz';

  @override
  String calcFuelSavings(String percent) {
    return 'Sai $percent mais barato por km rodado';
  }

  @override
  String calcFuelEitherBody(String percent) {
    return 'A diferença por km rodado é de só $percent.';
  }

  @override
  String calcFuelRatio(String ratio, String threshold) {
    return 'Etanol custa $ratio da gasolina (limite: $threshold)';
  }

  @override
  String calcFuelCostPerKm(String ethanol, String gasoline) {
    return 'Custo por km: etanol $ethanol · gasolina $gasoline';
  }

  @override
  String get calcFuelSwappedWarning => 'Confira o consumo: o etanol costuma render menos km/l que a gasolina.';

  @override
  String get calcFuelHowBody =>
      'Pela regra padrão, o etanol compensa quando custa até 70% da gasolina, porque rende cerca de 30% menos por litro. Com o consumo do seu carro, o limite passa a ser km/l do etanol ÷ km/l da gasolina.';

  @override
  String get calcRegularPrice => 'Gasolina comum (litro)';

  @override
  String get calcPremiumPrice => 'Gasolina aditivada (litro)';

  @override
  String get calcTankLiters => 'Tanque (litros)';

  @override
  String get calcTankHint => 'Opcional: para calcular o tanque cheio';

  @override
  String get calcGradesIdle => 'Informe o preço da comum e da aditivada.';

  @override
  String calcGradesPremiumMore(String percent) {
    return 'A aditivada custa $percent a mais';
  }

  @override
  String calcGradesPremiumLess(String percent) {
    return 'A aditivada está $percent mais barata';
  }

  @override
  String get calcGradesTie => 'Mesmo preço por litro';

  @override
  String calcGradesPerLiter(String amount) {
    return '$amount de diferença por litro';
  }

  @override
  String calcGradesTank(String liters, String amount) {
    return 'Tanque de $liters L: $amount de diferença';
  }

  @override
  String calcGradesTankTotals(String regular, String premium) {
    return 'Comum $regular · Aditivada $premium';
  }

  @override
  String get calcGradesHowBody =>
      'Comparamos o preço por litro das duas e multiplicamos a diferença pela capacidade do tanque para mostrar quanto a mais (ou a menos) você paga para encher.';

  @override
  String get calcExportExpense => 'Registrar como despesa';

  @override
  String get calcExportShoppingList => 'Adicionar à lista de compras';

  @override
  String get calcExpenseShelf => 'Compra no mercado';

  @override
  String calcExpenseFuel(String fuel) {
    return 'Abastecimento ($fuel)';
  }

  @override
  String get calcFuelEthanol => 'etanol';

  @override
  String get calcFuelGasoline => 'gasolina';

  @override
  String get calcFuelRegular => 'gasolina comum';

  @override
  String get calcFuelPremium => 'gasolina aditivada';

  @override
  String calcExpenseSaved(String description, String amount) {
    return '$description · economia de $amount';
  }
}
