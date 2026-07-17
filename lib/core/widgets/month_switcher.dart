// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import '../../features/transactions/presentation/transactions_controller.dart';
import '../formatting/formatters.dart';
import 'animations/animated_press_card.dart';
import 'month_year_picker.dart';

/// Prev / current-month / next control bound to [selectedMonthProvider].
class MonthSwitcher extends ConsumerWidget {
  const MonthSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final controller = ref.read(selectedMonthProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              label: l10n.monthSwitcherPrev,
              child: AnimatedPressCard(
                onTap: controller.previous,
                borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_left_rounded, size: 22),
                ),
              ),
            ),
            // Tapping the label opens a month/year picker; the arrows still
            // step one month at a time.
            AnimatedPressCard(
              borderRadius: const BorderRadius.all(Radius.circular(AppRadii.lg)),
              onTap: () async {
                final picked =
                    await showMonthYearPicker(context, initial: month);
                if (picked != null) controller.set(picked);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.base,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                        CurvedAnimation(
                            parent: animation, curve: Curves.easeOutCubic),
                      ),
                      child: child,
                    ),
                  ),
                  child: Row(
                    key: ValueKey(month),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Formatters.monthYear(month),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 22,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: l10n.monthSwitcherNext,
              child: AnimatedPressCard(
                onTap: controller.next,
                borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_right_rounded, size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
