// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/spending_pie.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/trend_bar_chart.dart';

/// A swipeable carousel of the dashboard charts: spending-by-category donut and
/// the 6-month income/expense trend, with page-dot indicators.
///
/// Each page sizes to its own content (no inner scroll): the carousel height
/// animates to the active page, so hiding the pie legend shrinks the card and
/// showing it grows the card.
class ChartsCarousel extends StatefulWidget {
  const ChartsCarousel({super.key});

  @override
  State<ChartsCarousel> createState() => _ChartsCarouselState();
}

class _ChartsCarouselState extends State<ChartsCarousel> {
  final _controller = PageController();
  int _page = 0;

  /// Measured natural height of each page, so the container can size to the
  /// active one instead of a fixed height (which would force an inner scroll).
  final _heights = <int, double>{};

  static const _pages = <Widget>[SpendingPie(), TrendBarChart()];

  void _report(int i, double height) {
    if (_heights[i] != height) {
      setState(() => _heights[i] = height);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Fall back to a sensible height until the active page is first measured.
    final height = _heights[_page] ?? 320;

    return Column(
      children: [
        AnimatedContainer(
          duration: AppMotion.base,
          curve: Curves.easeOutCubic,
          height: height,
          child: PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            children: [
              for (var i = 0; i < _pages.length; i++)
                // OverflowBox loosens the vertical constraint the PageView imposes
                // so the page reports its *natural* height; _MeasureSize feeds it
                // back and the container animates to it.
                OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: _MeasureSize(
                    onChange: (s) => _report(i, s.height),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: _pages[i]),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _pages.length; i++)
              AnimatedContainer(
                duration: AppMotion.base,
                curve: Curves.easeOut,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _page == i ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _page == i ? scheme.primary : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Reports its child's laid-out size (on first layout and whenever it changes),
/// via a post-frame callback so callers can safely `setState`.
class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});
  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) => _MeasureSizeRenderObject(onChange);

  @override
  void updateRenderObject(BuildContext context, _MeasureSizeRenderObject renderObject) {
    renderObject.onChange = onChange;
  }
}

class _MeasureSizeRenderObject extends RenderProxyBox {
  _MeasureSizeRenderObject(this.onChange);
  ValueChanged<Size> onChange;
  Size? _old;

  @override
  void performLayout() {
    super.performLayout();
    final newSize = child?.size ?? Size.zero;
    if (_old == newSize) return;
    _old = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(newSize));
  }
}
