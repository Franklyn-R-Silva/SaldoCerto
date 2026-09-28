// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/features/calculators/application/calculator_status.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/calculator_labels.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// The pinned result area of a calculator, reacting to [CalculatorStatus] as
/// the user types:
/// - Idle → a quiet hint of what's still missing;
/// - Invalid → what's wrong (the field itself also shows it inline);
/// - Ready → [readyBuilder] with the answer.
///
/// Switching between those states cross-fades; typing within Ready updates in
/// place (same key) so the number doesn't flicker on every keystroke. A live
/// region, so screen readers announce the new result.
class CalculationResultCard<T> extends StatelessWidget {
  const CalculationResultCard({super.key, required this.status, required this.idleMessage, required this.readyBuilder});

  final CalculatorStatus<T> status;
  final String idleMessage;
  final Widget Function(BuildContext context, T result) readyBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final child = switch (status) {
      CalculatorIdle() => _StatusMessage(
        key: const ValueKey('idle'),
        icon: Icons.calculate_outlined,
        text: idleMessage,
        color: scheme.onSurfaceVariant,
      ),
      CalculatorInvalid(:final error) => _StatusMessage(
        key: const ValueKey('invalid'),
        icon: Icons.error_outline_rounded,
        text: '${calculatorErrorText(l10n, error)}. ${l10n.calcInvalidHint}',
        color: scheme.error,
      ),
      CalculatorReady(:final result) => KeyedSubtree(
        key: const ValueKey('ready'),
        child: readyBuilder(context, result),
      ),
    };

    return Semantics(
      liveRegion: true,
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(duration: AppMotion.base, child: child),
          ),
        ),
      ),
    );
  }
}

/// A calculator tab's layout: an optional fixed [header], the [result] pinned
/// above the fields, and the scrollable [body] below.
///
/// The result stays visible while the keyboard is open, but is capped at half
/// the available height (scrolling inside when longer), so a small phone with
/// the keyboard up or a large accessibility text scale never overflows.
class PinnedResultLayout extends StatelessWidget {
  const PinnedResultLayout({super.key, this.header, required this.result, required this.body});

  final Widget? header;
  final Widget result;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          if (header != null)
            Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0), child: header),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              header == null ? AppSpacing.md : AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight / 2),
              child: SingleChildScrollView(child: result),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({super.key, required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// A secondary line under a result headline: label on the left, value on the
/// right, highlighted when it is the winning option.
class ResultLine extends StatelessWidget {
  const ResultLine({super.key, required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: highlight ? AppColors.income : theme.colorScheme.onSurfaceVariant,
      fontWeight: highlight ? FontWeight.w600 : null,
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          if (highlight) ...[
            const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.income),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(
            child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(value, style: style, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
