import 'package:flutter/material.dart';
import 'custom_tab_bar.dart';

/// A wrapper widget that handles both the [CustomTabBar] and [TabBarView].
/// Pass a list of [tabs] (strings) and [pages] (widgets) to handle everything.
class CustomTabView extends StatefulWidget {
  final List<String> tabs;
  final List<Widget> pages;
  final List<Color>? tabColors;
  final EdgeInsetsGeometry? tabBarPadding;
  final int initialIndex;
  final ValueChanged<int>? onTabChanged;

  const CustomTabView({
    super.key,
    required this.tabs,
    required this.pages,
    this.tabColors,
    this.tabBarPadding,
    this.initialIndex = 0,
    this.onTabChanged,
  }) : assert(tabs.length == pages.length),
       assert(tabColors == null || tabColors.length == tabs.length);

  @override
  State<CustomTabView> createState() => _CustomTabViewState();
}

class _CustomTabViewState extends State<CustomTabView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final ValueNotifier<int> _selectedIndexNotifier;

  @override
  void initState() {
    super.initState();
    _selectedIndexNotifier = ValueNotifier<int>(widget.initialIndex);
    _tabController = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _selectedIndexNotifier.value = _tabController.index;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _selectedIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Re-using CustomTabBar
        CustomTabBar(
          controller: _tabController,
          tabs: widget.tabs,
          tabColors: widget.tabColors,
          padding: widget.tabBarPadding,
          onTap: (index) {
            widget.onTabChanged?.call(index);
          },
        ),
        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(), // Closing the swipe
            children: widget.pages,
          ),
        ),
      ],
    );
  }
}
