import '../../helpers/app_common.dart';

class CustomSliverDelegate extends SliverPersistentHeaderDelegate {
  CustomSliverDelegate();

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 50.0,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.grey[50], boxShadow: const [
        BoxShadow(
          color: Colors.black54,
          blurRadius: 2.0,
        ),
      ]),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Text(
              "Table of Content",
              style:
                  const PoppinsTextStyle.bold(color: Colors.black54).size16(),
            ),
          ),
          const Expanded(
            flex: 1,
            child: Text(
              "Ů",
              style: TextStyle(
                  fontFamily: 'Robo', fontSize: 20, color: Colors.black54),
            ),
          ),
          const Expanded(
            flex: 1,
            child: Text(
              "Æ",
              style: TextStyle(
                  fontFamily: 'Robo', fontSize: 20, color: Colors.black54),
            ),
          )
        ],
      ),
    );
  }

  @override
  double get maxExtent => 50.0;

  @override
  double get minExtent => 50.0;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
