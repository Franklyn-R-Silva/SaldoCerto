// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:spring_bottom_sheet/spring_bottom_sheet.dart';

/// Opens a bottom sheet with the app's spring physics, themed to the surface
/// color (so it follows light/dark like the rest of the app).
///
/// Use for **non-keyboard** sheets — info explainers, pickers, menus, detail
/// views. Keyboard forms deliberately stay on [showModalBottomSheet], whose
/// `viewInsets`-driven resize handles the on-screen keyboard better than the
/// snap-based physics here.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  List<double>? snapSizes,
  bool isDismissible = true,
}) {
  return showSpringBottomSheet<T>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surface,
    isDismissible: isDismissible,
    snapSizes: snapSizes,
    builder: builder,
  );
}
