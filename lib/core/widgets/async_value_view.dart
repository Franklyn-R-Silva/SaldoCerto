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
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: localizeError(context, error),
        onRetry: onRetry,
      ),
    );
  }
}
