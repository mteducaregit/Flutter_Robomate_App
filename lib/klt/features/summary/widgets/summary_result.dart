import 'package:robomate/helpers/app_common.dart';

class SummaryResultSection extends StatelessWidget {
  const SummaryResultSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 8, right: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _item(
                      icon: "Ƃ",
                      name: 'Questions',
                      value: '1',
                      iconColor: HexColor.fromHex("#a9c7d8"))),
              Expanded(
                  child: _item(
                      icon: "Ɔ",
                      name: 'Attempts',
                      value: '1',
                      iconColor: HexColor.fromHex("#aad297"))),
            ],
          ),
          Row(
            children: [
              Expanded(
                  child: _item(
                      icon: "ķ",
                      name: 'Right Answer',
                      value: '1',
                      iconColor: HexColor.fromHex("#23c872"))),
              Expanded(
                  child: _item(
                      icon: "ĸ",
                      name: 'Wrong Answer',
                      value: '1',
                      iconColor: HexColor.fromHex("#ed4a4a"))),
            ],
          ),
          Row(
            children: [
              Expanded(
                  child: _item(
                      icon: "ƅ",
                      name: 'Skipped',
                      value: '1',
                      iconColor: HexColor.fromHex("#afb0b0"))),
              Expanded(
                  child: _item(
                      icon: "Ɖ",
                      name: 'Time Spent',
                      value: '1',
                      iconColor: HexColor.fromHex("#f5cc6e"))),
            ],
          )
        ],
      ),
    );
  }

  Widget _item(
      {required String icon,
      required Color iconColor,
      required String name,
      required String value}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(icon,
              style: TextStyle(
                  fontFamily: 'Robo', fontSize: 28, color: iconColor)),
          const SizedBox(width: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const PoppinsTextStyle.medium().size18().colorBlack()),
              Text(name,
                  style: const PoppinsTextStyle.light().size14().colorBlack()),
            ],
          )
        ],
      ),
    );
  }
}
