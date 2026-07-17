// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import '../../features/profile/data/profile_repository.dart';
import '../supabase/supabase_providers.dart';

/// Renders the user's Google/OAuth profile picture (`avatar_url` or `picture`).
/// Falls back to initials if no photo is available or if network fails.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    this.radius = 28,
    this.style,
    this.showBorder = true,
  });

  final double radius;
  final TextStyle? style;
  final bool showBorder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(profileProvider).asData?.value;

    final name = profile?.fullName ?? '';
    final email = user?.email ?? '';
    final initials = _getInitials(name, email);

    final metadata = user?.userMetadata;
    final avatarUrl =
        (metadata?['avatar_url'] ?? metadata?['picture'])?.toString().trim();

    final fallbackContent = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            Color.lerp(scheme.primaryContainer, scheme.primary, 0.25)!,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: style ??
            TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              fontSize: radius * 0.75,
            ),
      ),
    );

    Widget avatarContent;
    if (avatarUrl == null || avatarUrl.isEmpty) {
      avatarContent = fallbackContent;
    } else {
      avatarContent = ClipOval(
        child: Image.network(
          avatarUrl,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallbackContent,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return fallbackContent;
          },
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
            ? Border.all(
                color: scheme.surface,
                width: 2.5,
              )
            : null,
      ),
      child: avatarContent,
    );
  }

  String _getInitials(String name, String email) {
    if (name.isNotEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.length > 1) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return name[0].toUpperCase();
    }
    if (email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return '?';
  }
}
