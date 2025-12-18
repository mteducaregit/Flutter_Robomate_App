import 'dart:async';
import 'dart:math';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import '../../bloc/home_bloc.dart';
import 'package:mtcomman/models/live_stats_model.dart';

class LiveStatusScreen extends BasePage {
  const LiveStatusScreen({Key? key}) : super(key: key);

  @override
  State<LiveStatusScreen> createState() => _LiveStatusScreenState();
}

class _LiveStatusScreenState extends BaseState<LiveStatusScreen> {
  late Timer? liveStatsTimer;
  List<String> radar = [
    'assets/images/radors/radar_01.png',
    'assets/images/radors/radar_02.png',
    'assets/images/radors/radar_03.png',
    'assets/images/radors/radar_04.png',
    'assets/images/radors/radar_05.png',
    'assets/images/radors/radar_06.png',
    'assets/images/radors/radar_07.png',
    'assets/images/radors/radar_08.png',
    'assets/images/radors/radar_09.png',
    'assets/images/radors/radar_10.png',
    'assets/images/radors/radar_11.png',
    'assets/images/radors/radar_12.png',
    'assets/images/radors/radar_13.png',
    'assets/images/radors/radar_14.png',
  ];
  int radarCurrentIndex = 0;
  List<Widget> positionalLogos = [];
  bool isRadarCompleted = false;
  late HomeBloc _bloc;
  late double radius = 100;

  cancelTimer() {
    if (liveStatsTimer != null) {
      liveStatsTimer?.cancel();
      liveStatsTimer = null;
    }
  }

  radarImageChange() {
    if (radarCurrentIndex < radar.length - 1) {
      radarCurrentIndex = radarCurrentIndex + 1;
    } else {
      radarCurrentIndex = 0;
    }
  }

