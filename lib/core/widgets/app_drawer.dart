// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/theme_mode_provider.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/edit_name_dialog.dart';
import '../supabase/supabase_providers.dart';
import '../version/app_version.dart';
import 'animations/animated_press_card.dart';
import 'drawer/drawer_menu.dart';
import 'drawer/drawer_model.dart';
import 'drawer/drawer_providers.dart';
import 'user_avatar.dart';

const double _kRailWidth = 76;
const double _kExpandedWidth = 300;

/// Collapsible app navigation drawer. Two states, both themed by the app (not a
/// fixed palette): an expanded panel with search, section labels, a selected
/// pill, badges, expandable groups and a dark-mode toggle; and a narrow icon
/// rail where groups open as flyouts. The collapse state is a device-wide UI
/// preference (see [drawerCollapsedProvider]).
class AppDrawer extends ConsumerStatefulWidget {
  const AppDrawer({super.key, this.sectionsBuilder, this.headerBuilder});

  /// Supplies the drawer's menu entries. Defaults to the personal
  /// [buildDrawerSections]; the company shell passes its own builder so the
  /// chrome (header, search, rail, footer) stays identical between modes and
  /// only the destinations change — switching modes shows no visible difference.
  final List<DrawerEntry> Function(
      BuildContext context, WidgetRef ref, AppLocalizations l10n)? sectionsBuilder;

  /// Supplies WHO the drawer belongs to. Defaults to
  /// [buildPersonalDrawerHeader] (avatar + name + e-mail of the signed-in
  /// user); the company drawer passes the active company instead (logo + name
  /// + CNPJ). The layout around it is drawn by this widget either way.
  final DrawerHeaderData Function(
      BuildContext context, WidgetRef ref, AppLocalizations l10n)? headerBuilder;

