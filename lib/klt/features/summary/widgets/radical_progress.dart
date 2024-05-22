import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../../../../helpers/app_common.dart';

class RadicalProgress extends StatelessWidget {
  final int answers, questions;
  final Color color;

  const RadicalProgress(
      {super.key,
        required this.answers,
        required this.questions,
        required this.color,

      });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 180,
        height: 180,
      /*  child: SfRadialGauge(
          enableLoadingAnimation: true,
          animationDuration: 1000,
          axes: <RadialAxis>[
            RadialAxis(
                minimum: 0,
                maximum: questions.toDouble(),
                startAngle: 180,
                endAngle: 0,
                showLabels: false,
                showTicks: false,
                axisLineStyle: const AxisLineStyle(
                  thickness: 0.2,
                  cornerStyle: CornerStyle.bothFlat,
                  color: Colors.grey,
                  thicknessUnit: GaugeSizeUnit.factor,
                ),
                pointers: <GaugePointer>[
                  RangePointer(
                    value: answers.toDouble(),
                    cornerStyle: CornerStyle.bothFlat,
                    width: 0.2,
                    sizeUnit: GaugeSizeUnit.factor,
                    color: color,
                  )
                ],
                annotations: <GaugeAnnotation>[
                  GaugeAnnotation(
                      positionFactor: 0.3,
                      angle: -90,
                      widget: _centerInfo(answer: answers, question: questions))
                ])
          ],
        ),*/
      ),
    );
  }

  Widget _centerInfo({required int answer, required int question}) {
    return RichText(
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
    );
  }
}
