// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../features/about/presentation/about_screen.dart';
import '../../features/accounts/presentation/accounts_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../supabase/supabase_providers.dart';
import '../version/app_version.dart';

/// App navigation drawer (hamburger menu) with the secondary pages.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.pop(context); // close the drawer first
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = ref.watch(profileProvider).asData?.value.fullName ?? '';
    final email = ref.watch(currentUserProvider)?.email ?? '';
    final version = ref.watch(appVersionProvider).asData?.value ?? '';
    final initials = _initials(name, email);

    return Drawer(
      child: Column(
        children: [
          // Gradient header with an initials avatar.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary, scheme.primary.withValues(alpha: 0.75)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: scheme.onPrimary.withValues(alpha: 0.2),
                  child: Text(initials,
                      style: TextStyle(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 20)),
                ),
                const SizedBox(height: 12),
                Text(
                  name.isEmpty ? 'SaldoCerto' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: scheme.onPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700),
                ),
                if (email.isNotEmpty)
                  Text(email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: scheme.onPrimary.withValues(alpha: 0.85))),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                const _SectionLabel('Conta'),
                _DrawerItem(
                  icon: Icons.person_outline,
                  label: 'Perfil',
                  onTap: () => _open(context, const ProfileScreen()),
                ),
                _DrawerItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Carteiras',
                  onTap: () => _open(context, const AccountsScreen()),
                ),
                _DrawerItem(
                  icon: Icons.savings_outlined,
                  label: 'Metas de economia',
                  onTap: () => _open(context, const GoalsScreen()),
                ),
                const _SectionLabel('Análise'),
                _DrawerItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Relatórios',
                  onTap: () => _open(context, const ReportsScreen()),
                ),
                const _SectionLabel('App'),
                _DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Configurações',
                  onTap: () => _open(context, const SettingsScreen()),
                ),
                _DrawerItem(
                  icon: Icons.info_outline,
                  label: 'Sobre',
                  onTap: () => _open(context, const AboutScreen()),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _DrawerItem(
            icon: Icons.logout,
            label: 'Sair',
            danger: true,
            onTap: () {
              Navigator.pop(context);
              ref.read(authControllerProvider.notifier).signOut();
            },
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 4),
            child: Text(
              version.isEmpty ? 'SaldoCerto' : 'SaldoCerto $version',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name, String email) {
    final source = name.trim().isNotEmpty ? name.trim() : email;
    if (source.isEmpty) return 'S';
    final parts = source.split(RegExp(r'[\s@.]+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return source[0].toUpperCase();
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.elementAt(1)[0] : '';
    return (first + last).toUpperCase();
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Text(label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          )),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = danger ? scheme.error : scheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: tint.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: tint),
        ),
        title: Text(label,
            style: TextStyle(
                fontWeight: FontWeight.w500,
                color: danger ? scheme.error : null)),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        onTap: onTap,
      ),
    );
  }
}
