import 'package:flutter/material.dart';

class CustomViewPager extends StatefulWidget {
  final List<Widget> tabs;
  final List<Widget> pages;

  const CustomViewPager({Key? key, required this.tabs, required this.pages}) : super(key: key);

  @override
  State<CustomViewPager> createState() => _CustomViewPagerState();
}

class _CustomViewPagerState extends State<CustomViewPager> {
  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: widget.tabs.map((tab) => _buildTab(tab)).toList(),
        ),
        Expanded(
          child: ListView(
            physics: const NeverScrollableScrollPhysics(), // Disable scrolling
            children: [widget.pages[selectedTabIndex]],
          ),
        ),
      ],
    );
  }

  Widget _buildTab(Widget tab) {
    return Expanded(
      child: tab,
    );
  }
}