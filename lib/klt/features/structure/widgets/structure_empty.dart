import 'package:robomate/helpers/app_common.dart';

class StructureEmptyScreen extends StatelessWidget {
  final bool isLocked;
  final String? title, description;

  const StructureEmptyScreen(
      {super.key, required this.isLocked, this.title, this.description});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.maxFinite,
      width: double.maxFinite,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isLocked)
            Text("l",
                style: TextStyle(
                    fontFamily: 'Robo',
                    fontSize: 25,
                    color: HexColor.fromHex("#91a0b5"))),
          Text(
            title ?? "No Module Selected",
            style: const PoppinsTextStyle.regular().size16().colorBlack(),
          ),
          Text(
            description ??
                "Please select a chapter/module to view the lecture.",
            style: const PoppinsTextStyle.light().size16().colorBlack(),
          ),
        ],
      ),
    );
  }
}
