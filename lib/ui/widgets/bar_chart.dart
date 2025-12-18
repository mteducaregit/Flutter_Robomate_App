import 'dart:math';

import 'package:mtcomman/models/subject_list_model.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:fl_chart/fl_chart.dart';

class CustomBarChart extends BasePage {
  List<SubjectListModel> listSubject;
  double maxChartY;
  ValueChanged<SubjectListModel>? chartPress;

  CustomBarChart(
      {super.key,
      required this.listSubject,
      required this.maxChartY,
      required this.chartPress});

  @override
  State<CustomBarChart> createState() => _CustomBarChartState();
}

class _CustomBarChartState extends BaseState<CustomBarChart> {
  @override
  Widget build(BuildContext context) {
    return BarChart(BarChartData(
      barTouchData: barTouchData,
      titlesData: titlesData,
      borderData: borderData,
      barGroups: barGroups,
      gridData: const FlGridData(
        show: true,
        drawVerticalLine: false,
      ),
      alignment: BarChartAlignment.spaceAround,
      maxY: widget.maxChartY,
    ));
  }

  BarTouchData get barTouchData => BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => Colors.transparent,
          tooltipPadding: EdgeInsets.zero,
          tooltipMargin: 8,
          getTooltipItem: (
            BarChartGroupData group,
            int groupIndex,
            BarChartRodData rod,
            int rodIndex,
          ) {
            return BarTooltipItem(rod.toY.round().toString(),
                PoppinsTextStyle.bold(color: Colors.orange).size12());
          },
        ),
        touchCallback: (FlTouchEvent event, barTouchResponse) {
          if (event.isInterestedForInteractions &&
              barTouchResponse != null &&
              barTouchResponse.spot != null) {
            final spot = barTouchResponse.spot!;
            if (widget.chartPress != null) {
              int index = spot.touchedBarGroupIndex;
              widget.chartPress!(widget.listSubject.elementAt(index));
            }
          }
        },
      );

  Widget getTitles(double value, TitleMeta meta) {
    String text =
        widget.listSubject.elementAtOrNull(value.toInt())?.subjectDisplayName ??
            "";
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 4,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Transform.rotate(
            angle: -25 * pi / 180,
            child: Text(text,
                style:
                    PoppinsTextStyle.medium(color: Colors.black54).size12())),
      ),
    );
    /* return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 4,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Transform.rotate(
            angle: 25 * pi / 180,
            child: Text(text,
                style:
                    PoppinsTextStyle.medium(color: Colors.black54).size12())),
      ),
    );*/
  }

  FlTitlesData get titlesData => FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: getTitles,
          ),
        ),
        leftTitles: const AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
          ),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      );

  FlBorderData get borderData => FlBorderData(
        show: true,
      );

  List<BarChartGroupData> get barGroups => List.generate(
        widget.listSubject.length,
        (index) => BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              borderRadius: BorderRadius.circular(0.0),
              width: 50,
              // toY: 10,
              toY: widget.listSubject.elementAt(index).percentage ?? 0,
              gradient: LinearGradient(
                colors: [
                  HexColor.fromHex(
                      "${widget.listSubject.elementAt(index).subjectColor}"),
                  HexColor.fromHex(
                      "${widget.listSubject.elementAt(index).subjectColor}"),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            )
          ],
          showingTooltipIndicators: [index],
        ),
      );
}
