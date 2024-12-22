import 'package:robomate/helpers/app_common.dart';

class ControllerWidgets {
  static Widget buildAddNote({required Function()? onTap}) {
    return Center(
        child: GestureDetector(
      onTap: onTap,
      child: const Column(
        children: [
          Text(
            "X",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
          ),
          Text("Add\nNote",
              style: TextStyle(color: Colors.yellowAccent, fontSize: 10))
        ],
      ),
    ));
  }

  static Widget buildAddRevisionList({required Function()? onTap}) {
    return Center(
        child: GestureDetector(
      onTap: onTap,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "ż",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
          ),
          Text(
            "Add to \nRevision List",
            style: TextStyle(color: Colors.yellowAccent, fontSize: 10),
            textAlign: TextAlign.center,
          )
        ],
      ),
    ));
  }

  static Widget buildRemoveRevisionList(
      {required BuildContext context, required Function()? onTap}) {
    return Center(
        child: GestureDetector(
      onTap: onTap,
      child: const Column(
        children: [
          Text(
            "ƌ",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
          ),
          Text("Remove from\nRevision List",
              style: TextStyle(color: Colors.yellowAccent, fontSize: 10))
        ],
      ),
    ));
  }
}