  @override
  void initState() {
    liveStatsTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      radarImageChange();
      setState(() {});
      if (isRadarCompleted) {
        cancelTimer();
      }
    });
    arrangeIconsInCircle();
    /*  Future.delayed(const Duration(milliseconds: 500), () {
      positionalLogos.add(const Positioned(
        top: 50,
        left: 50,
        child: Text(
          "Ů",
          style: TextStyle(fontFamily: 'Robo', fontSize: 40),
        ),
      ));
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      positionalLogos.add(const Positioned(
        top: 50,
        right: 20,
        child: Text(
          "j",
          style: TextStyle(fontFamily: 'Robo', fontSize: 40),
        ),
      ));
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      positionalLogos.add(Positioned(
        bottom: 20,
        right: context.mediaQuery.size.width / 3,
        child: const Text(
          "A",
          style: TextStyle(fontFamily: 'Robo', fontSize: 40),
        ),
      ));
    });*/
    Future.delayed(const Duration(seconds: 2), () async {
      await _bloc.getLiveStats().then((value) {
        isRadarCompleted = true;
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    cancelTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _bloc = context.read<HomeBloc>();
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: 0,
          child: Container(
            height: 70.h,
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(25)),
              image: DecorationImage(
                image: AssetImage("assets/images/live_status_bg.png"),
                fit: BoxFit.cover,
              ),
              color: Colors.transparent,
            ),
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  vSpace(20),
                  Text(
                    "Live Status",
                    style: const PoppinsTextStyle.bold(color: Colors.green)
                        .size20(),
                  ),
                  vSpace(2.h),
                  isRadarCompleted
                      ? liveStatsData()
                      : buildRadarWidget(positionalLogos)
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget liveStatsData() {
    final statDataList = _bloc.liveStatsData?.statData;
    if (statDataList == null || statDataList.isEmpty) {
      return Center(
        child: Text(
          "Error in Connection, Please try later.",
          style: const PoppinsTextStyle.light().size14(),
        ),
      );
    } else {
      return SizedBox(
        height: 55.h,
        width: 80.w,
        child: ListView.separated(
          itemCount: statDataList.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return FadeInUp(
                duration: Duration(milliseconds: 300 * (index + 1)),
                child: liveStatsDataItem(statDataList.elementAt(index), index));
          },
          separatorBuilder: (BuildContext context, int index) {
            return FadeInUp(
              duration: Duration(milliseconds: 300 * (index + 1)),
              child: const Divider(
                thickness: 1.5,
                color: Colors.black54,
              ),
            );
          },
        ),
      );
    }
  }

  Widget liveStatsDataItem(StatData? statData, int index) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (index == 0)
          const Expanded(
            flex: 1,
            child: Text(
              "Ů",
              style: TextStyle(
                fontFamily: 'Robo',
                fontSize: 30,
              ),
            ),
          )
        else if (index == 1)
          const Expanded(
            flex: 1,
            child: Text(
              "j",
              style: TextStyle(
                fontFamily: 'Robo',
                fontSize: 30,
              ),
            ),
          )
        else
          const Expanded(
            flex: 1,
            child: Text(
              "A",
              style: TextStyle(
                fontFamily: 'Robo',
                fontSize: 30,
              ),
            ),
          ),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              Text(
                statData?.header.toString() ?? "",
                maxLines: 3,
                style: const PoppinsTextStyle.regular().size16(),
              ),
              vSpace(2.h),
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildLast1HourValues(statData),
                    const VerticalDivider(
                      color: Colors.black54,
                      thickness: 1,
                    ),
                    buildLast24HourValues(statData)
                  ],
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Column buildLast1HourValues(StatData? statData) {
    return Column(
      children: [
        Text(
          statData!.items!.first.parameter.toString(),
          style: const PoppinsTextStyle.medium().size14(),
        ),
        vSpace(1.h),
        TweenAnimationBuilder(
          duration: const Duration(seconds: 4),
          tween: Tween(
              begin: statData.items!.firstOrNull!.count!.toDouble() > 20
                  ? statData.items!.firstOrNull!.count!.toDouble() - 20
                  : 0.0,
              end: statData.items!.firstOrNull?.count?.toDouble()),
          builder: (context, double value, child) {
            return Text(
              value.toInt().toString(),
              style: const PoppinsTextStyle.bold().size16(),
            );
          },
        ),
      ],
    );
  }

  Column buildLast24HourValues(StatData? statData) {
    return Column(
      children: [
        Text(
          statData!.items!.last.parameter.toString(),
          style: const PoppinsTextStyle.medium().size14(),
        ),
        vSpace(1.h),
        TweenAnimationBuilder(
          duration: const Duration(seconds: 4),
          tween: Tween(
              begin: statData.items!.lastOrNull!.count!.toDouble() > 400
                  ? statData.items!.lastOrNull!.count!.toDouble() - 400
                  : 0.0,
              end: statData.items!.lastOrNull?.count?.toDouble()),
          builder: (context, double value, child) {
            return Text(
              value.toInt().toString(),
              style: const PoppinsTextStyle.bold().size16(),
            );
          },
        ),
      ],
    );
  }

  Widget buildRadarWidget(List<Widget> positionalLogo) {
    return SizedBox(
      width: 80.w,
      child: Stack(
        children: [Image.asset(radar[radarCurrentIndex]), ...positionalLogo],
      ),
    );
  }

  void arrangeIconsInCircle() {
    List<String> icons = ["Ů", "j", "A"];
    double radius = 100;
    double centerX = 150;
    double centerY = 150;

    double topAngle = -pi / 2;
    double leftAngle = pi;
    double bottomRightAngle = pi / 4;

    List<double> angles = [topAngle, leftAngle, bottomRightAngle];

    for (int i = 0; i < icons.length; i++) {
      double angle = angles[i];
      double x = centerX + radius * cos(angle) - 20;
      double y = centerY + radius * sin(angle) - 20;

      Future.delayed(Duration(milliseconds: 500 * (i + 1)), () {
        setState(() {
          positionalLogos.add(Positioned(
            top: y,
            left: x,
            child: Text(
              icons[i],
              style: const TextStyle(fontFamily: 'Robo', fontSize: 40),
            ),
          ));
        });
      });
    }
  }
}
