import '../../../../helpers/app_common.dart';

class DynamicMarksContainer extends StatelessWidget {
   DynamicMarksContainer({


     super.key});

  @override
  Widget build(BuildContext context) {
    return  Container(
      width: 30,
      padding: const EdgeInsets.only(bottom: 10),
      margin: const EdgeInsets.only(right: 10,top: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Top Row with tv_notvisit and tv_ans
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "ö", // tv_notvisit
                style: TextStyle(
                  color:HexColor.fromHex("#63B246"),
                  fontFamily: "Robo",
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(width: 1),
              Text(
                "Ā", // tv_ans
                style: TextStyle(
                  color:HexColor.fromHex("#C42B27"),
                  fontFamily: "Robo",

                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          SizedBox(width: 1),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Ď", // tv_unans
                style: TextStyle(
                  color:HexColor.fromHex("#C1C1C1"),
                  fontFamily: "Robo",

                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(width: 1),
              Text(
                "Ã", // tv_review
                style: TextStyle(
                  color:HexColor.fromHex("#FF8F00"),
                  fontFamily: "Robo",

                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
