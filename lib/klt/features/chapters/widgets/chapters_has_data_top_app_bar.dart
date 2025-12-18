import 'package:mtcomman/helpers/app_common.dart';

import 'package:mtcomman/klt/types/test_type.dart';

class KChaptersHasDataTopAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String subTitle;
  final String color;
  final bool forMobile;
  final List<TestType> tabs;
  final VoidCallback onBackClick;
  final VoidCallback onSyncClick;

  const KChaptersHasDataTopAppBar(
      {super.key,
      required this.title,
      required this.subTitle,
      required this.color,
      required this.tabs,
      required this.forMobile,
      required this.onBackClick,
      required this.onSyncClick});

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex(color);

    return forMobile ?

      AppBar(
      shadowColor: background,
      elevation: 0,
      flexibleSpace: tabs.isNotEmpty
          ? Image.asset(
              "assets/images/subject_bg.png",
              fit: BoxFit.cover,
            )
          : null,
      backgroundColor: background,
      bottom: tabs.isNotEmpty ? _tabBar(tabs: tabs) : null,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
          ),
          Text(
            subTitle,
            style: const PoppinsTextStyle.medium(color: Colors.white).size20(),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: onBackClick,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onSyncClick,
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("S",
                  style: TextStyle(
                      fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
            ),
          ),
        )
      ],
    ) :_tabBar(tabs: tabs);

  }

  List<Tab> _getTabsText({required List<TestType> tabs}) {
    return tabs
        .map((e) => Tab(
              text: e.name,
            ))
        .toList();
  }

  PreferredSizeWidget _tabBar({required List<TestType> tabs}) {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size14()
          .copyWith(color: Colors.white),
      labelStyle: const PoppinsTextStyle.regular()
          .size14()
          .copyWith(color: Colors.yellowAccent),
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      isScrollable: true,
      indicatorColor: Colors.yellowAccent,
      tabs: _getTabsText(tabs: tabs),
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 5,
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + kTextTabBarHeight);
}
