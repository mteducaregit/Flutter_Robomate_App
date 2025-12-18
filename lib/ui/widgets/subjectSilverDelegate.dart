import 'package:mtcomman/models/subject_list_model.dart';

import 'package:mtcomman/helpers/app_common.dart';

class SubjectSliverDelegate extends SliverPersistentHeaderDelegate {
  List<SubjectListModel> listSubject;
  TabController? tabController;
  List<Tab> tabs = [];

  SubjectSliverDelegate(
      {required this.listSubject,
      required this.tabController,
      required this.tabs});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
        height: 50.0,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration:
            BoxDecoration(color: Colors.green.shade800, boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 2.0,
          ),
        ]),
        child: _tabBarView());

    /*     Container(
        height: 50.0,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration:
            BoxDecoration(color: Colors.green.shade800, boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 2.0,
          ),
        ]),
        child:
        ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: listSubject.length,
            itemBuilder: (context, index) {
              return Center(
                child: Text(
                    listSubject.elementAt(index).subjectDisplayName.toString()),
              );
            }));*/
  }

  @override
  double get maxExtent => 50.0;

  @override
  double get minExtent => 50.0;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }

  PreferredSizeWidget _tabBarView() {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white),
      labelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.yellowAccent),
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      isScrollable: true,
      indicatorColor: Colors.yellowAccent,
      tabs: tabs,
      controller: tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 5,
    );
  }
}
