import 'package:gauge_chart/gauge_chart.dart';

import '../../../../helpers/app_common.dart';

class PieChartSection extends StatelessWidget {
  final int answers, questions;

  const PieChartSection(
      {super.key, required this.answers, required this.questions});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 150,
        height: 150,
        child: GaugeChart(
          children: [
            PieData(
              value: answers.toDouble(),
              color: Colors.green,
              description: "$answers",
            ),
            PieData(
              value: questions.toDouble(),
              color: Colors.grey,
              description: "$questions",
            ),
          ],
          showValue: false,
          start: 180,
          // gap: 1,
          // borderWidth: 25,
          // borderEdge: StrokeCap.butt,
          // shouldAnimate: true,
          // animateDuration: const Duration(seconds: 1),
          // displayIndex: 1,
          // animateFromEnd: false,
          isHalfChart: true,
          // size: 50,
          // centerTopStyle: const PoppinsTextStyle.bold().size20().copyWith(color: Colors.black),
          child: Center(
              child: Padding(
            padding: const EdgeInsets.only(bottom: 35.0),
            child: _centerInfo(answer: answers, question: questions),
          )),
        ),
      ),
    );
  }

  Widget _centerInfo({required int answer, required int question}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
                text: "Marks\n",
                style: const PoppinsTextStyle.medium().size16().colorBlack()),
            TextSpan(
                text: "$answer/$question",
                style: const PoppinsTextStyle.medium().size16().colorBlack()),
          ],
        ),
      ),
    );
  }
}

/// * `children`: A list of [PieData] objects representing the slices of the chart.
/// * `showValue`: Whether to display the value of each slice on the chart.
/// * `start`: The starting angle for the first pie slice.
/// * `gap`: The gap between pie slices.
/// * `borderWidth`: The width of the border for each pie slice.
/// * `borderEdge`: The style of the border edge for each pie slice.
/// * `shouldAnimate`: Whether to animate the chart drawing.
/// * `animateDuration`: The duration of the animation, if enabled.
/// * `displayIndex`: The index of the pie slice to highlight, if any.
/// * `child`: An optional child widget to place at the center of the chart.
/// * `style`: The text style to use for displaying pie values.
/// * `centerTopStyle`: The text style to use for the top text at the center of the chart.
/// * `centerBottomStyle`: The text style to use for the bottom text at the center of the chart.
/// * `animateFromEnd`: Whether to animate the chart from the end to the beginning.
/// * `onTap`: A callback function triggered when a pie slice is tapped.
/// * `size`: The size of the chart.
/// * `isHalfChart`: Whether to display a half chart instead of a full circle.
