// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../offline/connectivity_provider.dart';
import '../offline/sync_controller.dart';

/// A slim strip shown under the app bar while the device is offline (or while
/// queued changes are still syncing), reassuring the user their data is the
/// last saved copy and that edits are held until the connection returns.
///
/// Renders nothing when online with an empty outbox, so it costs nothing in the
/// common case. Collapses/expands with an animated size change.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider);
    final sync = ref.watch(syncControllerProvider);
    final l10n = AppLocalizations.of(context);

    // Nothing to say: online and everything already flushed.
    final visible = !online || sync.pending > 0;

    final String message;
    final IconData icon;
    if (!online) {
      message = l10n.offlineBannerTitle;
      icon = Icons.cloud_off_rounded;
    } else if (sync.syncing) {
      message = l10n.offlineBannerSyncing;
      icon = Icons.sync_rounded;
    } else {
      message = l10n.offlineBannerPending(sync.pending);
      icon = Icons.sync_problem_rounded;
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: visible
          ? Material(
              color: AppColors.warning.withValues(alpha: 0.16),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(icon, size: 18, color: AppColors.warning),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          message,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
