import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class MonthSelector extends StatefulWidget {
  const MonthSelector({
    super.key,
    required this.months,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<DateTime> months;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<MonthSelector> {
  static const double _chipWidth = 110;
  static const double _pitch = 119;

  late final PageController _controller = PageController(
    viewportFraction: _pitch / DesignScale.designWidth,
    initialPage: widget.selectedIndex,
  );

  @override
  void didUpdateWidget(covariant MonthSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.hasClients &&
        (_controller.page ?? 0).round() != widget.selectedIndex) {
      _controller.animateToPage(
        widget.selectedIndex,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.r,
      child: PageView.builder(
        controller: _controller,
        itemCount: widget.months.length,
        onPageChanged: widget.onSelected,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final selected = index == widget.selectedIndex;
          final month = widget.months[index];
          return Center(
            child: Semantics(
              button: true,
              selected: selected,
              label: DateFormat('MMMM yyyy').format(month),
              child: GestureDetector(
                onTap: () => _controller.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOut,
                  width: _chipWidth.r,
                  height: 38.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.yellow11,
                    borderRadius: BorderRadius.circular(19.r),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : AppColors.chipBorder,
                      width: 1.r,
                    ),
                  ),
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 260),
                    style: AppText.monthChip(selected: selected),
                    child: Text(DateFormat('MMM').format(month)),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
