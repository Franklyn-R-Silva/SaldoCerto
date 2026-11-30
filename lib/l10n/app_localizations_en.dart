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
  String get commonGotIt => 'Got it';

  @override
  String get dashboardForecastTitle => 'Month projection';

  @override
  String get dashboardForecastLeftoverLabel => 'Projected leftover by month end, at this pace';

  @override
  String get dashboardForecastShortfallLabel => 'Projected shortfall by month end, at this pace';

  @override
  String dashboardForecastFooter(int days, String spend) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'Last day of the month',
    );
    return '$_temp0 · projected spend $spend';
  }

  @override
  String get infoForecastTitle => 'How is the projection made?';

  @override
  String get infoForecastBody =>
      'We take your variable spending so far, keep the same pace to month end and add the fixed bills. It\'s an estimate — ease off and you\'ll have more left.';

  @override
  String get infoHintLabel => 'Help';

  @override
  String get infoSpentTodayTitle => 'Spent today';

  @override
  String get infoSpentTodayBody =>
      'Only the expenses logged today. Helps you track the day and avoid blowing the budget before month-end.';

  @override
  String get infoSpentWeekTitle => 'Spent this week';

  @override
  String get infoSpentWeekBody =>
      'The expenses from the recent days of this week. Useful to spot heavier weeks and adjust the rest of the month.';

  @override
  String get infoBudgetsByCategoryTitle => 'What is a category budget?';

  @override
  String get infoBudgetsByCategoryBody =>
      'The monthly spending limit you set per category (Food, Transport…). The bar shows how much you\'ve used. Past 100% you get a warning — but you can still spend if needed.';

  @override
  String get infoSpendingByCategoryTitle => 'Spending by category';

  @override
  String get infoSpendingByCategoryBody =>
      'The chart shows where your money went this month — which category weighed most. A quick way to see where to cut.';

  @override
  String get infoTrendTitle => 'Recent-months trend';

  @override
  String get infoTrendBody =>
      'Income and expenses of the last months side by side. Helps you see whether you\'re saving, spending more, or steady over time.';

  @override
  String get infoCreditCardsTitle => 'Invoice vs. card limit';

  @override
  String get infoCreditCardsBody =>
      'The invoice is what you\'ve spent in the current cycle. The limit is the ceiling your bank allows. A low invoice can still leave limit available — they\'re different.';

  @override
  String get infoTotalBudgetedTitle => 'What is \'total budgeted\'?';

  @override
  String get infoTotalBudgetedBody =>
      'The sum of all the limits you set across categories. Below your income means money still to allocate; above it means your budgets exceed what you earn.';

  @override
  String get infoRecurringFixedTitle => 'What are fixed bills?';

  @override
  String get infoRecurringFixedBody =>
      'Expenses that repeat every month with a known amount (rent, internet, gym). Logging them as recurring keeps them in your balance without re-entering each time.';

  @override
  String get infoRecurringIncomeTitle => 'Recurring income';

  @override
  String get infoRecurringIncomeBody =>
      'Income that repeats monthly (salary, fixed bonus, recurring freelance). Logging all of it gives a real picture of what comes in and improves your balance.';

  @override
  String get infoMonthlyHistoryTitle => 'Monthly history';

  @override
  String get infoMonthlyHistoryBody =>
      'A list of your months with each one\'s total. Tap a month for the detail. Use it to compare periods and spot long-term trends.';

  @override
  String get infoInsightsTitle => 'What are insights?';

  @override
  String get infoInsightsBody =>
      'Automatic analyses of your money: the app spots patterns (a category that spiked, income that dropped, an unusual expense) and flags them so you can decide better.';

  @override
  String get infoBalanceTitle => 'What is the balance?';

  @override
  String get infoBalanceBody =>
      'It\'s how much is left for you to spend this month. It starts from your income and goes down as you log fixed bills and expenses. If it turns red, you spent more than you earned this month.';

  @override
  String get info503020Title => 'What is the 50/30/20 method?';

  @override
  String get info503020Body =>
      'A simple rule for splitting income: 50% for Needs (rent, groceries, bills), 30% for Wants (leisure, shopping) and 20% for Savings. The bars show how much of each part you have used against the target.';

  @override
  String get infoUnbudgetedTitle => 'What is \'free to budget\'?';

  @override
  String get infoUnbudgetedBody =>
      'It\'s the part of your salary you haven\'t yet assigned to any category. The goal is to get close to zero — every real with a purpose. If it goes negative, the limits you set add up to more than you earn.';

  @override
  String get infoCategoryLimitTitle => 'What is the monthly limit?';

  @override
  String get infoCategoryLimitBody =>
      'It\'s the cap you choose for spending in that category during the month (its \'budget\'). Leave it blank if you don\'t want a cap. The app warns you when you get close to or pass it.';

  @override
  String get infoRolloverTitle => 'What is rollover?';

  @override
  String get infoRolloverBody =>
      'If you spend less than the limit in a month, the leftover carries into the next month and increases the available limit. Useful for spending that varies, like gifts or car maintenance.';

  @override
  String get infoEmergencyTitle => 'What is the emergency fund?';

  @override
  String get infoEmergencyBody =>
      'It\'s money set aside only for the unexpected — losing your income, a medical emergency. The classic advice is to save 3 to 6 months of your expenses. The app shows how many months you already have saved.';

  @override
  String get infoInvoiceTitle => 'Why does the purchase go on this invoice?';

  @override
  String get infoInvoiceBody =>
      'On a credit card the money doesn\'t leave right away: the purchase goes on the open invoice. If you buy after the closing day, it lands on next month\'s invoice — so the amount counts in the month the invoice closes, not on the purchase day.';

  @override
  String get infoFixedBillsTitle => 'Fixed bills × Expenses';

  @override
  String get infoFixedBillsBody =>
      'Fixed bills are expenses that repeat every month (rent, subscriptions). Expenses are the day-to-day purchases you log one by one. Both, added together, come out of your income to form the month\'s balance.';

  @override
  String get infoSavingsRateTitle => 'What is the savings rate?';

  @override
  String get infoSavingsRateBody =>
      'It\'s the percentage of your income left after expenses in the period. The higher, the better — a healthy target is to save around 20%.';

  @override
  String get infoTransferTitle => 'What is a transfer?';

  @override
  String get infoTransferBody =>
      'It\'s moving money between your own wallets or accounts (e.g. from checking to savings). It\'s neither income nor an expense, so it doesn\'t change the month\'s balance.';

  @override
  String get infoBucketPerCategoryTitle => 'Group in 50/30/20';

  @override
  String get infoBucketPerCategoryBody =>
      'Choose whether this category is a Need, a Want or Savings. That\'s how the method knows which of the three groups to add its spending to.';

  @override
  String get budgetBucketSectionLabel => 'Group in the 50/30/20 method';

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
  String get commonUndo => 'Undo';

  @override
  String get quickAddSaveFavorite => 'Save as favorite';

  @override
  String get quickAddSaveFavoriteDesc => 'Shows up in the quick-entry strip';

  @override
  String get quickAddFavorite => 'Favorite';

  @override
  String quickAddLogged(String label) {
    return 'Logged: $label';
  }

  @override
  String get quickAddRemoveTitle => 'Remove favorite';

  @override
  String quickAddRemoveBody(String label) {
    return 'Remove the favorite \"$label\"?';
  }

  @override
  String get monthPickerTitle => 'Select month';

  @override
  String get monthPickerThisMonth => 'This month';

  @override
  String get quickActionAdd => 'New transaction';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsPrivacyMode => 'Privacy Mode';

  @override
  String get settingsPrivacyModeDesc => 'Hides balances and amounts on every screen';

  @override
  String get settingsAppLock => 'App lock';

  @override
  String get settingsAppLockDesc => 'Requires biometrics when opening and returning to the app';

  @override
  String get settingsAppLockUnavailable => 'Biometrics unavailable on this device';

  @override
  String get biometricPromptTitle => 'Protect your data?';

  @override
  String get biometricPromptMessage =>
      'Turn on biometric lock to require your fingerprint or face every time you open SaldoCerto. You can change this later in Settings › Privacy.';

  @override
  String get biometricPromptEnable => 'Enable lock';

  @override
  String get biometricPromptNotNow => 'Not now';

  @override
  String get biometricPromptEnabled => 'App lock enabled. 🔒';

  @override
  String get lockScreenPrompt => 'Authenticate to access SaldoCerto';

  @override
  String get lockScreenUnlock => 'Unlock';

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
  String get settingsHelpSection => 'Help';

  @override
  String get tutorialMenuTitle => 'Menu';

  @override
  String get tutorialMenuDesc => 'Tap here to open the menu with your profile, reports, settings and more.';

  @override
  String get tutorialHideBalanceTitle => 'Hide values';

  @override
  String get tutorialHideBalanceDesc => 'Hide your balances and amounts with a tap — great for public places.';

  @override
  String get tutorialTabDashboardTitle => 'Home';

  @override
  String get tutorialTabDashboardDesc => 'Your financial overview: available balance, spending and the month\'s chart.';

  @override
  String get tutorialTabTransactionsTitle => 'Transactions';

  @override
  String get tutorialTabTransactionsDesc => 'View and search all of your income and expenses.';

  @override
  String get tutorialTabBudgetTitle => 'Budget';

  @override
  String get tutorialTabBudgetDesc => 'Organize spending by category and track your limits.';

  @override
  String get tutorialTabBillsTitle => 'Recurring Bills';

  @override
  String get tutorialTabBillsDesc => 'Add recurring bills and get reminders before they are due.';

  @override
  String get tutorialAddTitle => 'Add';

  @override
  String get tutorialAddDesc => 'Tap + to quickly record a new income or expense.';

  @override
  String get tutorialWelcomeTitle => 'Welcome to SaldoCerto!';

  @override
  String get tutorialWelcomeDesc => 'Let\'s take a quick tour of the app\'s main screens. You can skip anytime.';

  @override
  String get tutorialDoneTitle => 'All set!';

  @override
  String get tutorialDoneDesc => 'Use this bar to move between Home, Transactions, Budget and Bills. Enjoy!';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialPrevious => 'Back';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialGotIt => 'Got it';

  @override
  String get tutorialPageTransactionsTitle => 'Transactions';

  @override
  String get tutorialPageTransactionsP1 => 'This is where all your income and expenses for the month live.';

  @override
  String get tutorialPageTransactionsP2 => 'Tap + to add one; swipe an item to edit or delete it.';

  @override
  String get tutorialPageBudgetTitle => 'Category budget';

  @override
  String get tutorialPageBudgetP1 => 'Create categories with a color, icon and monthly limit.';

  @override
  String get tutorialPageBudgetP2 => 'Track how much you\'ve spent in each and avoid going over.';

  @override
  String get tutorialPageBillsTitle => 'Recurring bills';

  @override
  String get tutorialPageBillsP1 => 'Add recurring bills and income with their due day.';

  @override
  String get tutorialPageBillsP2 => 'Get reminders and keep your monthly balance on track.';

  @override
  String get tutorialPageReportsTitle => 'Reports';

  @override
  String get tutorialPageReportsP1 => 'See how spending and income evolve over the months.';

  @override
  String get tutorialPageReportsP2 => 'Compare periods to understand where your money goes.';

  @override
  String get tutorialPageGoalsTitle => 'Savings goals';

  @override
  String get tutorialPageGoalsP1 => 'Set goals and an amount to save for each one.';

  @override
  String get tutorialPageGoalsP2 => 'Track progress and the estimate of when you\'ll reach them.';

  @override
  String get tutorialPageWalletsTitle => 'Wallets';

  @override
  String get tutorialPageWalletsP1 => 'Organize your money by account or wallet.';

  @override
  String get tutorialPageWalletsP2 => 'See the real balance of each and the consolidated total.';

  @override
  String get helpTitle => 'Help Center';

  @override
  String get helpSubtitle => 'Get answers and learn how to use every feature of SaldoCerto.';

  @override
  String get helpAiTitle => 'Ask the AI';

  @override
  String get helpAiSubtitle => 'Ask how to use the app: where things are, how to do something, what each part is.';

  @override
  String get helpAiHint => 'e.g. how do I export my data?';

  @override
  String get helpAiError => 'Couldn\'t answer right now. Try again or check the guides below.';

  @override
  String helpOpenScreen(String screen) {
    return 'Open $screen';
  }

  @override
  String get helpSearchHint => 'Search help and features';

  @override
  String get helpFaqSection => 'Frequently asked questions';

  @override
  String get helpGuideSection => 'Feature guide';

  @override
  String get helpPageTutorialsSection => 'Page tutorials';

  @override
  String get helpReplayTutorial => 'Replay interactive tutorial';

  @override
  String helpNoResults(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get helpFaqSalaryQ => 'How do I set my salary?';

  @override
  String get helpFaqSalaryA =>
      'On first launch the app asks for your monthly salary. You can change it anytime from the menu, under Profile. It\'s the basis for your monthly balance.';

  @override
  String get helpFaqBalanceQ => 'What is the \"balance\"?';

  @override
  String get helpFaqBalanceA =>
      'It\'s how much of your salary is left this month: we take the salary, add income and subtract expenses and bills for the period. It\'s shown prominently on the Home screen.';

  @override
  String get helpFaqCategoriesQ => 'How do I create and organize categories?';

  @override
  String get helpFaqCategoriesA =>
      'On the Budget tab you create categories (e.g. Groceries, Transport), pick a color and icon, and set a spending limit. The app shows how much of each has been used.';

  @override
  String get helpFaqAddTxQ => 'How do I log income or an expense?';

  @override
  String get helpFaqAddTxA =>
      'Tap the + button on the Home or Transactions tabs, choose income or expense, and enter the amount, category, date and a description. You can edit or delete it later.';

  @override
  String get helpFaqRecurringQ => 'How do recurring bills work?';

  @override
  String get helpFaqRecurringA =>
      'On the Bills tab you register expenses that repeat every month (rent, subscriptions) with their due day. The app can remind you before each due date.';

  @override
  String get helpFaqWalletsQ => 'What are wallets/accounts?';

  @override
  String get helpFaqWalletsA =>
      'In Wallets (from the menu) you split your money by source — checking, cash, savings — and link each transaction to one so you can track balances separately.';

  @override
  String get helpFaqGoalsQ => 'How do I use savings goals?';

  @override
  String get helpFaqGoalsA =>
      'In Goals (from the menu) you set a target amount and deadline, log contributions and follow a progress bar with an estimate of when you\'ll reach it.';

  @override
  String get helpFaqNotificationsQ => 'How do I enable reminders?';

  @override
  String get helpFaqNotificationsA =>
      'In Settings you turn on due-bill reminders, the daily summary and budget-overrun alerts, choosing the times. You must allow notifications on your device.';

  @override
  String get helpFaqPrivacyQ => 'How do I hide my amounts?';

  @override
  String get helpFaqPrivacyA =>
      'Tap the eye icon at the top of the Home screen to hide all balances and amounts — handy in public places. Tap it again to show them.';

  @override
  String get helpFaqLanguageQ => 'Can I change the language and currency?';

  @override
  String get helpFaqLanguageA =>
      'Yes. In Settings you choose the language (Portuguese, English or Spanish) and the currency used to display amounts.';

  @override
  String get helpFaqReportsQ => 'Where do I see reports and the calendar?';

  @override
  String get helpFaqReportsA =>
      'From the menu you\'ll find Reports (charts by period and category), Calendar (transactions by day) and Insights (automatic tips about your spending).';

  @override
  String get helpFaqSecurityQ => 'Is my data safe?';

  @override
  String get helpFaqSecurityA =>
      'Your data lives in your protected account and only you can access it. You can change your password or delete your account and all data anytime in Settings.';

  @override
  String get helpGuideDashboardTitle => 'Home (dashboard)';

  @override
  String get helpGuideDashboardBody =>
      'Shows the month\'s available balance, total spent and a chart of spending by category. Use the arrows to switch months and the eye icon to hide amounts.';

  @override
  String get helpGuideTransactionsTitle => 'Transactions';

  @override
  String get helpGuideTransactionsBody =>
      'Lists all your income and expenses for the month. Tap + to add one, use search to find an entry, and tap an item to edit or delete it.';

  @override
  String get helpGuideBudgetTitle => 'Budget and categories';

  @override
  String get helpGuideBudgetBody =>
      'Create categories with a color, icon and spending limit. Track how much each has used and get an alert when a limit is exceeded.';

  @override
  String get helpGuideRecurringTitle => 'Recurring bills';

  @override
  String get helpGuideRecurringBody =>
      'Register expenses that repeat every month with their due day. Turn on reminders to be warned before each bill is due.';

  @override
  String get helpGuideWalletsTitle => 'Wallets';

  @override
  String get helpGuideWalletsBody =>
      'Split your money by source (checking, cash, savings). Link each transaction to a wallet to track balances independently.';

  @override
  String get helpGuideGoalsTitle => 'Savings goals';

  @override
  String get helpGuideGoalsBody =>
      'Set targets with an amount and deadline, log contributions and follow the progress with an estimate of when you\'ll reach each goal.';

  @override
  String get helpGuideReportsTitle => 'Reports, calendar and insights';

  @override
  String get helpGuideReportsBody =>
      'Analyze spending with charts by period and category, see transactions day by day in the calendar, and get automatic tips about your financial habits.';

  @override
  String get helpGuideNotificationsTitle => 'Notifications';

  @override
  String get helpGuideNotificationsBody =>
      'Turn on due-bill reminders, the daily summary and budget-overrun alerts in Settings, choosing the time for each.';

  @override
  String get helpGuidePrivacyTitle => 'Privacy and security';

  @override
  String get helpGuidePrivacyBody =>
      'Hide amounts with a tap on the eye icon. In Settings you can change your password or permanently delete your account and all data.';

  @override
  String get helpGuideSettingsTitle => 'Settings and account';

  @override
  String get helpGuideSettingsBody =>
      'Adjust language, currency, theme and notifications, replay this tutorial and manage your account. The side menu gives access to every screen in the app.';

  @override
  String get settingsAppearanceDesc => 'Light, dark or system theme';

  @override
  String get settingsNotificationsDesc => 'Bill reminders, daily summary and alerts';

  @override
  String get settingsRegionTitle => 'Language and currency';

  @override
  String get settingsRegionDesc => 'App language and the currency shown';

  @override
  String get settingsPrivacySectionDesc => 'Hide your balances and amounts';

  @override
  String get settingsHelpDesc => 'Help center and tutorial';

  @override
  String get settingsAccountDesc => 'Password and account deletion';

  @override
  String get dataManagementTitle => 'Backup & restore';

  @override
  String get dataManagementDesc => 'Export or restore your data';

  @override
  String get dataExportTitle => 'Export data';

  @override
  String get dataExportDesc => 'Save a backup (JSON) of everything';

  @override
  String get dataExportCsvTitle => 'Export transactions (CSV)';

  @override
  String get dataExportCsvDesc => 'Spreadsheet of your transactions (Excel/Sheets)';

  @override
  String get dataExportCsvShareText => 'My SaldoCerto transactions';

  @override
  String get dataCsvDate => 'Date';

  @override
  String get dataCsvDescription => 'Description';

  @override
  String get dataCsvCategory => 'Category';

  @override
  String get dataCsvAccount => 'Account';

  @override
  String get dataCsvType => 'Type';

  @override
  String get dataCsvAmount => 'Amount';

  @override
  String get dataCsvTags => 'Tags';

  @override
  String get dataCsvTypeIncome => 'Income';

  @override
  String get dataCsvTypeExpense => 'Expense';

  @override
  String get dataExportShareText => 'SaldoCerto backup';

  @override
  String get dataExportEmpty => 'Nothing to export yet.';

  @override
  String get dataImportTitle => 'Restore data';

  @override
  String get dataImportDesc => 'Import from a backup (paste the JSON)';

  @override
  String get dataImportPasteTitle => 'Restore backup';

  @override
  String get dataImportPasteWarning =>
      'This merges the backup\'s data into your current account (by id). Requires a connection.';

  @override
  String get dataImportPasteHint => 'Paste the backup file\'s content here';

  @override
  String get dataImportRestore => 'Restore';

  @override
  String dataImportSuccess(int count) {
    return '$count items restored.';
  }

  @override
  String get dataImportInvalid => 'Invalid backup. Check the pasted content.';

  @override
  String get settingsPasswordGoogleTitle => 'Signed in with Google';

  @override
  String get settingsPasswordGoogleDesc =>
      'You signed in with Google — your password is managed by your Google Account.';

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
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Sign in to organize your balance.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordRequired => 'Enter your password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authForgotPassword => 'Forgot my password';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authNoAccountSignUp => 'Don\'t have an account? Sign up';

  @override
  String get authEmailRequired => 'Enter your email';

  @override
  String get authEmailInvalid => 'Invalid email';

  @override
  String get authSignupTitle => 'Create account';

  @override
  String get authSignupSubtitle => 'Start organizing your financial life.';

  @override
  String get authNameLabel => 'Name';

  @override
  String get authNameRequired => 'Enter your name';

  @override
  String get authPasswordMinHelper => 'Minimum of 6 characters';

  @override
  String get authPasswordMinLength => 'The password must be at least 6 characters';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authConfirmPasswordRequired => 'Confirm your password';

  @override
  String get authPasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authAlreadyHaveAccount => 'I already have an account';

  @override
  String get authAccountCreatedConfirmEmail => 'Account created! Confirm your email to sign in.';

  @override
  String get authForgotPasswordTitle => 'Recover password';

  @override
  String get authForgotPasswordSubtitle => 'We\'ll send a link to reset your password.';

  @override
  String get authSendLink => 'Send link';

  @override
  String get authResetLinkSent => 'If the email exists, we\'ve sent a reset link.';

  @override
  String get authUpdatePasswordTitle => 'Set new password';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authSavePassword => 'Save password';

  @override
  String get authPasswordUpdated => 'Password updated.';

  @override
  String get homeTabDashboard => 'Home';

  @override
  String get homeTabTransactions => 'Transactions';

  @override
  String get homeTabBudget => 'Budget';

  @override
  String get homeTabBills => 'Bills';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name 👋';
  }

  @override
  String get homeGreetingEmpty => 'Hi';

  @override
  String homeGreetingA11y(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeFabAdd => 'Add';

  @override
  String get homeShowValues => 'Show values';

  @override
  String get homeHideValues => 'Hide values';

  @override
  String get homeSearchTooltip => 'Advanced search and filters';

  @override
  String get homeNewCategory => 'New category';

  @override
  String get homeNewBill => 'New bill';

  @override
  String get drawerSectionAccount => 'Account';

  @override
  String get drawerProfile => 'Profile';

  @override
  String get drawerWallets => 'Wallets';

  @override
  String get drawerSavingsGoals => 'Savings goals';

  @override
  String get drawerSectionAnalysis => 'Analysis';

  @override
  String get drawerReports => 'Reports';

  @override
  String get drawerCalendar => 'Financial calendar';

  @override
  String get drawerInsights => 'Assistant & Insights';

  @override
  String get drawerSectionApp => 'App';

  @override
  String get drawerSearchHint => 'Search…';

  @override
  String get drawerNoResults => 'Nothing found in the menu.';

  @override
  String get drawerDarkMode => 'Dark mode';

  @override
  String get drawerExpand => 'Expand menu';

  @override
  String get drawerCollapse => 'Collapse menu';

  @override
  String get drawerReportsOverview => 'Overview';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerAbout => 'About';

  @override
  String get drawerLogout => 'Log out';

  @override
  String get drawerLogoutTitle => 'Log out?';

  @override
  String get drawerLogoutBody => 'You\'ll need to sign in again to access the app.';

  @override
  String drawerLogoutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes made offline haven\'t been sent yet. If you log out now, they will be lost.',
      one: '1 change made offline hasn\'t been sent yet. If you log out now, it will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get dashboardBalanceTitle => 'Available balance';

  @override
  String get dashboardShowValues => 'Show values';

  @override
  String get dashboardHideValues => 'Hide values';

  @override
  String get dashboardEditIncome => 'Edit income';

  @override
  String get dashboardIncomeLabel => 'Income';

  @override
  String get dashboardFixedBills => 'Fixed bills';

  @override
  String get dashboardExpensesLabel => 'Expenses';

  @override
  String get dashboardVariableExpensesLabel => 'Variable expenses';

  @override
  String get dashboardSafeTitle => 'Safe to spend today';

  @override
  String get dashboardSafeBody => 'You can spend this today without breaking the month.';

  @override
  String get dashboardSafeSpentOut => 'You\'ve used today\'s limit. Hold on until tomorrow.';

  @override
  String get dashboardSafeOverBudget => 'You\'ve already gone over this month\'s budget.';

  @override
  String get infoSafeTitle => 'What is today\'s safe amount?';

  @override
  String get infoSafeBody =>
      'It\'s what\'s left this month divided by the days remaining — how much you can spend today without breaking your budget. It drops as you log today\'s spending.';

  @override
  String get dashboardAssistantTip => 'ASSISTANT TIP';

  @override
  String get dashboardSpentToday => 'Spent today';

  @override
  String get dashboardThisWeek => 'This week';

  @override
  String get dashboardCreditCards => 'Credit cards';

  @override
  String get dashboardInvoice => 'Invoice';

  @override
  String dashboardLimit(String value) {
    return 'Limit $value';
  }

  @override
  String dashboardPercentUsed(int percent) {
    return '$percent% used';
  }

  @override
  String cardInvoiceTitle(String month) {
    return '$month invoice';
  }

  @override
  String cardInvoiceClosingOn(String date) {
    return 'Closes on $date';
  }

  @override
  String cardInvoiceDueOn(String date) {
    return 'Due on $date';
  }

  @override
  String cardInvoiceBestDay(int day) {
    return 'Best day to buy: day $day';
  }

  @override
  String get cardInvoicePay => 'Pay invoice';

  @override
  String get cardInvoiceEmpty => 'No entries in this invoice.';

  @override
  String get cardInvoiceEdit => 'Edit card';

  @override
  String get dashboardUncategorized => 'Uncategorized';

  @override
  String get dashboardTrendTitle => 'Trend (6 months)';

  @override
  String get dashboardSpendingByCategory => 'Spending by category';

  @override
  String get dashboardToggleLegend => 'Show/hide description';

  @override
  String get dashboardNoSpending => 'No spending recorded this month.';

  @override
  String get dashboardTotal => 'Total';

  @override
  String dashboardChartSemantics(String details) {
    return 'Spending by category chart. $details';
  }

  @override
  String get monthSwitcherPrev => 'Previous month';

  @override
  String get monthSwitcherNext => 'Next month';

  @override
  String get dashboardBudgetsByCategory => 'Budgets by category';

  @override
  String dashboardShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get dashboardShowLess => 'Show less';

  @override
  String get method503020Title => '50/30/20 method';

  @override
  String get bucketNeeds => 'Needs';

  @override
  String get bucketWants => 'Wants';

  @override
  String get bucketSavings => 'Savings';

  @override
  String get method503020PromptTitle => 'Try the 50/30/20 method?';

  @override
  String get method503020PromptMessage =>
      'Splits your income into 50% needs, 30% wants and 20% savings. We\'ll sort your categories automatically — you can adjust them later in Settings.';

  @override
  String get method503020PromptEnable => 'Turn on';

  @override
  String get method503020Toggle => '50/30/20 method';

  @override
  String get method503020ToggleDesc => 'Targets per bucket (50% needs · 30% wants · 20% savings)';

  @override
  String get txSearchHint => 'Search by description or category...';

  @override
  String get txClearSearch => 'Clear search';

  @override
  String get txFilterAll => 'All';

  @override
  String get txFilterExpenses => 'Expenses';

  @override
  String get txFilterIncomes => 'Income';

  @override
  String get txFilterMenuTooltip => 'Filter and display';

  @override
  String get txHideTags => 'Hide tags';

  @override
  String get txExpandText => 'Full text';

  @override
  String get txEmptyMonth => 'No entries this month.\nTap \"Add\" to create one.';

  @override
  String get txEmptyFiltered => 'No entries found for the selected filters.';

  @override
  String get txClearFilters => 'Clear filters';

  @override
  String get txDayToday => 'Today';

  @override
  String get txDayYesterday => 'Yesterday';

  @override
  String get txNoCategory => 'No category';

  @override
  String get txIncomeLabel => 'Income';

  @override
  String txInstallmentLabel(String label) {
    return 'installment $label';
  }

  @override
  String get txHiddenValue => 'hidden value';

  @override
  String get txDeleteTitle => 'Delete entry';

  @override
  String get txDeleteBody => 'Do you want to delete this entry?';

  @override
  String get txTransferDeleteTitle => 'Delete transfer';

  @override
  String get txTransferDeleteBody =>
      'This entry is part of a transfer. Both legs (outgoing and incoming) will be deleted together.';

  @override
  String get txDeleteBoth => 'Delete both';

  @override
  String get txInstallmentDeleteTitle => 'Delete installment';

  @override
  String get txInstallmentDeleteBody =>
      'This entry is paid in installments. Delete only this installment or all of them?';

  @override
  String get txDeleteOnlyThis => 'Only this';

  @override
  String get txDeleteAll => 'All';

  @override
  String get txInstallmentEditTitle => 'Installment purchase';

  @override
  String txInstallmentEditBody(int count) {
    return 'This purchase has $count installments. What do you want to edit?';
  }

  @override
  String get txEditScopeOne => 'Only this installment';

  @override
  String get txEditScopeAll => 'The whole plan';

  @override
  String get txAmountPositive => 'Enter a value greater than zero.';

  @override
  String get txBudgetAlertTitle => 'Confirm this expense?';

  @override
  String txBudgetAlertOverBody(String amount, String category) {
    return 'This puts you $amount in the red on $category. Go ahead?';
  }

  @override
  String txBudgetAlertNearBody(int percent, String category, String amount) {
    return 'This uses $percent% of your $category budget. $amount left. Go ahead?';
  }

  @override
  String get txBudgetAlertConfirm => 'Spend anyway';

  @override
  String get settingsWeeklyReview => 'Weekly wrap-up';

  @override
  String get settingsWeeklyReviewDesc => 'Every Sunday, a recap of your week: what you held and what you blew.';

  @override
  String get settingsWeeklyReviewTime => 'Wrap-up time';

  @override
  String get notifWeeklyChannelName => 'Weekly wrap-up';

  @override
  String get notifWeeklyChannelDesc => 'A recap of your week on Sundays.';

  @override
  String get notifWeeklyTitle => 'How was your week?';

  @override
  String get notifWeeklyBody => 'See what you held and what you blew — and start the new week in control.';

  @override
  String get txEditPlanTitle => 'Edit Installment Plan';

  @override
  String get txEditTitle => 'Edit Entry';

  @override
  String get txNewTitle => 'New Entry';

  @override
  String get txExpense => 'Expense';

  @override
  String get txIncome => 'Income';

  @override
  String get txTransfer => 'Transfer';

  @override
  String a11yColorOption(int index) {
    return 'Color $index';
  }

  @override
  String get txAmountTotal => 'Total amount';

  @override
  String get txAmount => 'Amount';

  @override
  String get txDescriptionLabel => 'Description or title';

  @override
  String get txTagsLabel => 'Tags';

  @override
  String get txTagsHint => 'Add a tag';

  @override
  String get txTagsAdd => 'Add tag';

  @override
  String get txTagFilterAll => 'All';

  @override
  String get txAccountLabel => 'Wallet or Card';

  @override
  String get txNoneSelected => 'None selected';

  @override
  String get txCategoryLabel => 'Expense category';

  @override
  String get txInstallmentsLabel => 'Installments';

  @override
  String get txInstallmentsHelper => 'Monthly split of the total amount';

  @override
  String get txInstallmentCash => 'In full (1x)';

  @override
  String txInstallmentCount(int count) {
    return '${count}x on card/monthly';
  }

  @override
  String txInstallmentPreview(int count, String value) {
    return 'That\'s $count installments of $value per month';
  }

  @override
  String txInstallmentEndsOn(String month) {
    return 'Last installment in $month';
  }

  @override
  String txCardInvoiceInfo(String month, String due) {
    return 'Goes on the $month invoice · due $due';
  }

  @override
  String get txAmountParcel => 'Installment amount';

  @override
  String get txInstallmentByTotal => 'Total';

  @override
  String get txInstallmentByParcel => 'Per installment';

  @override
  String get txInstallmentCashPrice => 'Cash price (optional)';

  @override
  String txInstallmentPreviewTotal(int count, String parcel, String total) {
    return '${count}x of $parcel · total $total';
  }

  @override
  String txInstallmentInterest(String amount) {
    return 'Interest: $amount';
  }

  @override
  String txInstallmentInterestRate(String amount, String rate) {
    return 'Interest: $amount · ~$rate%/mo';
  }

  @override
  String txDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get txSavePlan => 'Save Installment Plan';

  @override
  String get txSaveChanges => 'Save Changes';

  @override
  String get txSaveNew => 'Add Transaction';

  @override
  String get txTransferDefaultDescription => 'Transfer between accounts';

  @override
  String get txTransferSelectAccounts => 'Select the source and destination accounts.';

  @override
  String get txTransferSameAccount => 'The source and destination accounts must be different.';

  @override
  String get txTransferTitle => 'Transfer / Pay Bill';

  @override
  String get txTransferSubtitle => 'Move balance without distorting expenses';

  @override
  String get txTransferSourceLabel => 'Source Account (Money out)';

  @override
  String get txTransferDestLabel => 'Destination Account (Money in)';

  @override
  String get txTransferAmountLabel => 'Amount to transfer (R\$)';

  @override
  String get txTransferDescriptionLabel => 'Description or reason';

  @override
  String get txTransferDescriptionHint => 'E.g.: Nubank bill payment';

  @override
  String get txTransferSubmit => 'Make Transfer';

  @override
  String get onboardingTitle => 'Let\'s get started with SaldoCerto 🚀';

  @override
  String get onboardingSubtitle =>
      'Tell us your monthly income and SaldoCerto shows how much you can spend today without blowing the month.';

  @override
  String get onboardingPrivacyNote => 'Private: we never ask for access to your bank.';

  @override
  String get onboardingSalaryLabel => 'Net monthly income (R\$)';

  @override
  String get onboardingCategoriesTitle => 'Starter categories';

  @override
  String get onboardingCategoriesHint => 'Tap to enable or disable the categories you want to track:';

  @override
  String get onboardingFinishButton => 'Finish and Start';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNotifTitle => 'Stay on top of it 🔔';

  @override
  String get onboardingNotifSubtitle =>
      'Turn on reminders so you never miss a bill\'s due date and keep your records up to date. You can adjust everything later in Settings.';

  @override
  String get onboardingNotifEnable => 'Want to receive reminders?';

  @override
  String get profileTitle => 'User Profile';

  @override
  String get profileUpdateSuccess => 'Profile updated successfully!';

  @override
  String get profileDefaultName => 'SaldoCerto User';

  @override
  String get profileActiveAccount => 'Active Account';

  @override
  String get profilePersonalInfo => 'Personal information';

  @override
  String get profileFullNameLabel => 'Full name';

  @override
  String get profileFullNameValidation => 'Enter your name';

  @override
  String get editNameTitle => 'Edit name';

  @override
  String get profileExpectedMonthlyIncomeLabel => 'Expected monthly income';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profileMonthlyIncome => 'Monthly income';

  @override
  String get profileMonthlyIncomeSubtitle => 'Update your monthly salary/income.';

  @override
  String get budgetEmptyMessage => 'No categories yet.\nCreate categories to organize your spending.';

  @override
  String get budgetNewCategory => 'New category';

  @override
  String get budgetExpectedIncome => 'Expected income';

  @override
  String get budgetTotalBudgeted => 'Total budgeted';

  @override
  String get budgetExceeded => 'Exceeded';

  @override
  String get budgetFreeToBudget => 'Free to budget';

  @override
  String get budgetSuggestLimitsButton => 'Suggest limits';

  @override
  String get budgetSuggestLimitsTitle => 'Spread your salary across the categories?';

  @override
  String get budgetSuggestLimitsBody =>
      'I\'ll suggest a monthly limit for the categories that don\'t have one yet, splitting the rest of your income between them. You can adjust any value later.';

  @override
  String get budgetSuggestLimitsConfirm => 'Spread';

  @override
  String budgetSuggestLimitsDone(int count) {
    return '$count categories got a suggested limit';
  }

  @override
  String get budgetSuggestLimitsNothing => 'Nothing to suggest right now — set your salary or adjust the categories.';

  @override
  String budgetSpentOfLimit(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetSpentNoLimit(String spent) {
    return '$spent spent (no limit)';
  }

  @override
  String budgetExceededBy(String amount) {
    return 'Exceeded by $amount';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount left';
  }

  @override
  String budgetRolloverBadge(String amount) {
    return '+$amount rolled over';
  }

  @override
  String get categoryRolloverToggle => 'Roll over leftover';

  @override
  String get categoryRolloverToggleSubtitle => 'Last month\'s leftover is added to this budget';

  @override
  String get budgetEdit => 'Edit';

  @override
  String get budgetDeleteCategoryTitle => 'Delete category';

  @override
  String budgetDeleteCategoryConfirm(String name) {
    return 'Delete \"$name\"? Transactions linked to it will be left without a category.';
  }

  @override
  String get budgetEditCategory => 'Edit Category';

  @override
  String get budgetNewCategoryTitle => 'New Category';

  @override
  String get budgetCategoryNameLabel => 'Category name';

  @override
  String get budgetCategoryNameRequired => 'Enter a name';

  @override
  String get budgetMonthlyLimitLabel => 'Planned monthly limit (R\$)';

  @override
  String get budgetInvalidValue => 'Invalid value';

  @override
  String get budgetIconLabel => 'Representative icon';

  @override
  String get budgetColorLabel => 'Theme color';

  @override
  String get budgetSaveChanges => 'Save Changes';

  @override
  String get budgetAddCategory => 'Add Category';

  @override
  String get goalsTitle => 'Savings Goals';

  @override
  String get emergencyFundTitle => 'Emergency fund';

  @override
  String emergencyFundMonths(String months) {
    return '$months months saved';
  }

  @override
  String emergencyFundRecommended(String value) {
    return 'Recommended: $value (6 months of expenses)';
  }

  @override
  String get emergencyFundSet => 'Set as reserve';

  @override
  String get emergencyFundUnset => 'Remove reserve';

  @override
  String get goalsTargetDateOptional => 'Target date (optional)';

  @override
  String goalsTargetDateSet(String date) {
    return 'Target date: $date';
  }

  @override
  String get goalsClearTargetDate => 'Clear date';

  @override
  String goalsPaceForecast(String date, String value) {
    return 'By $date · save $value/mo';
  }

  @override
  String goalsPaceOverdue(String value) {
    return 'Past due · $value left';
  }

  @override
  String get goalsNewGoal => 'New goal';

  @override
  String get goalsEmpty => 'No goals yet.\nCreate a goal to save what\'s left of your salary.';

  @override
  String get goalsAchieved => 'Goal achieved! 🎉';

  @override
  String goalsProgressPercent(int percent) {
    return '$percent% of goal';
  }

  @override
  String goalsForecast(int months) {
    String _temp0 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months months', one: '$months month');
    return 'Forecast: at the current surplus, finish in ~$_temp0!';
  }

  @override
  String goalsOfAmount(String amount) {
    return ' of $amount';
  }

  @override
  String goalsRemainingAmount(String amount) {
    return '$amount left';
  }

  @override
  String get goalsSaveAmount => 'Save amount';

  @override
  String get goalsDeleteTitle => 'Delete goal';

  @override
  String goalsDeleteConfirm(String name) {
    return 'Really delete \"$name\"?';
  }

  @override
  String get goalsEdit => 'Edit';

  @override
  String get goalsEditGoal => 'Edit goal';

  @override
  String get goalsNameLabel => 'Name';

  @override
  String get goalsNameHint => 'Reserve, trip...';

  @override
  String get goalsNameRequired => 'Enter a name';

  @override
  String get goalsTargetLabel => 'Goal amount';

  @override
  String get goalsCreateGoal => 'Create goal';

  @override
  String goalsDepositTitle(String name) {
    return 'Save in \"$name\"';
  }

  @override
  String get goalsDeposit => 'Save';

  @override
  String get recurringEmptyMessage => 'No fixed bills yet.\nAdd rent, subscriptions and other monthly bills.';

  @override
  String get recurringNewBill => 'New bill';

  @override
  String get recurringFixedCommitments => 'Fixed Commitments';

  @override
  String get recurringMonthlyActiveTotal => 'Monthly total of active bills';

  @override
  String get recurringMonthlyIncomeTotal => 'Recurring income';

  @override
  String get recurringTypeExpense => 'Expense';

  @override
  String get recurringTypeIncome => 'Income';

  @override
  String get recurringPausedBadge => 'PAUSED';

  @override
  String recurringDueOnDay(int day) {
    return 'due on day $day';
  }

  @override
  String recurringReceiveOnDay(int day) {
    return 'received on day $day';
  }

  @override
  String get recurringStatusPausedPeriod => 'Paused · period';

  @override
  String get recurringStatusPausedPermanent => 'Paused · permanent';

  @override
  String recurringStatusPermanent(String due) {
    return 'Permanent · $due';
  }

  @override
  String recurringStatusInstallment(int current, int total, String due) {
    return 'Installment $current/$total · $due';
  }

  @override
  String recurringStatusStartsIn(String month) {
    return 'Starts in $month';
  }

  @override
  String recurringStatusEndedIn(String month) {
    return 'Ended in $month';
  }

  @override
  String recurringStatusPeriod(String due) {
    return 'Period · $due';
  }

  @override
  String get recurringStartMonthHelp => 'Start month';

  @override
  String get recurringDeleteTitle => 'Delete bill';

  @override
  String recurringDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get recurringEditTitle => 'Edit fixed bill';

  @override
  String get recurringNewTitle => 'New fixed bill';

  @override
  String get recurringNameLabel => 'Name';

  @override
  String get recurringNameHint => 'Rent, Netflix, financing...';

  @override
  String get recurringNameRequired => 'Enter a name';

  @override
  String get recurringDueDayLabel => 'Due day';

  @override
  String recurringDayOption(int day) {
    return 'Day $day';
  }

  @override
  String get recurringCategoryLabel => 'Category';

  @override
  String get recurringNoCategory => 'No category';

  @override
  String get recurringTypePermanent => 'Permanent';

  @override
  String get recurringTypePeriod => 'Period';

  @override
  String recurringStartMonthButton(String month) {
    return 'Start month: $month';
  }

  @override
  String recurringActiveSinceButton(String month) {
    return 'Active since: $month';
  }

  @override
  String get recurringMonthsCountLabel => 'Number of months';

  @override
  String recurringMonthsOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count months', one: '$count month');
    return '$_temp0';
  }

  @override
  String recurringActiveUntil(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count installments',
      one: '$count installment',
    );
    return 'Active until $month ($_temp0)';
  }

  @override
  String get recurringAdd => 'Add';

  @override
  String get recurringResume => 'Resume';

  @override
  String get recurringPause => 'Pause';

  @override
  String get accountTypeChecking => 'Checking account';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountsTitle => 'Wallets & Accounts';

  @override
  String get accountsTransferTooltip => 'Transfer / Pay invoice';

  @override
  String get accountsNew => 'New account';

  @override
  String get accountsEmpty => 'No accounts yet.\nCreate accounts, wallets or cards to organize your money.';

  @override
  String get accountsTransferButton => 'Transfer balance or pay invoice';

  @override
  String accountsMonthMovement(String income, String expense) {
    return 'Month: +$income / -$expense';
  }

  @override
  String get accountsMonthInvoice => 'This month\'s invoice';

  @override
  String accountsLimit(String amount) {
    return 'Limit $amount';
  }

  @override
  String accountsClosingDaySuffix(int day) {
    return ' · closes on day $day';
  }

  @override
  String accountsDueDaySuffix(int day) {
    return ' · due on day $day';
  }

  @override
  String get accountsEditTitle => 'Edit Account';

  @override
  String get accountsNewTitle => 'New Account';

  @override
  String get accountsNameLabel => 'Name';

  @override
  String get accountsNameHint => 'Nubank, Wallet, Itaú...';

  @override
  String get accountsNameRequired => 'Enter a name';

  @override
  String get accountsTypeLabel => 'Account Type';

  @override
  String get accountsCardLimitLabel => 'Card Limit';

  @override
  String get accountsOpeningBalanceLabel => 'Opening balance';

  @override
  String get accountsOpeningBalanceHint => 'Current balance of this account';

  @override
  String get accountsBalanceLabel => 'Balance';

  @override
  String get accountsTotalBalance => 'Total balance';

  @override
  String get accountsOpeningDayLabel => 'Opening Day';

  @override
  String get accountsClosingDayLabel => 'Closing Day';

  @override
  String get accountsDueDayLabel => 'Due Day';

  @override
  String accountsCardCycleSummary(int open, int close, int due) {
    return 'Opens day $open · closes day $close · due day $due';
  }

  @override
  String accountsDayOption(int day) {
    return 'Day $day';
  }

  @override
  String get accountsCardCycleHelp => 'The invoice opens the day after closing and is due on the due day.';

  @override
  String get accountsCardOpen => 'Open';

  @override
  String get accountsCardClosed => 'Closed';

  @override
  String accountsCardClosesIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Closes in $days days',
      one: 'Closes tomorrow',
      zero: 'Closes today',
    );
    return '$_temp0';
  }

  @override
  String accountsCardDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String accountsCardClosingDay(int day) {
    return 'closes on day $day';
  }

  @override
  String accountsCardDueDay(int day) {
    return 'due on day $day';
  }

  @override
  String get accountsColorLabel => 'Identifying color';

  @override
  String get accountsIconLabel => 'Icon';

  @override
  String get accountsSaveChanges => 'Save Changes';

  @override
  String get accountsCreate => 'Create Account';

  @override
  String get insightsTitle => 'Assistant & Insights';

  @override
  String get insightsAssistantTitle => 'Smart Assistant';

  @override
  String get insightsAssistantSubtitle => 'Real-time automatic recommendations and alerts based on your behavior.';

  @override
  String get insightsSectionAnalysesAlerts => 'MONTHLY ANALYSES AND ALERTS';

  @override
  String get insightsEmpty => 'No analyses for this month yet. Log some entries and insights will show up here.';

  @override
  String get searchHint => 'Search by description, amount...';

  @override
  String get searchFilterIncomes => 'Income';

  @override
  String get searchFilterExpenses => 'Expenses';

  @override
  String get searchWalletHint => 'Wallet';

  @override
  String get searchAllWallets => 'All wallets';

  @override
  String get searchCategoryHint => 'Category';

  @override
  String get searchAllCategories => 'All categories';

  @override
  String get searchEmpty => 'No entries found.\nTry changing the filters or the searched text.';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count results', one: '1 result');
    return '$_temp0';
  }

  @override
  String get aboutTitle => 'About SaldoCerto';

  @override
  String get aboutOpenLinkError => 'Could not open the link.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'Organize your finances precisely starting from your salary: set goals, log monthly transactions and track your available balance in real time.';

  @override
  String get aboutPrivacyPolicy => 'Privacy Policy';

  @override
  String get calendarTitle => 'Financial Calendar';

  @override
  String get calendarCollapse => 'Collapse calendar';

  @override
  String get calendarExpand => 'Show calendar';

  @override
  String get calendarWeekdaySun => 'Sun';

  @override
  String get calendarWeekdayMon => 'Mon';

  @override
  String get calendarWeekdayTue => 'Tue';

  @override
  String get calendarWeekdayWed => 'Wed';

  @override
  String get calendarWeekdayThu => 'Thu';

  @override
  String get calendarWeekdayFri => 'Fri';

  @override
  String get calendarWeekdaySat => 'Sat';

  @override
  String calendarDayHeader(int day, String month) {
    return 'Day $day of $month';
  }

  @override
  String calendarDaySummary(int txCount, int billCount) {
    String _temp0 = intl.Intl.pluralLogic(txCount, locale: localeName, other: '$txCount entries', one: '1 entry');
    String _temp1 = intl.Intl.pluralLogic(
      billCount,
      locale: localeName,
      other: '$billCount fixed bills',
      one: '1 fixed bill',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get calendarNoActivity => 'No activity on this day.';

  @override
  String get calendarBillsDueSection => 'Fixed Bills Due';

  @override
  String get calendarLegendIncome => 'Income';

  @override
  String get calendarLegendExpense => 'Expenses';

  @override
  String get calendarLegendBills => 'Bills';

  @override
  String get calendarTransactionsSection => 'Transactions Made';

  @override
  String get calendarTransactionFallback => 'Transaction';

  @override
  String get reportsTitle => 'Analysis & Reports';

  @override
  String get tagReportTitle => 'Spending by tag';

  @override
  String get tagReportEmpty => 'No tagged entries this month.';

  @override
  String get categoryTrendTitle => 'Category trend';

  @override
  String get categoryTrendNoCategories => 'Create categories to track spending trends.';

  @override
  String get categoryTrendPickHint => 'Category';

  @override
  String get categoryTrendLast6 => 'Last 6 months';

  @override
  String get categoryTrendEmpty => 'No spending in this category over the last 6 months.';

  @override
  String get categoryTrendMonthlyAverage => 'Monthly average';

  @override
  String get categoryTrendTotal6 => 'Total (6 months)';

  @override
  String get categoryTrendVsAverage => 'Trend';

  @override
  String categoryTrendSemantics(String summary) {
    return 'Spending trend: $summary';
  }

  @override
  String get infoCategoryTrendTitle => 'Category trend';

  @override
  String get infoCategoryTrendBody =>
      'Shows how much you spent in this category in each of the last 6 months, including active fixed bills. Use it to see whether a cost is rising or falling over time.';

  @override
  String get annualRecapTitle => 'Your year in numbers';

  @override
  String get annualRecapEmpty => 'No data for this year.';

  @override
  String get annualRecapSavingsRate => 'Savings rate';

  @override
  String get annualRecapMonthlySpend => 'Spending by month';

  @override
  String get annualRecapTopCategories => 'Top categories';

  @override
  String get annualRecapTopTags => 'Top tags';

  @override
  String get reportsExportTooltip => 'Export';

  @override
  String reportsTrendSemantics(String details) {
    return 'Spending and income chart for the last 6 months. $details';
  }

  @override
  String get reportsExportCsv => 'Export CSV';

  @override
  String get reportsExportPdf => 'Export PDF';

  @override
  String get reportsEmpty => 'No history available to generate reports.';

  @override
  String get reportsLast6Months => 'Spending and income over the last 6 months';

  @override
  String get reportsMonthlyHistory => 'Detailed monthly history';

  @override
  String reportsPeriodRange(String start, String end) {
    return 'Period: $start to $end';
  }

  @override
  String reportsReportOf(String month) {
    return 'Report for $month';
  }

  @override
  String get reportsNothingToExport => 'No entries in the period to export.';

  @override
  String get reportsChooseCustomPeriod => 'Choose custom period';

  @override
  String get reportsChange => 'Change';

  @override
  String get reportsClearPeriod => 'Clear period';

  @override
  String get reportsPeriodLoadError => 'Error loading the period.';

  @override
  String get reportsIncome => 'Income';

  @override
  String get reportsExpenses => 'Expenses';

  @override
  String get reportsBalance => 'Balance';

  @override
  String get reportsEntries => 'Entries';

  @override
  String get reportsExecutiveSummary => 'Executive Summary of the Period';

  @override
  String get reportsMonthlyAverage => 'Monthly Average';

  @override
  String reportsHighestSpending(String month) {
    return 'Highest Spending ($month)';
  }

  @override
  String reportsLowestSpending(String month) {
    return 'Lowest Spending ($month)';
  }

  @override
  String insightLimitExceededTitle(String category) {
    return 'Budget exceeded in $category';
  }

  @override
  String insightLimitExceededDesc(String spent, String limit) {
    return 'You spent $spent, exceeding your planned limit of $limit.';
  }

  @override
  String insightLimitWarningTitle(String category) {
    return 'Budget alert for $category';
  }

  @override
  String insightLimitWarningDesc(int percent, String spent) {
    return 'You have consumed $percent% ($spent) of your monthly budget for this category.';
  }

  @override
  String insightUpcomingBillsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills due soon',
      one: '1 bill due soon',
    );
    return '$_temp0';
  }

  @override
  String insightUpcomingBillsDesc(String amount) {
    return 'You have fixed bills totaling $amount due within the next 5 days.';
  }

  @override
  String get insightExpenseOverIncomeTitle => 'Expenses exceed income';

  @override
  String insightExpenseOverIncomeDesc(String amount, String amount2) {
    return 'Your expenses this month ($amount) already exceed your registered income ($amount2).';
  }

  @override
  String get insightHealthySavingsTitle => 'Excellent financial health';

  @override
  String insightHealthySavingsDesc(int percent) {
    return 'You have committed only $percent% of your income so far, maintaining a safe margin for savings.';
  }

  @override
  String get insightDuplicateIncomeTitle => 'Income similar to your salary';

  @override
  String insightDuplicateIncomeDesc(String amount) {
    return 'You have a recurring income of $amount close to your registered salary. Check that you are not counting the same income twice.';
  }

  @override
  String get insightLowSavingsTitle => 'Your savings are low';

  @override
  String insightLowSavingsDesc(int percent) {
    return 'You saved only $percent% of your income this month. A healthy target is to save around 20%.';
  }

  @override
  String insightBucketOverTargetTitle(String bucket) {
    return '$bucket bucket over target';
  }

  @override
  String insightBucketOverTargetDesc(String bucket, int percent, int target) {
    return 'You\'ve committed $percent% of your income to $bucket — the 50/30/20 target is $target%.';
  }

  @override
  String insightAtypicalExpenseTitle(String category) {
    return 'Unusual spending in $category';
  }

  @override
  String insightAtypicalExpenseDesc(String item, String amount, int times, String average) {
    return '$item of $amount was about $times× this category\'s $average average this month. Worth double-checking.';
  }

  @override
  String get insightAllGoodTitle => 'Everything under control!';

  @override
  String get insightAllGoodDesc => 'Your cash flow and budgets are within plan for this month. Keep it up!';

  @override
  String get errAuthGeneric => 'Authentication failed.';

  @override
  String get errAuthGoogle => 'Google sign-in failed.';

  @override
  String get errAuthGoogleToken => 'Could not obtain the Google token.';

  @override
  String get errAuthInvalidLogin => 'Invalid email or password.';

  @override
  String get errAuthAlreadyRegistered => 'This email is already registered.';

  @override
  String get errAuthWeakPassword => 'The password must be at least 6 characters.';

  @override
  String get errAuthEmailNotConfirmed => 'Confirm your email before signing in.';

  @override
  String get errAuthSessionExpired => 'Session expired. Please sign in again.';

  @override
  String get errNetwork => 'No connection. Please try again.';

  @override
  String get errDataGeneric => 'An error occurred while processing your data. Please try again later.';

  @override
  String get errDataDuplicate => 'This record already exists or is in conflict.';

  @override
  String get errDataMissingField => 'Please fill in all required fields.';

  @override
  String get errDataForeignKey => 'The operation could not be completed due to a data dependency.';

  @override
  String get errDataPermission => 'You don\'t have permission to perform this operation.';

  @override
  String get errDataNotFound => 'The requested record was not found.';

  @override
  String get errDataSessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';

  @override
  String get notifTestChannelName => 'System Tests & Alerts';

  @override
  String get notifTestChannelDesc => 'Channel for instant notification testing';

  @override
  String get notifTestTitle => 'Test — SaldoCerto';

  @override
  String get notifTestBody => 'Your notifications are active and working perfectly!';

  @override
  String get notifBudgetChannelName => 'Budget Alerts';

  @override
  String get notifBudgetChannelDesc => 'Warns when a category exceeds the month\'s limit';

  @override
  String notifBudgetTitle(String category) {
    return 'Budget exceeded: $category';
  }

  @override
  String notifBudgetBody(String spent, String limit, String category) {
    return 'You spent $spent of $limit on $category this month.';
  }

  @override
  String get notifBillsChannelName => 'Recurring bills';

  @override
  String get notifBillsChannelDesc => 'Due-date reminders for recurring bills';

  @override
  String notifBillReminderTitle(String name) {
    return 'Reminder: $name';
  }

  @override
  String notifBillDueToday(int day) {
    return 'due today (day $day)';
  }

  @override
  String notifBillDueInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'due in $days days (day $day)',
      one: 'due in $days day (day $day)',
    );
    return '$_temp0';
  }

  @override
  String notifBillBody(String name, String advance, String amount) {
    return '$name $advance — $amount';
  }

  @override
  String get notifDailyChannelName => 'Daily Reminder';

  @override
  String get notifDailyChannelDesc => 'Daily reminder to log expenses';

  @override
  String get notifDailyTitle => 'Summary — SaldoCerto';

  @override
  String get notifDailyBody => 'How about taking 1 minute to log today\'s expenses?';

  @override
  String get notifCardChannelName => 'Credit card invoices';

  @override
  String get notifCardChannelDesc => 'Reminders before invoices close and fall due';

  @override
  String notifCardClosingTitle(String name) {
    return 'Invoice closing: $name';
  }

  @override
  String notifCardDueTitle(String name) {
    return 'Invoice due: $name';
  }

  @override
  String notifCardClosesToday(int day) {
    return 'Closes today (day $day)';
  }

  @override
  String notifCardClosesInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Closes in $days days (day $day)',
      one: 'Closes in 1 day (day $day)',
    );
    return '$_temp0';
  }

  @override
  String notifCardDueToday(int day) {
    return 'Due today (day $day)';
  }

  @override
  String notifCardDueInDays(int days, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days (day $day)',
      one: 'Due in 1 day (day $day)',
    );
    return '$_temp0';
  }

  @override
  String get settingsCardReminder => 'Card invoice reminder';

  @override
  String get settingsCardReminderDesc => 'Alerts before the invoice closes and falls due (uses the reminder time)';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColDescription => 'Description';

  @override
  String get exportColCategory => 'Category';

  @override
  String get exportColType => 'Type';

  @override
  String get exportColAmount => 'Amount';

  @override
  String get exportStatCount => 'Transactions';

  @override
  String get exportCsvShareText => 'Transactions — SaldoCerto';

  @override
  String get exportPdfShareText => 'Report — SaldoCerto';

  @override
  String get onboardingCategoryHousing => 'Housing';

  @override
  String get onboardingCategoryFood => 'Food';

  @override
  String get onboardingCategoryTransport => 'Transport';

  @override
  String get onboardingCategoryHealth => 'Health';

  @override
  String get onboardingCategoryLeisure => 'Leisure';

  @override
  String get onboardingCategoryBills => 'Bills';

  @override
  String get onboardingCategorySavings => 'Savings';

  @override
  String get onboarding503020Toggle => 'Use the 50/30/20 method';

  @override
  String get onboarding503020Desc =>
      'Splits your income into 50% needs, 30% wants and 20% savings. You can turn it on/off later.';

  @override
  String get configMissingTitle => 'Missing configuration.';

  @override
  String get configMissingBody =>
      'Check that the .env file exists in the project root with the SUPABASE_URL and SUPABASE_ANON_KEY variables.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get currencyRealName => 'Brazilian Real';

  @override
  String get currencyDollarName => 'US Dollar';

  @override
  String get currencyEuroName => 'Euro';

  @override
  String get currencyPoundName => 'Pound';

  @override
  String get offlineBannerTitle => 'No connection — showing saved data';

  @override
  String offlineBannerPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending changes',
      one: '1 pending change',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerSyncing => 'Syncing…';

  @override
  String get helpReplayOne => 'Watch again';

  @override
  String get helpReplayOneScheduled => 'Tutorial re-armed — it\'ll play the next time you open that screen.';

  @override
  String get tutorialPageCalendarTitle => 'Financial calendar';

  @override
  String get tutorialCalendarMonthTitle => 'Move between months';

  @override
  String get tutorialCalendarMonthDesc =>
      'Use the arrows to change month. The whole calendar — the dots on each day and the summary below — updates to the selected month, so you can review the past or plan ahead.';

  @override
  String get tutorialCalendarLegendTitle => 'Read the dots';

  @override
  String get tutorialCalendarLegendDesc =>
      'Each day shows up to three markers: green for income, red for expenses and orange for fixed bills due. Spot busy or payment days at a glance.';

  @override
  String get tutorialCalendarDayTitle => 'Day details';

  @override
  String get tutorialCalendarDayDesc =>
      'Tap any day to see, below, the bills due and the transactions logged on that date. Tap an item to edit it right away.';

  @override
  String get tutorialPageInsightsTitle => 'Assistant & Insights';

  @override
  String get tutorialInsightsBannerTitle => 'Your financial assistant';

  @override
  String get tutorialInsightsBannerDesc =>
      'This panel analyzes this month\'s activity and generates automatic tips — no setup needed. The more you log, the more useful the recommendations get.';

  @override
  String get tutorialInsightsCardTitle => 'Analyses and alerts';

  @override
  String get tutorialInsightsCardDesc =>
      'Each card is an insight. The color sets the tone: orange is an alert that needs attention, green is something positive and blue is neutral information. Use them to adjust spending before the month closes.';

  @override
  String get tutorialInsightsMonthTitle => 'Analyze another month';

  @override
  String get tutorialInsightsMonthDesc =>
      'Switch the month at the top to recompute every insight for that period. Great for comparing your progress over time.';

  @override
  String get tutorialPageSearchTitle => 'Advanced search';

  @override
  String get tutorialSearchFieldTitle => 'Search by text or amount';

  @override
  String get tutorialSearchFieldDesc =>
      'Type part of a description or an amount to find any transaction, from any month. Search ignores accents and case, so \'market\' finds \'Market\'.';

  @override
  String get tutorialSearchTypeTitle => 'Filter by type';

  @override
  String get tutorialSearchTypeDesc =>
      'Tap Income or Expenses to narrow results to a single type. Tap again to remove the filter.';

  @override
  String get tutorialSearchFiltersTitle => 'Combine filters and edit';

  @override
  String get tutorialSearchFiltersDesc =>
      'Refine further by wallet and category — all filters work together (AND). Results show in this list; tap any to open and edit the transaction.';

  @override
  String get tutorialPageProfileTitle => 'Your profile';

  @override
  String get tutorialPageProfileP1 => 'Personalize your name and avatar — they appear in the home screen greeting.';

  @override
  String get tutorialPageProfileP2 =>
      'Monthly income is the foundation of the whole app: it sets your available balance and the total you can split across budgets.';

  @override
  String get tutorialPageProfileP3 => 'Tap Save changes to apply. You can adjust your income whenever it changes.';

  @override
  String get settingsRemoveAds => 'Remove ads';

  @override
  String get settingsRemoveAdsDesc => 'One-time purchase to remove the ads';

  @override
  String get settingsRemoveAdsOwnedDesc => 'Active — thanks for the support!';

  @override
  String get removeAdsTitle => 'Remove ads';

  @override
  String get removeAdsSubtitle => 'Support the app and use it ad-free.';

  @override
  String get removeAdsBenefit1 => 'No ad banners in the app';

  @override
  String get removeAdsBenefit2 => 'One-time purchase — no subscription';

  @override
  String get removeAdsBenefit3 => 'Helps keep the app running';

  @override
  String removeAdsBuy(String price) {
    return 'Remove for $price';
  }

  @override
  String get removeAdsBuyGeneric => 'Remove ads';

  @override
  String get removeAdsAlreadyOwned => 'You\'ve already removed ads. Thank you! 💚';

  @override
  String get removeAdsUnavailable => 'Store unavailable right now. Please try again later.';

  @override
  String get removeAdsSuccess => 'Ads removed. Thanks for the support!';

  @override
  String get proSuccess => 'Welcome to Pro! No ads and all the new features. 💛';

  @override
  String get removeAdsError => 'Couldn\'t complete the purchase.';

  @override
  String proBuy(String price) {
    return 'Pro for $price';
  }

  @override
  String get proSubtitle => 'No ads + new features coming';

  @override
  String get proOwned => 'You have Pro. Thank you! 💚';

  @override
  String get settingsPlans => 'App versions';

  @override
  String get settingsPlansDesc => 'Free, Ad-free or Pro';

  @override
  String get plansTitle => 'Choose your plan';

  @override
  String get plansSubtitle => 'One-time purchase — no subscription. Restore anytime.';

  @override
  String get planFreeTitle => 'Free';

  @override
  String get planFreePrice => '\$ 0';

  @override
  String get planFreeDesc => 'All the essentials, with ads.';

  @override
  String get planNoAdsTitle => 'Ad-free';

  @override
  String get planNoAdsDesc => 'Everything in Free, without the ads.';

  @override
  String get planProTitle => 'Pro';

  @override
  String get planProDesc => 'No ads and new features coming.';

  @override
  String get planCurrent => 'Your current plan';

  @override
  String get planChoose => 'Choose';

  @override
  String get plansRecommended => 'Recommended';

  @override
  String get plansReassurance => 'One-time purchase · No subscription · Restore anytime';

  @override
  String get premiumTitle => 'Go Premium';

  @override
  String get premiumSubtitle => 'Unlock everything that compounds over time — no ads, no bank access.';

  @override
  String get premiumAlready => 'You\'re already Premium. Thank you! 💚';

  @override
  String get premiumPriceLabel => 'one-time payment';

  @override
  String get premiumPixTitle => 'Pay with Pix';

  @override
  String get premiumPixHint => 'Copy the code and paste it in your bank app (Pix copy & paste).';

  @override
  String get premiumCopyCode => 'Copy Pix code';

  @override
  String get premiumCopied => 'Pix code copied!';

  @override
  String get premiumStripeButton => 'Pay by card (Stripe)';

  @override
  String get premiumManualNote => 'After payment, your Premium access is unlocked within 24h.';

  @override
  String get premiumFeatureReports => 'Annual reports and full history';

  @override
  String get premiumFeatureGoals => 'Unlimited goals and reserves';

  @override
  String get premiumFeatureCategories => 'Unlimited categories';

  @override
  String get premiumFeatureExport => 'Export your data (CSV/PDF)';

  @override
  String get planFreeFeature1 => 'All the essential features';

  @override
  String get planFreeFeature2 => 'Shows ads';

  @override
  String get planNoAdsFeature1 => 'Everything in Free';

  @override
  String get planNoAdsFeature2 => 'Browse with no ads at all';

  @override
  String get planProFeature1 => 'Everything, ad-free';

  @override
  String get planProFeature2 => 'New Pro features later — no extra cost';

  @override
  String get planProFeature3 => 'Support the app\'s development 💚';

  @override
  String get planProFeatureColor => '🎨 Custom app color';

  @override
  String get plansComingSoonTitle => 'Coming soon to Pro 🚀';

  @override
  String get plansComingSoon1 => '📊 Advanced reports';

  @override
  String get plansComingSoon2 => '📄 Advanced export (PDF/Excel)';

  @override
  String get plansComingSoon3 => '📥 Import statements (CSV/OFX)';

  @override
  String get plansFaqTitle => 'Frequently asked questions';

  @override
  String get plansFaqQ1 => 'Is it a one-time payment?';

  @override
  String get plansFaqA1 => 'Yes. You pay once and it\'s yours forever — no subscription.';

  @override
  String get plansFaqQ2 => 'Do I lose it if I switch phones?';

  @override
  String get plansFaqA2 => 'No. Just sign in with the same Google account and your plan comes back.';

  @override
  String get plansFaqQ3 => 'Can I try before buying?';

  @override
  String get plansFaqA3 => 'The app is free. The plan only removes ads and unlocks the extras.';

  @override
  String get plansLaunchOffer => '🔥 Launch offer';

  @override
  String get dashboardRemoveAdsTitle => 'Tired of ads?';

  @override
  String get dashboardRemoveAdsCta => 'See plans';

  @override
  String get settingsAccentColor => 'Accent color';

  @override
  String get settingsAccentColorDesc => 'Personalize the app color';

  @override
  String get settingsProBadge => 'Pro';

  @override
  String get gettingStartedTitle => 'Getting started';

  @override
  String gettingStartedProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get gettingStartedDismiss => 'Dismiss';

  @override
  String get gettingStartedTxTitle => 'Log your first transaction';

  @override
  String get gettingStartedBudgetTitle => 'Create a budget';

  @override
  String get gettingStartedRecurringTitle => 'Add a recurring bill';

  @override
  String get gettingStartedGoalTitle => 'Create a goal';

  @override
  String get drawerAssistant => 'Assistant';

  @override
  String get assistantTitle => 'Ask SaldoCerto';

  @override
  String get assistantInputHint => 'Ask about your finances…';

  @override
  String get assistantSendTooltip => 'Send';

  @override
  String get assistantDraftTitle => 'New entry';

  @override
  String get assistantDraftDone => 'Added!';

  @override
  String get assistantDraftCancelled => 'Cancelled';

  @override
  String get assistantDraftDescription => 'Description';

  @override
  String get assistantDraftCategory => 'Category';

  @override
  String get assistantDraftAccount => 'Account';

  @override
  String get assistantDraftDate => 'Date';

  @override
  String get assistantDraftNoCategory => 'No category';

  @override
  String get assistantDraftExpense => 'Expense';

  @override
  String get assistantDraftIncome => 'Income';

  @override
  String get assistantDraftConfirm => 'Confirm';

  @override
  String get assistantDraftEdit => 'Edit';

  @override
  String get assistantDraftCancel => 'Cancel';

  @override
  String get assistantDraftError => 'Couldn\'t add it now. Try again.';

  @override
  String get assistantThinking => 'Thinking…';

  @override
  String get assistantError => 'I couldn\'t answer right now. Please try again.';

  @override
  String get assistantEmptyTitle => 'Ask SaldoCerto';

  @override
  String get assistantEmptyBody => 'Ask about your spending and balance. For example:';

  @override
  String get assistantExample1 => 'How much did I spend on groceries this month?';

  @override
  String get assistantExample2 => 'What\'s my balance?';

  @override
  String get assistantExample3 => 'At this rate, will I end the month in the red?';

  @override
  String get assistantHistory => 'History';

  @override
  String get assistantNewChat => 'New chat';

  @override
  String get assistantHistoryEmpty => 'No saved conversations yet.';

  @override
  String get assistantDeleteChat => 'Delete conversation';

  @override
  String get assistantDeleteChatConfirm => 'Delete this conversation? This can\'t be undone.';

  @override
  String get assistantSuggestions => 'Suggestions';

  @override
  String get assistantSuggestBalance => 'What\'s my balance this month?';

  @override
  String get assistantSuggestTop => 'What were my biggest expenses?';

  @override
  String get assistantSuggestForecast => 'At this rate, will I end the month in the red?';

  @override
  String assistantSuggestCategory(String category) {
    return 'How much did I spend on $category this month?';
  }

  @override
  String get assistantCopy => 'Copy answer';

  @override
  String get assistantCopied => 'Copied';

  @override
  String get assistantRegenerate => 'Regenerate';

  @override
  String get assistantSearch => 'Search conversations';

  @override
  String get assistantLike => 'Helpful';

  @override
  String get assistantDislike => 'Not helpful';

  @override
  String get assistantRename => 'Rename';

  @override
  String get assistantRenameHint => 'Conversation name';

  @override
  String get assistantSuggestCompare => 'How does this month compare to last?';

  @override
  String assistantSuggestListCategory(String category) {
    return 'List my $category purchases';
  }

  @override
  String get assistantSuggestLeftover => 'How much is left for the rest of the month?';

  @override
  String get assistantSuggestBiggest => 'What was my biggest expense this month?';

  @override
  String get assistantSuggestForecastMonth => 'What\'s the forecast for the end of the month?';

  @override
  String get assistantSuggestDiff => 'What\'s the difference between this month and last?';

  @override
  String get assistantSuggestRemaining => 'How much do I still have to spend?';

  @override
  String get assistantSuggestTop5 => 'Show my 5 biggest expenses';

  @override
  String get assistantSuggestPace => 'At this pace, how will I close the month?';

  @override
  String get assistantSuggestCompareSpend => 'Compare my spending with last month';

  @override
  String get assistantSuggestBalanceLeft => 'How much is left this month?';

  @override
  String get assistantSuggestTopCategories => 'Which categories had the biggest spending?';

  @override
  String get assistantSuggestNegative => 'Will I end the month in the red?';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportSend => 'Report';

  @override
  String get reportCrashPrompt => 'The app closed unexpectedly last time.';

  @override
  String get reportThanks => 'Opening email to send the report…';

  @override
  String get companySwitchTooltip => 'Switch Personal / Company';

  @override
  String get companyPersonal => 'Personal';

  @override
  String get companyNew => 'New company';

  @override
  String get companyNameLabel => 'Company name';

  @override
  String get companyCnpjLabel => 'Tax ID (optional)';

  @override
  String get companyTaxRegimeLabel => 'Tax regime';

  @override
  String get companyRegimeNone => 'Prefer not to say';

  @override
  String get companyRegimeMei => 'MEI';

  @override
  String get companyRegimeSimples => 'Simples Nacional';

  @override
  String get companyCreate => 'Create company';

  @override
  String get companyFallbackTitle => 'Company';

  @override
  String get companyTabHome => 'Home';

  @override
  String get companyTabEntries => 'Entries';

  @override
  String get companyTabPayablesFull => 'Payables/Receivables';

  @override
  String get companyTabPayables => 'Payables';

  @override
  String get companyTabManage => 'Manage';

  @override
  String get companyTabCalendar => 'Calendar';

  @override
  String get companyAssistant => 'Assistant';

  @override
  String get companyNoneTitle => 'No company yet';

  @override
  String get companyNoneBody => 'Create your first company to start tracking cash flow.';

  @override
  String get companyNoEntries => 'No entries this month.';

  @override
  String get companyNothingPending => 'Nothing pending. 🎉';

  @override
  String companyDueOn(String date) {
    return 'Due on $date';
  }

  @override
  String get companyNoDueDate => 'No due date';

  @override
  String get companyMarkReceived => 'Received';

  @override
  String get companyMarkPaid => 'Paid';

  @override
  String get companyEntryNew => 'New entry';

  @override
  String get companyOut => 'Out';

  @override
  String get companyIn => 'In';

  @override
  String get companyAmount => 'Amount';

  @override
  String get companyDescription => 'Description';

  @override
  String get companyIsPayable => 'It\'s a payable/receivable (pending)';

  @override
  String get companySetDueDate => 'Set due date';

  @override
  String get companySave => 'Save';

  @override
  String get companyCashFlowTitle => 'Cash flow this month';

  @override
  String get companyInflows => 'Inflows';

  @override
  String get companyOutflows => 'Outflows';

  @override
  String get companyOperatingBalance => 'Operating balance';

  @override
  String get companyMonthResult => 'Result this month';

  @override
  String get companyMargin => 'Margin';

  @override
  String get companyPayablesTitle => 'Payables/Receivables';

  @override
  String get companyNoPending => 'No pending entries.';

  @override
  String get companyToPay => 'To pay';

  @override
  String get companyToReceive => 'To receive';

  @override
  String companyBillingTitle(String regime) {
    return 'Revenue and taxes · $regime';
  }

  @override
  String get companyMonthRevenue => 'Revenue this month';

  @override
  String companyAnnualProjection(String annualized, String ceiling) {
    return 'Annual projection $annualized of $ceiling';
  }

  @override
  String get companyTaxReserve => 'Tax reserve (estimated)';

  @override
  String get companyEstimateDisclaimer => 'Rough estimate — not an official calculation.';

  @override
  String companyCeilingWarning(String pct) {
    return 'Annual projection at $pct% of the regime ceiling.';
  }

  @override
  String companyCeilingExceeded(String pct) {
    return 'Annual projection above the regime ceiling ($pct%).';
  }

  @override
  String get companyMembersTitle => 'Members';

  @override
  String get companyRoleOwner => 'Owner';

  @override
  String get companyRoleAdmin => 'Admin';

  @override
  String get companyRoleMember => 'Employee';

  @override
  String get companyRoleFinanceiro => 'Finance';

  @override
  String get companyRoleGestor => 'Manager';

  @override
  String get companyMemberEditTitle => 'Edit member';

  @override
  String get companyMemberRoleLabel => 'Role';

  @override
  String get companyMemberManagerLabel => 'Approver';

  @override
  String get companyMemberManagerNone => 'Owner or admin';

  @override
  String get companyMemberCostCenterLabel => 'Cost centre';

  @override
  String get companyMemberApprovalLimitLabel => 'Approval limit';

  @override
  String get companyMemberApprovalLimitHint => 'Empty = no limit';

  @override
  String get companyMemberSaved => 'Member updated';

  @override
  String get companyCostCentersTitle => 'Cost centres';

  @override
  String get companyCostCenterNew => 'New cost centre';

  @override
  String get companyCostCenterEdit => 'Edit cost centre';

  @override
  String get companyCostCenterNameLabel => 'Name';

  @override
  String get companyCostCenterCodeLabel => 'Code (optional)';

  @override
  String get companyCostCenterKindLabel => 'Type';

  @override
  String get companyCostCenterKindDepartment => 'Department';

  @override
  String get companyCostCenterKindProject => 'Project';

  @override
  String get companyCostCenterBudgetLabel => 'Monthly budget (optional)';

  @override
  String get companyCostCenterActiveLabel => 'Active';

  @override
  String get companyCostCenterInactive => 'Inactive';

  @override
  String get companyCostCenterEmpty => 'No cost centres yet';

  @override
  String get companyCostCenterDeleteConfirm => 'Delete this cost centre? Existing entries will be left unallocated.';

  @override
  String get companyCostCenterNone => 'No cost centre';

  @override
  String get companyCostCenterRequired => 'Pick a cost centre';

  @override
  String get companyAccessModeTitle => 'Hierarchy and approval';

  @override
  String get companyAccessModeFlat => 'Everyone sees everything';

  @override
  String get companyAccessModeFlatDesc => 'Any member reads and records across the whole company.';

  @override
  String get companyAccessModeHierarchy => 'By role and reporting line';

  @override
  String get companyAccessModeHierarchyDesc =>
      'Employees only see their own entries, and expenses go through approval.';

  @override
  String get companyRequireCostCenterLabel => 'Require a cost centre';

  @override
  String get companyRequireCostCenterDesc => 'No entry can be saved without an allocation.';

  @override
  String get companyApprovalsTitle => 'Approvals';

  @override
  String get companyApprovalsEmpty => 'Nothing waiting on you';

  @override
  String get companyApprovalApprove => 'Approve';

  @override
  String get companyApprovalReject => 'Reject';

  @override
  String get companyApprovalMarkPaid => 'Mark as paid';

  @override
  String get companyApprovalSubmit => 'Send for approval';

  @override
  String get companyApprovalRejectTitle => 'Reject expense';

  @override
  String get companyApprovalRejectReasonLabel => 'Reason for rejection';

  @override
  String get companyApprovalApproved => 'Expense approved';

  @override
  String get companyApprovalRejected => 'Expense rejected';

  @override
  String get companyApprovalPaid => 'Expense marked as paid';

  @override
  String get companyApprovalSubmitted => 'Sent for approval';

  @override
  String get companyApprovalStatusDraft => 'Draft';

  @override
  String get companyApprovalStatusSubmitted => 'Awaiting approval';

  @override
  String get companyApprovalStatusApproved => 'Approved';

  @override
  String get companyApprovalStatusRejected => 'Rejected';

  @override
  String get companyApprovalStatusPaid => 'Paid';

  @override
  String get companyApprovalHistoryTitle => 'History';

  @override
  String get companyMyExpensesTitle => 'My expenses';

  @override
  String get companyMyExpensesEmpty => 'You have no expenses in the flow';

  @override
  String get companyYou => '(you)';

  @override
  String get companyGenerateInvite => 'Generate invite';

  @override
  String get companyInviteCodeTitle => 'Invite code';

  @override
  String get companyInviteCodeHint => 'Share this code. It expires in 7 days.';

  @override
  String get companyCopyCode => 'Copy code';

  @override
  String get companyCodeCopied => 'Code copied.';

  @override
  String get companyLeave => 'Leave company';

  @override
  String get companyLeaveConfirm => 'Leave this company? You will lose access to its data.';

  @override
  String get companyJoinByCode => 'Join with code';

  @override
  String get companyJoinTitle => 'Join a company';

  @override
  String get companyJoinCodeLabel => 'Invite code';

  @override
  String get companyJoin => 'Join';

  @override
  String get companyJoined => 'You joined the company.';

  @override
  String get companyInviteInvalid => 'Invalid or expired invite.';

  @override
  String get companyCategories => 'Categories';

  @override
  String get companyNewCategory => 'New category';

  @override
  String get companyCategoryName => 'Category name';

  @override
  String get companyNoCategories => 'No categories yet.';

  @override
  String get companyNoCategory => 'No category';

  @override
  String get companyCategoryLabel => 'Category (optional)';

  @override
  String get companyDelete => 'Delete';

  @override
  String get companyEditEntry => 'Edit entry';

  @override
  String get companyOverduePayable => 'Overdue payables';

  @override
  String get companyOverdueReceivable => 'Overdue receivables';

  @override
  String get companyDeleteEntry => 'Delete this entry? This can\'t be undone.';

  @override
  String get companyEntryDeleted => 'Entry deleted.';

  @override
  String get companyInviteByEmail => 'Invite by e-mail';

  @override
  String get companyInviteEmailLabel => 'Guest e-mail';

  @override
  String get companyInviteSent => 'Invite sent by e-mail.';

  @override
  String get companyRecurring => 'Recurring';

  @override
  String get companyReports => 'Reports';

  @override
  String get companyMembers => 'Members';

  @override
  String get companySettings => 'Company settings';

  @override
  String get companySwitchCompany => 'Switch company';

  @override
  String get companyComingSoon => 'Coming soon';

  @override
  String get companySettingsSaved => 'Company updated.';

  @override
  String get companyOnlyOwnerEdit => 'Only the owner or an admin can edit the company details.';

  @override
  String get companyRecurringNew => 'New recurring bill';

  @override
  String get companyRecurringNameLabel => 'Name';

  @override
  String get companyRecurringEmpty => 'No recurring bills yet.';

  @override
  String get companyRecurringDueDay => 'Due day';

  @override
  String get companyRecurringGenerate => 'Generate this month\'s entries';

  @override
  String get companyRecurringNothing => 'Nothing to generate this month.';

  @override
  String get companyRecurringGeneratedOk => 'This month\'s entries generated.';

  @override
  String get companyDreTitle => 'Income statement (managerial)';

  @override
  String get companyDreGrossRevenue => 'Gross revenue';

  @override
  String get companyDreExpenses => 'Expenses';

  @override
  String get companyDreResult => 'Result';

  @override
  String get companyDreEmpty => 'No entries this month.';

  @override
  String get companyDreTaxNote => 'Taxes not deducted — see the estimate on the company panel.';

  @override
  String get companyCnaeLabel => 'CNAE (optional)';

  @override
  String get companyEmailLabel => 'Company e-mail (optional)';

  @override
  String get companyPhoneLabel => 'Phone (optional)';

  @override
  String get companyLogoTitle => 'Company logo';

  @override
  String get companyLogoChange => 'Change logo';

  @override
  String get companyLogoPresets => 'Built-in icons';

  @override
  String get companyLogoUpload => 'Upload a photo';

  @override
  String get companyLogoHint => 'JPG, PNG or WebP, up to 5 MB. The image is resized before upload.';

  @override
  String get companyLogoRemove => 'Remove logo';

  @override
  String get companyLogoSaved => 'Logo updated.';

  @override
  String get companyLogoTooLarge => 'That image is over 5 MB. Pick a smaller one.';

  @override
  String get companyMonthlyDas => 'Monthly DAS (estimate)';

  @override
  String get companyPaymentMethod => 'Payment method';

  @override
  String get companyPaymentNone => 'Not specified';

  @override
  String get companyProLabore => 'Pro-labore (owner pay)';

  @override
  String get companyProLaboreIncluded => 'Pro-labore (included)';

  @override
  String get companyEditCategory => 'Edit category';

  @override
  String get companyCategoryLimitField => 'Monthly limit (optional)';

  @override
  String companyCategoryLimit(String value) {
    return 'Limit: $value';
  }

  @override
  String get companyCashFlowProjectionTitle => 'Projected cash flow';

  @override
  String get companyCashFlowOverdue => 'Overdue';

  @override
  String get companyCashFlowNext7 => 'Next 7 days';

  @override
  String get companyCashFlowNext30 => '8 to 30 days';

  @override
  String get companyCashFlowLater => 'After 30 days';

  @override
  String get companyCashFlowNoDate => 'No due date';

  @override
  String get companyCashFlowNet => 'Projected balance';

  @override
  String get companyCashFlowNote => 'Estimate based on pending entries.';

  @override
  String get companyAssistantHint => 'Ask about the company…';

  @override
  String get companyAssistantError => 'I couldn\'t answer right now. Try again.';

  @override
  String get companyAssistantEmpty => 'Ask about the company\'s cash, bills and expenses.';

  @override
  String get companyAssistantQ1 => 'What\'s this month\'s result?';

  @override
  String get companyAssistantQ2 => 'How much do I owe?';

  @override
  String get companyAssistantQ3 => 'How much am I owed?';

  @override
  String get companyAssistantQ4 => 'What are my biggest expenses?';

  @override
  String get companyArchive => 'Archive company';

  @override
  String get companyDangerZone => 'Danger zone';

  @override
  String get companyArchiveConfirmTitle => 'Archive company?';

  @override
  String get companyArchiveConfirmBody =>
      'The company will disappear from every participant\'s list. The data is preserved, but access ends.';

  @override
  String companyArchiveTypeName(String name) {
    return 'Type \"$name\" to confirm';
  }

  @override
  String get companyArchived => 'Company archived.';

  @override
  String get cancel => 'Cancel';

  @override
  String get drawerSectionTools => 'Tools';

  @override
  String get drawerCalculators => 'Calculators';

  @override
  String get calcTitle => 'Calculators';

  @override
  String get calcTabShelf => 'Grocery';

  @override
  String get calcTabFuel => 'Fuel';

  @override
  String get calcDimensionMass => 'Weight';

  @override
  String get calcDimensionVolume => 'Volume';

  @override
  String get calcDimensionCount => 'Units';

  @override
  String get calcProductA => 'Product A';

  @override
  String get calcProductB => 'Product B';

  @override
  String get calcPrice => 'Price';

  @override
  String get calcQuantity => 'Quantity';

  @override
  String get calcUnitGram => 'g';

  @override
  String get calcUnitKilogram => 'kg';

  @override
  String get calcUnitMilliliter => 'ml';

  @override
  String get calcUnitLiter => 'L';

  @override
  String get calcUnitCount => 'pcs';

  @override
  String get calcPer100g => 'per 100 g';

  @override
  String get calcPerKg => 'per kg';

  @override
  String get calcPer100ml => 'per 100 ml';

  @override
  String get calcPerLiter => 'per liter';

  @override
  String get calcPerUnit => 'per unit';

  @override
  String get calcShelfIdle => 'Enter price and quantity for both products to compare.';

  @override
  String calcShelfWinner(String product, String percent, String reference) {
    return '$product is $percent cheaper $reference';
  }

  @override
  String calcShelfTie(String reference) {
    return 'Tie: both cost the same $reference';
  }

  @override
  String calcShelfSaved(String amount, String quantity) {
    return 'You save $amount on the $quantity pack';
  }

  @override
  String get calcErrorInvalidNumber => 'Invalid number';

  @override
  String get calcErrorNonPositive => 'Enter a value greater than zero';

  @override
  String get calcErrorIncompatibleUnits => 'Incompatible units';

  @override
  String get calcInvalidHint => 'Fix the highlighted field to see the result.';

  @override
  String get calcHowTitle => 'How is it calculated?';

  @override
  String get calcShelfHowBody =>
      'We divide each product\'s price by its quantity and compare the cost on the same measure (per 100 g, kg, 100 ml, liter or unit). The percentage shows how much less the cheaper one costs than the pricier one.';

  @override
  String get calcFuelModeEthanol => 'Ethanol × Gasoline';

  @override
  String get calcFuelModeGrades => 'Regular × Premium';

  @override
  String get calcEthanolPrice => 'Ethanol (per liter)';

  @override
  String get calcGasolinePrice => 'Gasoline (per liter)';

  @override
  String get calcUseMyCar => 'Use my car\'s mileage';

  @override
  String get calcUseMyCarHint => 'More precise than the 70% rule';

  @override
  String get calcEthanolKmPerLiter => 'Ethanol (km/l)';

  @override
  String get calcGasolineKmPerLiter => 'Gasoline (km/l)';

  @override
  String get calcFuelIdle => 'Enter the prices per liter to compare.';

  @override
  String get calcFuelGoEthanol => 'Fill up with ethanol';

  @override
  String get calcFuelGoGasoline => 'Fill up with gasoline';

  @override
  String get calcFuelEither => 'Either one';

  @override
  String calcFuelSavings(String percent) {
    return '$percent cheaper per km driven';
  }

  @override
  String calcFuelEitherBody(String percent) {
    return 'The difference per km driven is only $percent.';
  }

  @override
  String calcFuelRatio(String ratio, String threshold) {
    return 'Ethanol costs $ratio of gasoline (limit: $threshold)';
  }

  @override
  String calcFuelCostPerKm(String ethanol, String gasoline) {
    return 'Cost per km: ethanol $ethanol · gasoline $gasoline';
  }

  @override
  String get calcFuelSwappedWarning => 'Check the mileage: ethanol usually yields fewer km/l than gasoline.';

  @override
  String get calcFuelHowBody =>
      'By the standard rule, ethanol pays off when it costs up to 70% of gasoline, because it yields about 30% less per liter. With your car\'s mileage, the limit becomes ethanol km/l ÷ gasoline km/l.';

  @override
  String get calcRegularPrice => 'Regular gasoline (per liter)';

  @override
  String get calcPremiumPrice => 'Premium gasoline (per liter)';

  @override
  String get calcTankLiters => 'Tank (liters)';

  @override
  String get calcTankHint => 'Optional: to calculate a full tank';

  @override
  String get calcGradesIdle => 'Enter the regular and premium prices.';

  @override
  String calcGradesPremiumMore(String percent) {
    return 'Premium costs $percent more';
  }

  @override
  String calcGradesPremiumLess(String percent) {
    return 'Premium is $percent cheaper';
  }

  @override
  String get calcGradesTie => 'Same price per liter';

  @override
  String calcGradesPerLiter(String amount) {
    return '$amount difference per liter';
  }

  @override
  String calcGradesTank(String liters, String amount) {
    return '$liters L tank: $amount difference';
  }

  @override
  String calcGradesTankTotals(String regular, String premium) {
    return 'Regular $regular · Premium $premium';
  }

  @override
  String get calcGradesHowBody =>
      'We compare the price per liter of both and multiply the difference by the tank size to show how much more (or less) you pay to fill up.';

  @override
  String get calcExportExpense => 'Log as expense';

  @override
  String get calcExportShoppingList => 'Add to shopping list';

  @override
  String get calcExpenseShelf => 'Grocery purchase';

  @override
  String calcExpenseFuel(String fuel) {
    return 'Fuel ($fuel)';
  }

  @override
  String get calcFuelEthanol => 'ethanol';

  @override
  String get calcFuelGasoline => 'gasoline';

  @override
  String get calcFuelRegular => 'regular gasoline';

  @override
  String get calcFuelPremium => 'premium gasoline';

  @override
  String calcExpenseSaved(String description, String amount) {
    return '$description · saved $amount';
  }
}
