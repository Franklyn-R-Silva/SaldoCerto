// Flutter imports:
import 'package:flutter/material.dart';

/// A badge shown on a drawer entry. Either a short text ("New") or a count.
class DrawerBadge {
  const DrawerBadge.text(this.text) : count = null;
  const DrawerBadge.count(this.count) : text = null;

  final String? text;
  final int? count;

  /// The visible label, or null when a count badge is 0 (hidden).
  String? get label {
    if (text != null) return text;
    final c = count ?? 0;
    return c > 0 ? (c > 99 ? '99+' : '$c') : null;
  }

  /// Count badges use the "expense" red accent; text badges use the primary
  /// container tint (resolved in the UI).
  bool get isCount => count != null;
}

/// The identity block at the top of the drawer: an avatar plus one or two lines
/// of text. Personal mode shows the signed-in user (photo, name, e-mail);
/// company mode shows the active company (logo, name, CNPJ).
///
/// Only the CONTENT is supplied here — `AppDrawer` keeps drawing the layout
/// itself (rail avatar + expand button, or avatar + two lines + collapse
/// button), so the two modes cannot drift apart visually the way two separate
/// header widgets would.
class DrawerHeaderData {
  const DrawerHeaderData({
    required this.avatar,
    required this.title,
    required this.heroTag,
    this.subtitle,
    this.onTap,
  });

  /// Builds the avatar at the radius the drawer asks for (20 in the collapsed
  /// rail, 24 when expanded).
  final Widget Function(double radius) avatar;

  final String title;

  /// Second line, hidden when null or empty.
  final String? subtitle;

  /// Tapping the text block — edit name (personal) / company settings.
  final VoidCallback? onTap;

  /// Must be unique per mode: a shared tag would make the personal and the
  /// company avatar fight over the same Hero during a route transition.
  final String heroTag;
}

/// One item in the side drawer. Sealed so the UI can switch exhaustively.
sealed class DrawerEntry {
  const DrawerEntry();
}

/// A non-interactive section label (Conta / Análise / App). Renders as a divider
/// in the collapsed rail.
class DrawerSection extends DrawerEntry {
  const DrawerSection(this.label);
  final String label;
}

/// A tappable destination. [onOpen] performs the navigation (it receives the
/// drawer's own context, already inside the Navigator).
class DrawerLink extends DrawerEntry {
  const DrawerLink({
    required this.id,
    required this.icon,
    required this.label,
    required this.onOpen,
    this.badge,
    this.danger = false,
  });

  final String id;
  final IconData icon;
  final String label;
  final void Function(BuildContext context) onOpen;
  final DrawerBadge? badge;

  /// Destructive styling (e.g. Sign out).
  final bool danger;
}

/// An expandable group (e.g. Relatórios → sub-reports). Expands inline when the
/// drawer is expanded; opens a flyout when collapsed to the rail.
class DrawerGroup extends DrawerEntry {
  const DrawerGroup({
    required this.id,
    required this.icon,
    required this.label,
    required this.children,
    this.badge,
  });

  final String id;
  final IconData icon;
  final String label;
  final List<DrawerLink> children;
  final DrawerBadge? badge;
}