  @override
  ConsumerState<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends ConsumerState<AppDrawer> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  final _expandedGroups = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Diacritic-insensitive contains, matching the Help screen's search.
  bool _matches(String text) {
    if (_query.isEmpty) return true;
    String norm(String s) {
      s = s.toLowerCase();
      const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
      const to = 'aaaaaeeeeiiiiooooouuuucn';
      final b = StringBuffer();
      for (final ch in s.split('')) {
        final i = from.indexOf(ch);
        b.write(i >= 0 ? to[i] : ch);
      }
      return b.toString();
    }

    return norm(text).contains(norm(_query));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final collapsed = ref.watch(drawerCollapsedProvider);
    final width = collapsed ? _kRailWidth : _kExpandedWidth;

    return AnimatedContainer(
      duration: AppMotion.base,
      curve: Curves.easeOutCubic,
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      // Lay the content out at its natural width regardless of the animating
      // container width, so the width tween never under-constrains it (no
      // overflow); the container clips the reveal.
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        maxWidth: double.infinity,
        child: SizedBox(
          width: width,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(collapsed, scheme, l10n),
                  _buildSearch(collapsed, scheme, l10n),
                  Expanded(child: _buildMenu(collapsed, scheme, l10n)),
                  const Divider(height: 1),
                  _buildFooter(collapsed, scheme, l10n),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---- Header --------------------------------------------------------------

  Widget _buildHeader(
      bool collapsed, ColorScheme scheme, AppLocalizations l10n) {
    final data =
        (widget.headerBuilder ?? buildPersonalDrawerHeader)(context, ref, l10n);

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          children: [
            Hero(tag: data.heroTag, child: data.avatar(20)),
            const SizedBox(height: AppSpacing.sm),
            IconButton(
              tooltip: l10n.drawerExpand,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () =>
                  ref.read(drawerCollapsedProvider.notifier).set(false),
            ),
          ],
        ),
      );
    }

    final subtitle = data.subtitle ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
      child: Row(
        children: [
          Hero(tag: data.heroTag, child: data.avatar(24)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: GestureDetector(
              onTap: data.onTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, fontSize: 12),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.drawerCollapse,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () =>
                ref.read(drawerCollapsedProvider.notifier).set(true),
          ),
        ],
      ),
    );
  }

  // ---- Search --------------------------------------------------------------

  Widget _buildSearch(
      bool collapsed, ColorScheme scheme, AppLocalizations l10n) {
    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: IconButton(
          tooltip: l10n.drawerSearchHint,
          icon: const Icon(Icons.search_rounded),
          onPressed: () {
            ref.read(drawerCollapsedProvider.notifier).set(false);
            WidgetsBinding.instance.addPostFrameCallback(
                (_) => _searchFocus.requestFocus());
          },
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        onChanged: (v) => setState(() => _query = v),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.drawerSearchHint,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ---- Menu ----------------------------------------------------------------

  Widget _buildMenu(
      bool collapsed, ColorScheme scheme, AppLocalizations l10n) {
    final entries =
        (widget.sectionsBuilder ?? buildDrawerSections)(context, ref, l10n);
    final selected = ref.watch(drawerSelectedProvider);

    // Search mode: flatten to matching links (sections/group headers dropped).
    if (_query.isNotEmpty) {
      final matches = <DrawerLink>[];
      for (final e in entries) {
        if (e is DrawerLink && _matches(e.label)) {
          matches.add(e);
        } else if (e is DrawerGroup) {
          matches.addAll(e.children.where((c) => _matches(c.label)));
        }
      }
      if (matches.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(l10n.drawerNoResults,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        children: [
          for (final link in matches)
            _linkTile(link, selected == link.id, scheme, indent: false),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      children: [
        for (final e in entries) _entry(e, collapsed, selected, scheme, l10n),
      ],
    );
  }

  Widget _entry(DrawerEntry e, bool collapsed, String? selected,
      ColorScheme scheme, AppLocalizations l10n) {
    return switch (e) {
      DrawerSection(:final label) => collapsed
          ? const Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Divider(height: 1),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm, AppSpacing.md, AppSpacing.sm, AppSpacing.xs),
              child: Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  letterSpacing: 1.0,
                ),
              ),
            ),
      DrawerLink() => collapsed
          ? _railLink(e, selected == e.id, scheme)
          : _linkTile(e, selected == e.id, scheme, indent: false),
      DrawerGroup() => collapsed
          ? _railGroup(e, selected, scheme)
          : _groupTile(e, selected, scheme),
    };
  }

  // ---- Expanded tiles ------------------------------------------------------

  Widget _linkTile(DrawerLink link, bool isSelected, ColorScheme scheme,
      {required bool indent}) {
    final tint = link.danger ? scheme.error : scheme.onSurface;
    final fg = isSelected ? scheme.onPrimary : tint;
    return Padding(
      padding: EdgeInsets.only(
          bottom: 2, left: indent ? AppSpacing.lg : 0),
      child: AnimatedPressCard(
        onTap: () => _openLink(link),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.md)),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Row(
            children: [
              Icon(link.icon, size: 20, color: fg),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  link.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              if (link.badge != null) _badge(link.badge!, isSelected, scheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupTile(DrawerGroup group, String? selected, ColorScheme scheme) {
    final open = _expandedGroups.contains(group.id);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: AnimatedPressCard(
            onTap: () => setState(() {
              open
                  ? _expandedGroups.remove(group.id)
                  : _expandedGroups.add(group.id);
            }),
            borderRadius: const BorderRadius.all(Radius.circular(AppRadii.md)),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 12),
              child: Row(
                children: [
                  Icon(group.icon, size: 20, color: scheme.onSurface),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      group.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (group.badge != null)
                    _badge(group.badge!, false, scheme),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AppMotion.base,
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: open
              ? Column(
                  children: [
                    for (final child in group.children)
                      _linkTile(child, selected == child.id, scheme,
                          indent: true),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  // ---- Rail (collapsed) tiles ---------------------------------------------

  Widget _railLink(DrawerLink link, bool isSelected, ColorScheme scheme) {
    return _RailButton(
      icon: link.icon,
      tooltip: link.label,
      selected: isSelected,
      danger: link.danger,
      badge: link.badge,
      scheme: scheme,
      onTap: () => _openLink(link),
    );
  }

  Widget _railGroup(DrawerGroup group, String? selected, ColorScheme scheme) {
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor:
            WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md))),
        padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: AppSpacing.xs)),
      ),
      menuChildren: [
        // Group name as a non-interactive header, like the reference flyout.
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
          child: Text(
            group.label,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Divider(height: 1),
        for (final child in group.children)
          MenuItemButton(
            leadingIcon: Icon(child.icon, size: 20, color: scheme.onSurface),
            onPressed: () => _openLink(child),
            child: Text(child.label),
          ),
      ],
      builder: (context, controller, _) => _RailButton(
        icon: group.icon,
        tooltip: group.label,
        selected: group.children.any((c) => c.id == selected),
        scheme: scheme,
        badge: group.badge,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  // ---- Footer --------------------------------------------------------------

  Widget _buildFooter(
      bool collapsed, ColorScheme scheme, AppLocalizations l10n) {
    final mode = ref.watch(themeModeProvider);
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final isDark =
        mode == ThemeMode.dark || (mode == ThemeMode.system && platformDark);
    void toggleTheme() => ref
        .read(themeModeProvider.notifier)
        .setMode(isDark ? ThemeMode.light : ThemeMode.dark);

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: [
            IconButton(
              tooltip: l10n.drawerDarkMode,
              icon: Icon(isDark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded),
              onPressed: toggleTheme,
            ),
            IconButton(
              tooltip: l10n.drawerLogout,
              icon: Icon(Icons.logout_rounded, color: scheme.error),
              onPressed: _confirmSignOut,
            ),
          ],
        ),
      );
    }

    final version = ref.watch(appVersionProvider).asData?.value ?? '';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Row(
            children: [
              Icon(
                  isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(l10n.drawerDarkMode,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Switch(value: isDark, onChanged: (_) => toggleTheme()),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: AnimatedPressCard(
            onTap: _confirmSignOut,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadii.md)),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.logout_rounded, size: 20, color: scheme.error),
                  const SizedBox(width: AppSpacing.md),
                  Text(l10n.drawerLogout,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: scheme.error)),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 4),
          child: Text(
            version.isEmpty ? 'SaldoCerto' : 'SaldoCerto $version',
            style: TextStyle(
                color: scheme.onSurfaceVariant, fontSize: 11),
          ),
        ),
      ],
    );
  }

  // ---- Shared bits ---------------------------------------------------------

  Widget _badge(DrawerBadge badge, bool onPill, ColorScheme scheme) {
    final label = badge.label;
    if (label == null) return const SizedBox.shrink();
    final Color bg;
    final Color fg;
    if (badge.isCount) {
      bg = AppColors.expense;
      fg = Colors.white;
    } else {
      bg = onPill ? scheme.onPrimary : scheme.primaryContainer;
      fg = onPill ? scheme.primary : scheme.onPrimaryContainer;
    }
    return Container(
      margin: const EdgeInsets.only(left: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: fg, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }

  void _openLink(DrawerLink link) {
    ref.read(drawerSelectedProvider.notifier).select(link.id);
    link.onOpen(context);
  }

  Future<void> _confirmSignOut() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.drawerLogoutTitle),
        content: Text(l10n.drawerLogoutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(l10n.drawerLogout),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (mounted) Navigator.pop(context); // close the drawer
    await ref.read(authControllerProvider.notifier).signOut();
  }
}

/// The personal drawer's identity: the signed-in user's photo, name and
/// e-mail, with a tap that opens the rename dialog. This is [AppDrawer]'s
/// default header — the company drawer supplies its own (see
/// `buildCompanyDrawerHeader`) and the surrounding layout is shared.
DrawerHeaderData buildPersonalDrawerHeader(
    BuildContext context, WidgetRef ref, AppLocalizations l10n) {
  final name = ref.watch(profileProvider).asData?.value.fullName ?? '';
  final email = ref.watch(currentUserProvider)?.email ?? '';
  return DrawerHeaderData(
    heroTag: 'user_profile_avatar',
    avatar: (radius) => UserAvatar(radius: radius, showBorder: true),
    title: name.isEmpty ? 'SaldoCerto' : name,
    subtitle: email,
    onTap: () => showEditNameDialog(context, currentName: name),
  );
}

/// A single icon button in the collapsed rail: tooltip, selected pill, optional
/// badge dot.
class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.scheme,
    required this.onTap,
    this.danger = false,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;
  final bool danger;
  final DrawerBadge? badge;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? scheme.onPrimary
        : (danger ? scheme.error : scheme.onSurface);
    final showDot = badge?.label != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
      child: Tooltip(
        message: tooltip,
        child: AnimatedPressCard(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadii.md)),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: selected ? scheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 22, color: fg),
                if (showDot)
                  Positioned(
                    top: 8,
                    right: 14,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: badge!.isCount
                            ? AppColors.expense
                            : scheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.surface, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
