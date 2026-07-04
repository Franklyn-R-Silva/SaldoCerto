// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../error/error_mapper.dart';
import 'state_views.dart';

/// Renders an [AsyncValue] with consistent loading / error / data handling.
/// Keeps every screen from re-implementing the three-state boilerplate.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  /// Skeleton shown while loading. Defaults to the dashboard-shaped
  /// [LoadingView]; list screens can pass a [ListSkeleton] so the placeholder
  /// matches their content.
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    // Keyed by state so the skeleton crossfades into the content (and to the
    // error view) instead of hard-cutting — the polished, "big app" feel.
    final Widget child = value.when(
      data: (d) => KeyedSubtree(key: const ValueKey('data'), child: data(d)),
      loading: () => KeyedSubtree(
          key: const ValueKey('loading'),
          child: loading ?? const LoadingView()),
      error: (error, _) => KeyedSubtree(
        key: const ValueKey('error'),
        child: ErrorView(
          message: localizeError(context, error),
          onRetry: onRetry,
        ),
      ),
    );

    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: child,
    );
  }
}
