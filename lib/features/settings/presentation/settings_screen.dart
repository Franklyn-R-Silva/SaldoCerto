// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/theme_mode_provider.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/widgets/money_field.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final controller = ref.read(themeModeProvider.notifier);
    final notificationsOn = ref.watch(notificationsEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        children: [
          const _SectionHeader('Aparência'),
          RadioGroup<ThemeMode>(
            groupValue: mode,
            onChanged: (m) {
              if (m != null) controller.setMode(m);
            },
            child: const Column(
              children: [
                _ThemeTile(mode: ThemeMode.system, label: 'Padrão do sistema'),
                _ThemeTile(mode: ThemeMode.light, label: 'Claro'),
                _ThemeTile(mode: ThemeMode.dark, label: 'Escuro'),
              ],
            ),
          ),
          const _SectionHeader('Notificações'),
          SwitchListTile(
            value: notificationsOn,
            title: const Text('Lembrar contas fixas'),
            subtitle: const Text('Aviso no dia do vencimento (9h)'),
            onChanged: (value) async {
              final ok = await ref
                  .read(notificationsEnabledProvider.notifier)
                  .setEnabled(value);
              if (!ok && context.mounted) {
                showErrorSnackBar(
                    context, 'Permissão de notificação negada.');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(title,
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary)),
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
      title: Text(label),
    );
  }
}
