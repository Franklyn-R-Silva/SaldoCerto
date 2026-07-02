// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/theme_mode_provider.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/money_field.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final controller = ref.read(themeModeProvider.notifier);
    final notificationsOn = ref.watch(notificationsEnabledProvider);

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
            child: _SectionHeader('Aparência visual'),
          ),
          StaggeredItem(
            index: 1,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: RadioGroup<ThemeMode>(
                  groupValue: mode,
                  onChanged: (m) {
                    if (m != null) controller.setMode(m);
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
          const SizedBox(height: 16),
          const StaggeredItem(
            index: 2,
            child: _SectionHeader('Notificações e Alertas'),
          ),
          StaggeredItem(
            index: 3,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: SwitchListTile(
                  value: notificationsOn,
                  title: const Text('Lembrar contas fixas',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Aviso no dia do vencimento às 9h'),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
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
              ),
            ),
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
