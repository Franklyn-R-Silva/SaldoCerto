// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../features/profile/data/profile_repository.dart';
import '../supabase/supabase_providers.dart';

/// Renders the user's Google/OAuth profile picture (`avatar_url` or `picture`).
/// Falls back to initials if no photo is available or if network fails.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    this.radius = 28,
    this.style,
  });

  final double radius;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(profileProvider).asData?.value;
    
    final name = profile?.fullName ?? '';
    final email = user?.email ?? '';
    final initials = _getInitials(name, email);

    final metadata = user?.userMetadata;
    final avatarUrl = (metadata?['avatar_url'] ?? metadata?['picture'])?.toString().trim();

    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        initials,
        style: style ??
            TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              fontSize: radius * 0.7,
            ),
      ),
    );

    if (avatarUrl == null || avatarUrl.isEmpty) {
      return fallback;
    }

    return ClipOval(
      child: Image.network(
        avatarUrl,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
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
