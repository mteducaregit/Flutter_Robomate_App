import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/util/rate_dialog.dart';

class StructureTitleSection extends StatelessWidget {
  final String chapterName;
  final String size;
  final String duration;
  final String view;
  final VoidCallback onSave, onRate;
  final RateIconSelection rate;

  const StructureTitleSection({
    super.key,
    required this.chapterName,
    required this.size,
    required this.duration,
    required this.view,
    required this.onSave,
    required this.onRate,
    required this.rate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _info(),
        const Divider(
          thickness: 1,
          color: Colors.grey,
        )
      ],
    );
  }

  Widget _info() {
    final Color offlineColor = HexColor.fromHex("#788f9b");

    final selectedRate = switch (rate) {
      RateIconSelection.notSelected => 0.0,
      RateIconSelection.didNotHelpMe => 1.0,
      RateIconSelection.canBeBetter => 2.0,
      RateIconSelection.good => 3.0,
      RateIconSelection.veryGood => 4.0,
      RateIconSelection.lovingIt => 5.0
    };

    bool shouldShowRating = rate != RateIconSelection.notSelected;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapterName,
            style: const PoppinsTextStyle.medium().size16(),
          ),
          Row(
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Size:$size",
                    style: const PoppinsTextStyle.regular()
                        .size16()
                        .copyWith(color: offlineColor),
                  ),
                  Text(
                    "Duration:$duration",
                    style: const PoppinsTextStyle.regular()
                        .size16()
                        .copyWith(color: offlineColor),
                  ),
                  Text(
                    "View:$view",
                    style: const PoppinsTextStyle.regular()
                        .size16()
                        .copyWith(color: offlineColor),
                  ),
                ],
              )),
              _button(
                  icon: "Ơ",
                  text: "Save\nOffline",
                  onClick: onSave,
                  iconColor: offlineColor),
              shouldShowRating
                  ? _selectedRatingButton(
                      text: "Rate\nVideo",
                      onClick: onRate,
                      rateValue: '$selectedRate',
                    )
                  : _button(
                      icon: "ĩ",
                      text: "Rate\nVideo",
                      onClick: onRate,
                      iconColor: offlineColor)
            ],
          ),
        ],
      ),
    );
  }

  Widget _button(
      {required String icon,
      required String text,
      required VoidCallback onClick,
      required Color iconColor}) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        // crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onClick,
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: iconColor, // Change border color
                      width: 1.0, // Adjust border width
                    ),
                  ),
                  padding: const EdgeInsets.all(8.0),
                  // Adjust padding
                  child: Text(icon,
                      style: TextStyle(
                          fontFamily: 'Robo', fontSize: 25, color: iconColor)),
                )),
          ),
          Text(
            text,
            style: const PoppinsTextStyle.regular().size14(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _selectedRatingButton({
    required String text,
    required String rateValue,
    required VoidCallback onClick,
  }) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        // crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onClick,
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.green, // Change border color
                      width: 1.0, // Adjust border width
                    ),
                  ),
                  padding: const EdgeInsets.all(8.0),
                  // Adjust padding
                  child: Text(
                    rateValue,
                    style: const PoppinsTextStyle.regular().size18(),
                    textAlign: TextAlign.center,
                  ),
                )),
          ),
          Text(
            text,
            style: const PoppinsTextStyle.regular().size14(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
