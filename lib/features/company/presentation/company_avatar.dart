// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../domain/company.dart';
import '../domain/company_logos.dart';

/// The company's visual identity, in the same shape and sizes as the personal
/// [UserAvatar] so the drawer header looks identical between modes.
///
/// Three sources, in order: the uploaded photo ([logoUrl]), one of the built-in
/// presets ([logoIcon] + [logoColor], drawn as a gradient badge), or the
/// initials of [name]. A photo that fails to load falls back to the next source
/// instead of showing a broken image.
class CompanyAvatar extends StatelessWidget {
  const CompanyAvatar({
    super.key,
    required this.name,
    this.logoUrl,
    this.logoIcon,
    this.logoColor,
    this.radius = 28,
    this.showBorder = true,
  });

  /// Reads the identity straight off a [Company]. The unbundled constructor is
  /// still there for the picker, which previews a choice not yet saved.
  CompanyAvatar.of(
    Company company, {
    super.key,
    this.radius = 28,
    this.showBorder = true,
  })  : name = company.name,
        logoUrl = company.logoUrl,
        logoIcon = company.logoIcon,
        logoColor = company.logoColor;

  final String name;
  final String? logoUrl;
  final String? logoIcon;
  final int? logoColor;
  final double radius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = radius * 2;
    final url = logoUrl?.trim() ?? '';

    final fallback = _presetOrInitials(scheme, size);

    final Widget content;
    if (url.isEmpty) {
      content = fallback;
    } else {
      content = ClipOval(
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : fallback,
        ),
      );
    }

    return AnimatedContainer(
      duration: AppMotion.base,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: showBorder
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
        border: showBorder
            ? Border.all(color: scheme.surface, width: 2.5)
            : null,
      ),
      child: content,
    );
  }

  /// The preset badge when an icon was chosen, otherwise the name's initials on
  /// the theme's primary container — the same fallback the personal avatar uses.
  Widget _presetOrInitials(ColorScheme scheme, double size) {
    final key = logoIcon?.trim() ?? '';
    final hasPreset = key.isNotEmpty;
    final base = hasPreset
        ? Color(logoColor ?? CompanyLogos.colorOf(key))
        : scheme.primaryContainer;
    final top = hasPreset
        ? Color.lerp(base, Colors.white, 0.28) ?? base
        : base;
    final bottom = hasPreset
        ? base
        : Color.lerp(base, scheme.primary, 0.25) ?? base;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
      alignment: Alignment.center,
      child: hasPreset
          ? Icon(
              CompanyLogos.resolve(key),
              size: size * 0.55,
              color: Colors.white,
            )
          : Text(
              _initials(name),
              style: TextStyle(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.75,
              ),
            ),
    );
  }

  static String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }
}
