import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:sprintf/sprintf.dart';

import '../bloc/home_bloc.dart';
import '../models/app_config_model.dart';
import '../routes/routes.dart';

class BottomContainer extends BasePage {
  const BottomContainer({super.key});

  @override
  State<BottomContainer> createState() => _BottomContainerState();
}

class _BottomContainerState extends BaseState<BottomContainer> {
  HomeBloc bloc = HomeBloc();
  @override
  void initState() {
    bloc = context.read<HomeBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: bloc,
        builder: (context, state) {
          return Container(
            height: 50.h,
            width: 100.w,
            child: GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 2,
                  childAspectRatio: MediaQuery.sizeOf(context).width /
                      (MediaQuery.sizeOf(context).height / 2.2)),
              scrollDirection: Axis.vertical,
              children: [
                Container(
                  margin: EdgeInsets.all(5),
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                      border:
                          Border.all(color: Colors.grey.shade300, width: 2)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "A",
                        style: TextStyle(
                            fontFamily: "Robo",
                            fontSize: 30,
                            color: Colors.red.shade700),
                      ),
                      Text(
                        " TEST ",
                        style: PoppinsTextStyle.bold(color: Colors.red.shade700)
                            .size16(),
                      ),
                      Text(
                        "Check your knowledge competency with our Test Module",
                        style: const PoppinsTextStyle.medium().size12(),
                      )
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.all(5),
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                      border:
                          Border.all(color: Colors.grey.shade300, width: 2)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ŕ",
                        style: TextStyle(
                            fontFamily: "Robo",
                            fontSize: 30,
                            color: Colors.red.shade700),
                      ),
                      Text(
                        "COURSE PROGRESS",
                        style: PoppinsTextStyle.bold(color: Colors.red.shade700)
                            .size16(),
                      ),
                      Text(
                        "Learn better & monitor your Course progress to ache your milestone.",
                        style: const PoppinsTextStyle.medium().size12(),
                      )
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.all(5),
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                      border:
                          Border.all(color: Colors.grey.shade300, width: 2)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "b",
                        style: TextStyle(
                            fontFamily: "Robo",
                            fontSize: 30,
                            color: Colors.red.shade700),
                      ),
                      Text(
                        "Books",
                        style: PoppinsTextStyle.bold(color: Colors.red.shade700)
                            .size16(),
                      ),
                      Text(
                        "Learn from large variety of Books.",
                        style: const PoppinsTextStyle.medium().size12(),
                      )
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    //  checkAndOpenStorePage(state.courseCode);
                    renew(state.courseCode, state.productCode);
                  },
                  child: Container(
                    margin: EdgeInsets.all(5),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        border:
                            Border.all(color: Colors.grey.shade300, width: 2)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "g",
                          style: TextStyle(
                              fontFamily: "Robo",
                              fontSize: 30,
                              color: Colors.red.shade700),
                        ),
                        Text(
                          "BUY NOW",
                          style:
                              PoppinsTextStyle.bold(color: Colors.red.shade700)
                                  .size16(),
                        ),
                        Text(
                          "Buy/Subscribe/Renew your courses, Test Series, eBooks, etc. online.",
                          style: const PoppinsTextStyle.medium().size12(),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        });
  }

  checkAndOpenStorePage(String? courseCode) {
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrl.toString(), [token, courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, courseCode]);
    }
    AppLogger.log("checkAndOpenStorePage url  : ${url}");
  }

  renew(String? courseCode, String? productCode) {
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrlRenew?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrlRenew.toString(),
          [token, courseCode, productCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
          [token, courseCode, productCode]);
    }
    goToStorePage(url);
    AppLogger.log("renew url  : ${url}");
  }

  void goToStorePage(String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }
}
