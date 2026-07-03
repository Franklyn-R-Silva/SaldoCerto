// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import 'spending_pie.dart';
import 'trend_bar_chart.dart';

/// A swipeable carousel of the dashboard charts: spending-by-category donut and
/// the 6-month income/expense trend, with page-dot indicators. Fixed height so
/// the pages line up; taller content scrolls within its page.
class ChartsCarousel extends StatefulWidget {
  const ChartsCarousel({super.key});

  @override
  State<ChartsCarousel> createState() => _ChartsCarouselState();
}

class _ChartsCarouselState extends State<ChartsCarousel> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = <Widget>[SpendingPie(), TrendBarChart()];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          height: 380,
          child: PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            children: [
              for (final page in _pages)
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: page,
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
                duration: const Duration(milliseconds: 250),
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
