import 'package:flutter/cupertino.dart';
import 'package:robomate/models/subject_list_model.dart';

import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../helpers/app_common.dart';
import '../../utils/session_manager.dart';

class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];
  @override
  void initState() {
    _listSubject = SessionManager.instance.listSubject;
    _tabs = _listSubject.map((subject) {
      return Tab(
        child: Text(
          subject.subjectName?.trim() ?? "",
        ),

        // You can customize other properties of the Tab widget here
      );
    }).toList();
    _tabController = TabController(
        length: _tabs.length,
        vsync: this,
        initialIndex:
            _listSubject.indexOf(SessionManager.instance.selectedSubject!));
    _tabController?.addListener(_handleTabSelection);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        if (_tabController != null) _tabBarView(),
        Spacer(),
        Center(
            child: Text(
          "Course Developing.....!",
          style: PoppinsTextStyle.bold().size22(),
        )),
        Spacer(),
      ],
    );
  }

  Widget _tabBarView() {
    return SizedBox(
      height: 9.h,
      child: TabBar(
        unselectedLabelStyle: const PoppinsTextStyle.regular()
            .size17()
            .copyWith(color: Colors.grey),
        labelStyle: const PoppinsTextStyle.regular()
            .size17()
            .copyWith(color: Colors.redAccent),
        padding: const EdgeInsets.all(0),
        labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
        isScrollable: true,
        indicatorColor: Colors.redAccent,
        tabs: _tabs,
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorWeight: 5,
      ),
    );
  }

  void _handleTabSelection() {
    AppLogger.log("Selected Tab Index: ${_tabController?.index}");
    setState(() {});
  }
}
