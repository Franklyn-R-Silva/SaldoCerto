// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../app/theme/app_theme.dart';
import 'app_bottom_sheet.dart';

/// A small tappable "(i)" that opens a plain-language explanation of a concept.
///
/// The app's audience is non-technical, so financial jargon ("saldo", "50/30/20",
/// "não alocado", "competência"…) needs a one-tap explainer next to it. Place
/// this beside a label or section title; tapping opens [showInfoSheet].
class InfoHint extends StatelessWidget {
  const InfoHint({
    super.key,
    required this.title,
    required this.message,
    this.color,
    this.size = 18,
  });

  /// Short concept name shown as the sheet's heading (e.g. "O que é o saldo?").
  final String title;

  /// Plain-language explanation shown in the sheet body.
  final String message;

  /// Icon tint; defaults to the muted on-surface color.
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${l10n.infoHintLabel}: $title',
      child: InkResponse(
        // Floor the splash/hit radius at 24 (48dp diameter) so the smaller
        // inline hints (size 14–16 next to titles) still meet the Material
        // minimum tap target instead of an ~40dp one.
        radius: size + 6 < 24 ? 24 : size + 6,
        onTap: () => showInfoSheet(context, title: title, message: message),
        child: Icon(
          Icons.info_outline_rounded,
          size: size,
          color: color ?? scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Opens the plain-language explainer sheet used by [InfoHint]. Exposed so a
/// label's own tap (not just the icon) can trigger the same help.
Future<void> showInfoSheet(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showAppSheet<void>(
    context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final l10n = AppLocalizations.of(ctx);
      return Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(Icons.lightbulb_outline_rounded,
                      color: theme.colorScheme.primary, size: 22),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.lg)),
              ),
              child: Text(l10n.commonGotIt),
            ),
          ],
        ),
      );
    },
  );
}
