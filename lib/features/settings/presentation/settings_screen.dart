// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/theme_mode_provider.dart';
import '../../../core/formatting/currency.dart';
import '../../../core/formatting/currency_provider.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/password_reset.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final themeController = ref.read(themeModeProvider.notifier);
    final notifPrefs = ref.watch(notificationPreferencesProvider);
    final notifController = ref.read(notificationPreferencesProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final isPrivate = ref.watch(privacyProvider);
    final privacyController = ref.read(privacyProvider.notifier);

    final currency = ref.watch(currencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StaggeredItem(
            index: 0,
            child: _SectionHeader('Privacidade'),
          ),
          StaggeredItem(
            index: 1,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: SwitchListTile(
                  value: isPrivate,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isPrivate
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: scheme.primary,
                      size: 20,
                    ),
                  ),
                  title: const Text('Modo Privacidade',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text(
                      'Oculta saldos e valores em todas as telas'),
                  onChanged: (_) => privacyController.toggle(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const StaggeredItem(
            index: 2,
            child: _SectionHeader('Aparência visual'),
          ),
          StaggeredItem(
            index: 3,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: RadioGroup<ThemeMode>(
                  groupValue: mode,
                  onChanged: (m) {
                    if (m != null) themeController.setMode(m);
                  },
                  child: const Column(
                    children: [
                      _ThemeTile(
                          mode: ThemeMode.system, label: 'Padrão do sistema'),
                      Divider(height: 1),
                      _ThemeTile(mode: ThemeMode.light, label: 'Claro'),
                      Divider(height: 1),
                      _ThemeTile(mode: ThemeMode.dark, label: 'Escuro'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const StaggeredItem(
            index: 4,
            child: _SectionHeader('Notificações e Alertas'),
          ),
          StaggeredItem(
            index: 5,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: notifPrefs.enabled,
                      title: const Text('Ativar notificações no app',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Controle total de lembretes e avisos financeiros'),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      onChanged: (value) async {
                        final ok = await notifController.setMasterEnabled(value);
                        if (!ok && context.mounted) {
                          showErrorSnackBar(
                              context, 'Permissão de notificação negada no SO.');
                        }
                      },
                    ),
                    if (notifPrefs.enabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('Horário das Contas Fixas',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text(
                            'Hora exata em que você receberá o alerta de vencimento'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            notifPrefs.reminderTime.format(context),
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: notifPrefs.reminderTime,
                          );
                          if (picked != null) {
                            await notifController.setReminderTime(picked);
                          }
                        },
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Avisar com antecedência',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [0, 1, 2, 3, 5].map((days) {
                                final isSelected =
                                    notifPrefs.daysInAdvance == days;
                                final label = days == 0
                                    ? 'No dia'
                                    : '$days dia${days > 1 ? "s" : ""} antes';
                                return ChoiceChip(
                                  label: Text(label),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      notifController.setDaysInAdvance(days);
                                    }
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: notifPrefs.dailySummaryEnabled,
                        title: const Text('Lembrete Diário de Gastos',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text(
                            'Aviso diário para manter seus registros atualizados'),
                        onChanged: (val) {
                          notifController.setDailySummary(enabled: val);
                        },
                      ),
                      if (notifPrefs.dailySummaryEnabled)
                        ListTile(
                          title: const Text('Horário do Lembrete Diário',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: scheme.tertiary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              notifPrefs.dailySummaryTime.format(context),
                              style: TextStyle(
                                color: scheme.tertiary,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: notifPrefs.dailySummaryTime,
                            );
                            if (picked != null) {
                              await notifController.setDailySummary(
                                  time: picked);
                            }
                          },
                        ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: notifPrefs.budgetAlertsEnabled,
                        title: const Text('Alerta de Estouro de Orçamento',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text(
                            'Avisa quando uma categoria passa do limite do mês'),
                        onChanged: (val) {
                          unawaited(notifController.setBudgetAlerts(val));
                        },
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: AnimatedPressCard(
                          onTap: () async {
                            await NotificationService.instance
                                .showTestNotification();
                            if (context.mounted) {
                              showSuccessSnackBar(context,
                                  'Notificação de teste disparada!');
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_active_rounded,
                                    color: scheme.onPrimaryContainer,
                                    size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Testar Notificação Agora',
                                  style: TextStyle(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const StaggeredItem(
            index: 6,
            child: _SectionHeader('Moeda'),
          ),
          StaggeredItem(
            index: 7,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.attach_money_rounded,
                        color: scheme.primary, size: 20),
                  ),
                  title: const Text('Moeda de exibição',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Símbolo usado em todos os valores'),
                  trailing: DropdownButton<String>(
                    value: currency.code,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(12),
                    items: [
                      for (final c in AppCurrency.all)
                        DropdownMenuItem(
                          value: c.code,
                          child: Text(c.label),
                        ),
                    ],
                    onChanged: (code) {
                      if (code != null) {
                        unawaited(ref
                            .read(currencyProvider.notifier)
                            .setCurrency(AppCurrency.fromCode(code)));
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const StaggeredItem(
            index: 8,
            child: _SectionHeader('Conta'),
          ),
          StaggeredItem(
            index: 9,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.lock_outline_rounded,
                            color: scheme.primary, size: 20),
                      ),
                      title: const Text('Alterar senha',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('Defina uma nova senha de acesso'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          showUpdatePasswordSheet(context, dismissible: true),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.delete_forever_rounded,
                            color: scheme.error, size: 20),
                      ),
                      title: Text('Excluir minha conta',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: scheme.error)),
                      subtitle: const Text(
                          'Apaga permanentemente sua conta e todos os dados'),
                      onTap: () => _confirmDeleteAccount(context, ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-step destructive confirmation, then permanently deletes the account via
/// [AuthRepository.deleteAccount]. On success the auth-state change makes the
/// router redirect back to login.
Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final scheme = Theme.of(context).colorScheme;

  final step1 = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
      title: const Text('Excluir sua conta?'),
      content: const Text(
        'Isso apaga PERMANENTEMENTE sua conta, lançamentos, orçamentos, metas, '
        'carteiras e contas fixas. Esta ação não pode ser desfeita.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Continuar'),
        ),
      ],
    ),
  );
  if (step1 != true || !context.mounted) return;

  final step2 = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Tem certeza absoluta?'),
      content: const Text(
          'Confirme para excluir definitivamente sua conta. Não há como voltar.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Voltar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Excluir definitivamente'),
        ),
      ],
    ),
  );
  if (step2 != true || !context.mounted) return;

  // Blocking spinner while the RPC runs.
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  ));

  try {
    await ref.read(authRepositoryProvider).deleteAccount();
    // Success: the router redirects to login. Close the spinner if still up.
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  } catch (e) {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop(); // dismiss spinner
      showErrorSnackBar(context, mapError(e).message);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.mode, required this.label});
  final ThemeMode mode;
  final String label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      value: mode,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}
