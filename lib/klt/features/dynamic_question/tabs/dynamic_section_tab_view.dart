import 'package:flutter/cupertino.dart';
import 'package:robomate/klt/core/types/question_tab_type.dart';
import 'package:robomate/klt/features/dynamic_question/tabs/dynamic_questions_tab.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab.dart';

import '../../../../helpers/app_common.dart';
import 'package:mtcomman/models/question_model.dart';

class DynamicSectionTabView extends StatefulWidget {
  final List<QuestionModel> sections;
  final int sectionCurrentIndex;
  final Color color;
  final Function(int) onTabItem;

   DynamicSectionTabView(
      {super.key,
        required this.sections,
        required this.sectionCurrentIndex,
        required this.color,
        required this.onTabItem});

  @override
  State<DynamicSectionTabView> createState() => _DynamicSectionTabViewState();
}

class _DynamicSectionTabViewState extends State<DynamicSectionTabView> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  List<Tab> _tabs = [];
  @override
  void initState() {
    super.initState();

    _tabs = List.generate(widget.sections.length, (index) {
      final subject = widget.sections[index];
      bool isSelected = widget.sectionCurrentIndex == index;
      bool isAnswered = subject.userSelectedOption?.isNotEmpty ?? false;
      bool isSkipped = subject.isSkip ?? false;

      return Tab(
        child:Text(
          subject.sectionName ?? "",
          style: PoppinsTextStyle.semiBold().size14(),
        )

      );
    });

    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(_handleTabSelection);
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController != null) {
      try {
        _tabController?.animateTo(widget.sectionCurrentIndex);
      } catch (e) {
        AppLogger.log(e.toString());
      }
    }
    return Container(
      height: 60,
      color: widget.color,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child:   _tabBarView(),
    );
  }
  void _handleTabSelection() {
    widget.onTabItem(_tabController?.index??0);
    setState(() {});
  }
  PreferredSizeWidget _tabBarView() {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white60 ),
      labelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white),
      isScrollable: true,
      tabs: _tabs,
      indicatorColor: Colors.yellowAccent,
      controller: _tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 4,
    );
  }
}
