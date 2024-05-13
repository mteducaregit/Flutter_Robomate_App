import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:robomate/utils/listener/test_display_click_listener.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/subject_details/test_list_bloc.dart';
import '../../helpers/app_common.dart';
import '../../models/product_model.dart';
import '../../models/test_model.dart';
import '../../routes/routes.dart';
import '../../utils/enums/sub_scription_type.dart';
import '../../utils/enums/switch_test.dart';
import '../../utils/session_manager.dart';
import '../widgets/test_item_container.dart';

class TestChapterListScreen extends BasePage {
  const TestChapterListScreen({super.key});

  @override
  State<TestChapterListScreen> createState() => _TestChapterListScreenState();
}

class _TestChapterListScreenState extends BaseState<TestChapterListScreen>
    with SingleTickerProviderStateMixin
    implements TestDisplayClickListener {
  late TestListBloc bloc;
  final List<Tab> _tabs = [];
  TabController? _tabController;
  List<bool>? _listModule = [];

  @override
  void initState() {
    super.initState();
    bloc = context.read<TestListBloc>();

    _listModule = bloc.state.testTabList;

    AppLogger.d(tag: "plus.test.tab", data: _listModule?.length);
    AppLogger.d(tag: "plus.test.tab.1", data: _listModule?[0]);
    AppLogger.d(tag: "plus.test.tab.2", data: _listModule?[1]);
    AppLogger.d(tag: "plus.test.tab.3", data: _listModule?[2]);

    if ((SessionManager.instance.selectedProduct.getSubscriptionType() ==
            SubScriptionType.PRIMIUM.getStringName) ||
        (SessionManager.instance.selectedProduct.getSubscriptionType() ==
            SubScriptionType.PRIMIUMPLUS.getStringName)) {
      AppLogger.d(tag: "plus.test.premium", data: _listModule?.length);

      if (_listModule?.elementAt(0) == true) {
        _tabs.add(Tab(
            child: Text("Module Test",
                style: const PoppinsTextStyle.medium().size14())));
      }
      if (_listModule?.elementAt(2) == true) {
        _tabs.add(Tab(
            child: Text("Chapter Test",
                style: const PoppinsTextStyle.medium().size14())));
      }
    } else {
      AppLogger.d(tag: "plus.test.not.premium", data: _listModule?.length);
      // 0 - module
      // 1 - lecture
      // 2 - chapter

      if (_listModule?.elementAt(0) == true) {
        _tabs.add(Tab(
            child: Text("Module Test",
                style: const PoppinsTextStyle.medium().size14())));
      }
      if (_listModule?.elementAt(1) == true) {
        _tabs.add(Tab(
            child: Text(
          "Lecture Test",
          style: const PoppinsTextStyle.medium().size14(),
        )));
      }
      if (_listModule?.elementAt(2) == true) {
        _tabs.add(Tab(
            child: Text("Chapter Test",
                style: const PoppinsTextStyle.medium().size14())));
      }
    }

    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(handleTabSelection);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TestListBloc, TestListState>(
        bloc: bloc,
        builder: (context, state) {
          if (_tabs.isEmpty) {
            return Scaffold(
              body: _noTestAvailable(),
              floatingActionButton: buildBuyNow(context),
            );
          } else {
            return Scaffold(
              appBar: buildAppBar(context),
              body: BlocBuilder<TestListBloc, TestListState>(
                  bloc: bloc,
                  builder: (context, state) {
                    return TabBarView(
                        controller: _tabController,
                        children: _tabs.map((tab) {
                          return ListView.builder(
                              itemCount: state.testList?.length,
                              itemBuilder: (context, index) {
                                return TestItemContainer(
                                  lectureTest: state.testList?.elementAt(index),
                                  listener: this,
                                );
                              });
                        }).toList());
                  }),
              floatingActionButton: buildBuyNow(context),
            );
          }
        });
  }

  Widget _noTestAvailable() {
    return Column(
      children: [
        AppBar(
          shadowColor: HexColor.fromHex(
              SessionManager.instance.selectedSubject?.subjectColor ?? ""),
          elevation: 0,
          backgroundColor: HexColor.fromHex(
              SessionManager.instance.selectedSubject?.subjectColor ?? ""),
          bottom: _tabBarView(),
          title: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                SessionManager.instance.selectedProduct.courseDisplayName ?? "",
                style:
                    const PoppinsTextStyle.medium(color: Colors.white).size16(),
              ),
              Text(
                SessionManager.instance.selectedSubject?.subjectDisplayName ??
                    "",
                style:
                    const PoppinsTextStyle.medium(color: Colors.white).size20(),
              ),
            ],
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () {},
                child: const Text("S",
                    style: TextStyle(
                        fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
              ),
            )
          ],
        ),
        SizedBox(
          width: double.maxFinite,
          height: double.maxFinite,
          child: Center(
            child: Text(
              "No Test Available",
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size16(),
            ),
          ),
        )
      ],
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      shadowColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      elevation: 0,
      flexibleSpace: Image.asset(
        "assets/images/subject_bg.png",
        fit: BoxFit.cover,
      ),
      backgroundColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      bottom: _tabBarView(),
      title: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            SessionManager.instance.selectedProduct.courseDisplayName ?? "",
            style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
          ),
          Text(
            SessionManager.instance.selectedSubject?.subjectDisplayName ?? "",
            style: const PoppinsTextStyle.medium(color: Colors.white).size20(),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {},
            child: const Text("S",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        )
      ],
    );
  }

  PreferredSizeWidget _tabBarView() {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white),
      labelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.yellowAccent),
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      isScrollable: true,
      indicatorColor: Colors.yellowAccent,
      tabs: _tabs,
      controller: _tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 5,
    );
  }

  Widget buildBuyNow(BuildContext context) {
    return Container(
        height: 60.0,
        width: 60.0,
        color: Colors.transparent,
        child: FloatingActionButton(
            onPressed: () => buyNowTapHandle(context),
            backgroundColor: redDarkColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            child: Text(
              "BuyNow",
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size14(),
            )));
  }

  buyNowTapHandle(BuildContext context) {
    if (pref.subscribeButtonText?.trim().equalsIgnoreCase("BUY") ?? true) {
      checkAndOpenStorePage(context, SessionManager.instance.selectedProduct);
    } else {
      renew(context, SessionManager.instance.selectedProduct);
    }
  }

  // FAB
  checkAndOpenStorePage(BuildContext context, ProductModel? selectedProduct) {
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrl.toString(),
          [token, selectedProduct?.courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, selectedProduct?.courseCode]);
    }
    AppLogger.log("checkAndOpenStorePage url  : $url");
  }

  renew(BuildContext context, ProductModel? selectedProduct) {
    final appConfig = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfig?.config?.storeUrlRenew?.isNotEmpty == true) {
      url = sprintf(appConfig!.config!.storeUrlRenew.toString(),
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    }
    goToStorePage(context, url);
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(BuildContext context, String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void handleTabSelection() {}


  // TEST ITEM CLICK
  @override
  void testClick(ProductContentDetailModel? model, bool isTest) async {
    AppLogger.log("onClick    testChapterListScreen");

    pref.testType = SwitchTest.NORMAL.getString;

    var userCode = SessionManager.instance.userModel.userCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;

    if (model?.isAssessment?.isNotEmpty ?? false) {
      if ((model!.isAssessment.toString().equalsIgnoreCase("1") ||
          model.isAssessment.toString().equalsIgnoreCase("True"))) {

        if (model.testCategoryName.toString().equalsIgnoreCase("Objective")) {

          if (isTest) {
            goToTestWelcomeScreen(model, isTest);
          }
          // todo : Test is always true for this screen
          else {
            TestModel? test = await bloc.getTestCodeWiseTestList(model, isTest);
            if (test != null) {
              gotToTestDisplayScreen(model, test, isTest);
            }
          }
        }
        // if not Objective

        else {
          // get isSubjectiveTestUploaded from DB
          bool isSubjectiveTestUploaded =
              await bloc.isSubjectiveTestUploaded(model.testCode) ?? false;

          if (isSubjectiveTestUploaded) {
            // todo : We don't need to check !isTest, this is for separate screen
            if (!isTest) {
              SubjectiveTestSummaryModel? summeryData =
                  await bloc.getSubjectiveAnswerSummeryVo(model.testCode);
              summeryData
                  ?.setProductContentName(model.productContentDisplayName);
              List<SubjectiveAnswerSheetModel>? subAnswer =
                  await bloc.getSubjectiveAnswersheetList(
                      model.testCode ?? '', model.contentTypeCode ?? '');

              bool isCorrectionDataAvailable = false;
              if (subAnswer != null) {
                for (var subjective in subAnswer) {
                  if (subjective.correctionDetails?.isNotEmpty ?? false) {
                    isCorrectionDataAvailable = true;
                    break;
                  }
                }
              }

              if (isCorrectionDataAvailable) {
                final connectivityResult =
                    await (Connectivity().checkConnectivity());
                if (connectivityResult != ConnectivityResult.none) {
                  bloc
                      .getCorrectedAnswerDetails(testSummary: summeryData)
                      .then((value) {
                    if (value == true) {
                      goToSubjectAnswerView(summeryData);
                    } else {
                      AppMessage.errorMessage(
                          "Paper correction data not available.");
                    }
                  });
                } else {
                  goToSubjectAnswerView(summeryData);
                }
              } else {
                bloc
                    .getCorrectedAnswerDetails(testSummary: summeryData)
                    .then((value) {
                  if (value == true) {
                    goToSubjectAnswerView(summeryData);
                  } else {
                    AppMessage.errorMessage(
                        "Paper correction data not available.");
                  }
                });
              }
            }
            // do this
            else {
              goToAnswerUploadScreen(model);
            }
          } else {
            goToAnswerUploadScreen(model);
          }
        }
      } else {
        // AV Lecture
        goToVideoScreen();
      }
    } else {}
  }

  goToTestWelcomeScreen(ProductContentDetailModel model, bool isTest) {
    Navigator.pushNamed(context, Routes.testWelcomeScreen, arguments: {
      "noOfQuestion": model.dimension2Value,
      "testCategory": model.testCategoryName,
      "chapterCode": model.chapterCode,
      "testDisplayName": model.productContentDisplayName,
      "contentTypeCode": model.contentTypeCode,
      "testCode": model.contentTypeCode,
      "productContentCode": model.productContentCode,
      "duration": int.parse(model.dimension3Value ?? "0"),
      "isTest": isTest,
      "testTypeCode": model.contentTypeCode,
      "solutionStatus": model.solutionStatus,
      "isquestionChanged": model.isQuestionUpdated
    });
  }

  gotToTestDisplayScreen(
      ProductContentDetailModel model, TestModel test, bool isTest) {
    AppLogger.log("gotToTestDisplayScreen");
  }

  goToSubjectAnswerView(SubjectiveTestSummaryModel? summeryData) {
    AppLogger.log("goToSubjectAnswerView");
  }

  goToAnswerUploadScreen(ProductContentDetailModel model) {
    AppLogger.log("goToAnswerUploadScreen");
  }

  goToVideoScreen() {
    AppLogger.log("goToVideoScreen");
  }
}
