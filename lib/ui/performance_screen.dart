import 'package:cached_network_image/cached_network_image.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/ui/widgets/bar_chart.dart';
import 'package:robomate/ui/widgets/custome_silver_delegate.dart';
import 'package:robomate/ui/widgets/performance_active_container.dart';
import 'package:robomate/ui/widgets/performance_attadence_container.dart';
import 'package:robomate/ui/widgets/subjectSilverDelegate.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:sprintf/sprintf.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../bloc/youtube_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/bloc/filter_bloc.dart';
import '../bloc/performance_bloc.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import '../routes/routes.dart';
import 'package:mtcomman/utils/session_manager.dart';

class PerformanceScreen extends BasePage {
  const PerformanceScreen({Key? key}) : super(key: key);

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends BaseState<PerformanceScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  late PerformanceBloc bloc;
  late FilterBloc filterBloc;

  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];
  late ScrollController scrollController;
  double maxChartY = 10.0;
  final List<DateTime?> _rangeDatePickerWithActionButtonsWithValue = [];
  Color appBarColor = Colors.white;

  Color progressTextColor = Colors.yellowAccent;
  Color attendanceTextColor = Colors.black87;

  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
    scrollController = ScrollController();
    bloc = context.read<PerformanceBloc>();
    bloc.initData();
    filterBloc = context.read<FilterBloc>();
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      setupData();
    });
    bloc.loadData();
    _listSubject = SessionManager.instance.listSubject;
    _tabs = _listSubject.map((subject) {
      return Tab(
        child: Text(
          subject.subjectName?.trim() ?? "",
        ),
      );
    }).toList();
    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(_handleTabSelection);
    scrollController.addListener(_scrollListener);

    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    _tabController?.dispose();
    // filterBloc.clearDateControllers();
    super.dispose();
  }

  setupData() {
    final arg = context.arguments as Map?;
    maxChartY = arg?["maxChartY"];
  }

  @override
  Widget build(BuildContext context) {
    bloc.initData();
    return BlocBuilder<PerformanceBloc, PerformanceState>(
        bloc: bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(state),
            body: NestedScrollView(
              controller: scrollController,
              headerSliverBuilder: (BuildContext context, bool boxIsScrolled) {
                return <Widget>[
                  SliverToBoxAdapter(
                    child: Container(
                      height: 56.h,
                      child: Row(
                        children: [
                          const RotatedBox(
                            quarterTurns: -1,
                            child: Text("← Completed (%) →"),
                          ),
                          Expanded(
                            // Use Expanded to fill available space
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Container(
                                  margin: const EdgeInsets.only(
                                      bottom: 10, top: 15),
                                  width: _listSubject.length * 100,
                                  child: CustomBarChart(
                                      listSubject: _listSubject,
                                      maxChartY: maxChartY,
                                      chartPress: (value) {
                                        bloc
                                            .handleChartPointer(value)
                                            .then((boolean) {
                                          if (boolean) {
                                            _tabController?.animateTo(
                                                _listSubject.indexOf(value),
                                                duration: const Duration(
                                                    milliseconds: 100),
                                                curve: Curves.easeIn);
                                            scrollToMaxExtent();
                                          }
                                        });
                                      })),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    delegate: SubjectSliverDelegate(
                        tabController: _tabController,
                        tabs: _tabs,
                        listSubject: _listSubject),
                    pinned: true,
                    floating: true,
                  ),
                ];
              },
              body: TabBarView(
                controller: _tabController,
                children: _tabs.map((tab) {
                  AppLogger.log(
                      "isPerformanceActive : ${state.isPerformanceActive}");
                  return state.isPerformanceActive == true
                      ? PerformanceActiveContainer(
                          chapterList: state.chapterList ?? [],
                          subject: _listSubject
                              .elementAt(_tabController?.index ?? 0))
                      : PerformanceAttendanceContainer(
                          attendanceList: state.attendanceList ?? []);
                }).toList(),
              ),
            ),

            persistentFooterButtons: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(filterBloc.state.filterType ?? "Till Date"),
                  InkWell(
                    onTap: () {
                      handlePerformanceFilter(state);
                    },
                    child: Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: HexColor.fromHex("#81BF7C"),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: Text(
                          'ñ',
                          style: TextStyle(
                              fontSize: 30,
                              fontFamily: "Robo",
                              color: Colors.white70),
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
            // floatingActionButton: buildBuyNow(context)
          );
        });
  }

  AppBar appBar(PerformanceState state) {
    return AppBar(
      shadowColor: appBarColor,
      elevation: 0,
      backgroundColor: appBarColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          InkWell(
            onTap: () {
              if (state.isPerformanceActive != true)
                bloc.onChangeProgress(true);
            },
            child: Text(
              "Progress",
              style: PoppinsTextStyle.medium(
                      color: state.isPerformanceActive == null
                          ? Colors.yellowAccent
                          : state.isPerformanceActive == true
                              ? Colors.black
                              : Colors.black54)
                  .size16(),
            ),
          ),
          SizedBox(
            width: 10,
          ),
          if (SessionManager.instance.selectedProduct.subscriptionType
              .toString()
              .equalsIgnoreCase(
                  SubScriptionType.MTCLASSROOM.getValue.toString()))
            InkWell(
                onTap: () {
                  if (state.isPerformanceActive == true)
                    bloc.onChangeProgress(false);
                },
                child: Text("Attendance",
                    style: PoppinsTextStyle.medium(
                            color: state.isPerformanceActive == false
                                ? Colors.black
                                : Colors.black54)
                        .size16()))
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(7.0),
          child: InkWell(
            onTap: () {
              scrollToMaxExtent();
            },
            borderRadius: BorderRadius.circular(25),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.shade800,
              ),
              child: const Center(
                child: Text(
                  "p",
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Robo',
                    fontSize: 25,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      centerTitle: true,
    );
  }

  void _handleTabSelection() {
    bloc.handleChartPointer(_listSubject.elementAt(_tabController?.index ?? 0));
    setState(() {});
  }

  double getMaxChartYValue(List<SubjectListModel> subjectList) {
    double maxY = 0.0;

    for (var element in subjectList) {
      maxY = (element.percentage ?? 0.0) > maxY
          ? (element.percentage ?? 0.0)
          : maxY;
    }

    return maxY;
  }

  scrollToMaxExtent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeIn,
        );
      } else {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeIn,
        );
      }
    });
  }
  /* WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeIn,
      );
    });*/

  Widget buildBuyNow(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    double buttonSize = screenWidth > 600 ? 90.0 : 80.0;
    return Container(
        height: buttonSize,
        width: buttonSize,
        color: Colors.transparent,
        child: FloatingActionButton(
            onPressed: () => buyNowTapHandle(context),
            backgroundColor: redDarkColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            child: Text(
              "Buy Now",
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

  _scrollListener() {
    if (scrollController.offset >= scrollController.position.maxScrollExtent &&
        !scrollController.position.outOfRange) {
      setState(() {
        appBarColor = Colors.green.shade800;
      });
    }
    if (scrollController.offset <= scrollController.position.minScrollExtent &&
        !scrollController.position.outOfRange) {
      setState(() {
        appBarColor = Colors.white;
      });
    }
  }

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

  void handlePerformanceFilter(PerformanceState state) {
    AppMessage.showPerformanceFilterAlertDialog(context,
        positiveButtonText: "Show",
        negativeButtonText: "Cancel", onPositivePressed: () {
      _handleShowFilter(state);
    }, onTimePickerPressed: (bloc) {
      handleFromDateSelection();
      return;
    }, onTimePickerPressedTo: (bloc) {
      handleToDateSelection();
      return;
    });
  }

  void handleFromDateSelection() {
    showDatePickerForSingleSelection((selectedDate) {
      if (selectedDate != null) {
        final fromDate =
            DateUtils.dateOnly(selectedDate).toString().split(' ')[0];
        filterBloc.setFromDateControllerText(fromDate);
        AppLogger.log("From Date Selected: $fromDate");
      }
    });
  }

  void handleToDateSelection() {
    showDatePickerForSingleSelection((selectedDate) {
      if (selectedDate != null) {
        final toDate =
            DateUtils.dateOnly(selectedDate).toString().split(' ')[0];
        filterBloc.setToDateControllerText(toDate);
        AppLogger.log("To Date Selected: $toDate");
      }
    });
  }

  _handleShowFilter(PerformanceState state) async {
    var startDate = filterBloc.fromDateController.text;
    var endDate = filterBloc.toDateController.text;

    if (startDate.isEmpty || endDate.isEmpty) {
      AppLogger.log("Either Start Date or End Date is not selected yet.");
      return;
    }

    if (DateTime.parse(endDate).isBefore(DateTime.parse(startDate))) {
      AppLogger.log("Invalid Date Range: End Date cannot be before Start Date");
      return;
    }

    pref.selectedFromDate = startDate;
    pref.toDateToday = endDate;

    await bloc.loadData(
        selectedTap: state.isPerformanceActive == true ? "0" : "1");
    AppLogger.log("Filter applied with: $startDate to $endDate");
  }

  void showDatePickerForSingleSelection(
      void Function(DateTime?) onDateSelected) {
    final config = CalendarDatePicker2WithActionButtonsConfig(
      calendarType: CalendarDatePicker2Type.single,
      disableModePicker: true,
    );
    AppMessage.showTimePicker(
      context,
      initValue: _rangeDatePickerWithActionButtonsWithValue,
      config: config,
      valueChanged: (dates) {
        if (dates.isNotEmpty) {
          onDateSelected(dates.first);
        } else {
          onDateSelected(null);
        }
      },
    );
  }
  /* void handlePerformanceFilter(PerformanceState state) {
    AppMessage.showPerformanceFilterAlertDialog(context,
        positiveButtonText: "Show",
        negativeButtonText: "Cancel", onTimePickerPressed: (bloc) {
      showTimePicker(bloc, state);
    });
  }

  showTimePicker(FilterBloc filterBloc, PerformanceState state) {
    final config = CalendarDatePicker2WithActionButtonsConfig(
      calendarType: CalendarDatePicker2Type.range,
      disableModePicker: true,
    );
    AppMessage.showTimePicker(context,
        initValue: _rangeDatePickerWithActionButtonsWithValue,
        config: config, valueChanged: (dates) async {
      await _getValueText(dates, filterBloc);
      await bloc.loadData(
          selectedTap: state.isPerformanceActive == true ? "0" : "1");
      AppLogger.log("handleFilterButton ${dates.first}");
    });
  }

  Future<void> _getValueText(
    List<DateTime?> values,
    FilterBloc bloc,
  ) async {
    values =
        values.map((e) => e != null ? DateUtils.dateOnly(e) : null).toList();
    var valueText = (values.isNotEmpty ? values[0] : null)
        .toString()
        .replaceAll('00:00:00.000', '');

    if (values.isNotEmpty) {
      final startDate = values[0].toString().replaceAll('00:00:00.000', '');
      final endDate = values.length > 1
          ? values[1].toString().replaceAll('00:00:00.000', '')
          : 'null';
      valueText = '$startDate to $endDate';
      bloc.fromDateController.text = startDate;
      bloc.toDateController.text = endDate;

      pref.selectedFromDate = startDate;
      pref.toDateToday = endDate;
    }
  }*/
}
