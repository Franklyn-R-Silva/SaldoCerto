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
  String get dashboardUncategorized => 'Uncategorized';

  @override
  String get dashboardSpendingByCategory => 'Spending by category';

  @override
  String get dashboardNoSpending => 'No spending recorded this month.';

  @override
  String get dashboardTotal => 'Total';

  @override
  String dashboardChartSemantics(String details) {
    return 'Spending by category chart. $details';
  }

  @override
  String get dashboardBudgetsByCategory => 'Budgets by category';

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
  String get txEmptyMonth => 'No entries this month.\nTap \"Add\" to create one.';

  @override
  String get txEmptyFiltered => 'No entries found for the selected filters.';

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
  String get txAmountTotal => 'Total amount';

  @override
  String get txAmount => 'Amount';

  @override
  String get txDescriptionLabel => 'Description or title';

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
}
