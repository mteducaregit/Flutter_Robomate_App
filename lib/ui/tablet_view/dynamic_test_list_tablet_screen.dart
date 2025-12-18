import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/bloc/filter_bloc.dart';
import 'package:robomate/bloc/subject_details/test_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import '../widgets/dynamic_test_list_tablet_item_container.dart';

class DynamicTestListTabletScreen extends BasePage {
  const DynamicTestListTabletScreen({super.key});

  @override
  State<DynamicTestListTabletScreen> createState() =>
      _DynamicTestListTabletScreenState();
}

class _DynamicTestListTabletScreenState
    extends BaseState<DynamicTestListTabletScreen>
    with TickerProviderStateMixin {
  late TestBloc _bloc;
  bool rendered = false;
  bool canPop = false;

  TabController? _tabController;

  List<Tab> _tabs = [];

  List<SubjectListModel> _subjectList = [];

  final List<DateTime?> _rangeDatePickerWithActionButtonsWithValue = [];

  late FilterBloc filterBloc;

  String startToEndTextValue = "";

  @override
  void initState() {
    _bloc = TestBloc();
    _bloc.getDynamicSubjectListFromDB();

    filterBloc = context.read<FilterBloc>();
    // filterBloc.createController();

    _subjectList = _bloc.state.subjectList ?? [];
    _tabs = _subjectList.map((subject) {
      return Tab(
        child: Text(
          subject.subjectDisplayName?.trim() ?? "",
        ),
      );
    }).toList();

    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(_handleTabSelection);
    super.initState();
  }

  @override
  void dispose() {
    filterBloc.fromDateController.dispose();
    filterBloc.toDateController.dispose();
    // filterBloc.close();
    super.dispose();
  }

  void _handleTabSelection() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd');

    String filter = "1";
    String? fromDate = pref.dynamicSelectFromDate;
    String? toDate = pref.dynamicSelectFromDate;
    try {
      filter = filterBloc.state.applicableFilter ?? "1";
      fromDate = formatter.format(formatter.parse(fromDate ?? ""));
      DateTime date2 = formatter.parse(toDate ?? "");
      DateTime tomorrow = date2.add(const Duration(days: 1));
      toDate = formatter.format(tomorrow);
      String? todayDate = pref.appConfiguration?.config?.today.toString() ?? "";
      _bloc.getDynamicTestTileFromDB(
          subjectCode: _bloc.state.subjectList
                  ?.elementAt(_tabController?.index ?? 0)
                  .subjectCode ??
              "",
          fromDate: fromDate,
          toDate: toDate,
          category: filter,
          today: todayDate);
    } on FormatException catch (e) {
      AppLogger.log(e.message);
      String? todayDate = pref.appConfiguration?.config?.today.toString() ?? "";

      _bloc.getDynamicTestTileFromDB(
          subjectCode: _bloc.state.subjectList
                  ?.elementAt(_tabController?.index ?? 0)
                  .subjectCode ??
              "",
          fromDate: "",
          toDate: "",
          category: filter,
          today: todayDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TestBloc, TestState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(state),
            body: Column(
              children: [
                Column(
                  children: [
                    /*Container(
                      height: 70,
                      color: HexColor.fromHex("#e9e9ea"),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                              flex: 1,
                              child: Text("Test Name",
                                  style: PoppinsTextStyle.medium(
                                          color: Colors.black54)
                                      .size14())),
                          Flexible(flex: 3, child: headerTitle())
                        ],
                      ),
                    ),*/
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Container(
                        height: 70,
                        color: HexColor.fromHex("#e9e9ea"),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.2,
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Text(
                                  "Test Name",
                                  style: const PoppinsTextStyle.medium(
                                          color: Colors.black54)
                                      .size14(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            headerTitle(context),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                (state.testTileList?.isNotEmpty == true)
                    ? testList(state)
                    : Expanded(child: emptyTestList(state)),
              ],
            ),
            persistentFooterButtons: <Widget>[
              Container(
                height: 50,
                color: Colors.orange.shade200,
                child: BlocBuilder<FilterBloc, FilterState>(
                    bloc: filterBloc,
                    builder: (context, state) {
                      return Row(
                        children: [
                          Text("Filter by: ",
                              style: const PoppinsTextStyle.medium(
                                      color: Colors.redAccent)
                                  .size12()),
                          const SizedBox(
                            width: 10,
                          ),
                          buildFilterOptionText(
                            text: "All",
                            cancelPress: () {},
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          state.isAttemptedChecked == true
                              ? buildFilterOptionText(
                                  text: "Attempted",
                                  cancelPress: () {},
                                )
                              : const SizedBox(width: 0),
                          const SizedBox(
                            width: 10,
                          ),
                          state.isUnAttemptedChecked == true
                              ? buildFilterOptionText(
                                  text: "Unattempted",
                                  cancelPress: () {},
                                )
                              : const SizedBox(width: 0),
                          const SizedBox(
                            width: 10,
                          ),
                          state.isObjectiveChecked == true
                              ? buildFilterOptionText(
                                  text: "Objective",
                                  cancelPress: () {},
                                )
                              : const SizedBox(width: 0),
                          const SizedBox(
                            width: 10,
                          ),
                          state.isSubjectiveChecked == true
                              ? buildFilterOptionText(
                                  text: "Subjective",
                                  cancelPress: () {},
                                )
                              : const SizedBox(width: 0),
                          const SizedBox(
                            width: 10,
                          ),
                          state.isLast7DaysChecked == true
                              ? buildFilterOptionText(
                                  text: "Last Week",
                                  cancelPress: () {},
                                )
                              : const SizedBox(width: 0),
                          const SizedBox(
                            width: 10,
                          ),
                          state.isCustomChecked == true
                              ? buildFilterOptionText(
                                  text: startToEndTextValue,
                                  cancelPress: () {},
                                )
                              : const SizedBox(width: 0),
                        ],
                      );
                    }),
              )
            ],
            floatingActionButton: buildFilter(),
          );
        });
  }

  AppBar appBar(TestState state) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        "${pref.selectedProduct?.productName}",
        style: const PoppinsTextStyle.medium(color: Colors.white).size18(),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          color: darkPinkColor,
          image: DecorationImage(
            image: AssetImage('assets/images/bg_bookList_header.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
      bottom: _bloc.state.subjectList?.isNotEmpty == true
          ? PreferredSize(
              preferredSize:
                  const Size.fromHeight(50), // Adjust the height as needed
              child: IntroStepBuilder(
                order: 2,
                overlayBuilder: (params) {
                  return buildHelperOverlay(params, _bloc.subjectListHelpText);
                },
                builder: (context, key) => _tabBarView(key),
              ),
            )
          : const PreferredSize(
              preferredSize: Size.fromHeight(0),
              child: SizedBox(
                height: 0,
              ),
            ),
      actions: [
        IconButton(
          icon: const Text(
            "ũ",
            style: TextStyle(
                fontFamily: "RoBo", color: Colors.white, fontSize: 25),
          ), //const Icon(Icons.help_outline, color: Colors.white),
          onPressed: () {
            Intro.of(context).start();
          },
        )
      ],
    );
  }

  PreferredSizeWidget _tabBarView(key) {
    return TabBar(
      key: key,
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

  Widget buildHelperOverlay(StepWidgetParams params, String searchHelpText) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.transparent,
      child: Column(
        children: [
          Text(
            searchHelpText,
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 16,
            ),
            child: Row(
              children: [
                IntroButton(
                  onPressed: params.onNext,
                  text: 'Next',
                ),
                const SizedBox(width: 4),
                IntroButton(
                  onPressed: params.onFinish,
                  text: 'Finish',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFilter() {
    return Container(
      height: 55.0,
      width: 55.0,
      color: Colors.transparent,
      child: IntroStepBuilder(
        order: 1,
        overlayBuilder: (params) {
          return buildHelperOverlay(params, _bloc.buyNowHelpText);
        },
        builder: (context, key) => FloatingActionButton(
            key: key,
            onPressed: () {
              handleFilterButton();
            },
            backgroundColor: redDarkColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            child: const Text(
              "ñ",
              style: TextStyle(fontFamily: "Robo", fontSize: 16),
            )),
      ),
    );
  }

  Widget emptyTestList(TestState state) {
    return const Center(
      child: Text("no Test available"),
    );
  }

  Widget buildFilterOptionText(
      {String? text, required VoidCallback? cancelPress}) {
    return InkWell(
      onTap: () {
        cancelPress;
      },
      child: Row(
        children: [
          Text("$text",
              style: const PoppinsTextStyle.medium(color: Colors.redAccent)
                  .size12()),
          const SizedBox(
            width: 5,
          ),
          const Text("ŀ",
              style: TextStyle(fontFamily: "Robo", color: Colors.redAccent)),
        ],
      ),
    );
  }

  Widget headerTitle(BuildContext context) {
    return Row(
      children: [
        Row(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "Total Questions",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "Max Marks",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "ATT/Max ATT",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "View Solution",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        buildSolutionContainerTitle(context),
      ],
    );
  }

  Widget buildSolutionContainerTitle(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Report",
          style: const PoppinsTextStyle.medium(color: Colors.black54).size14(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "View",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "Details",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "Email",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(
                "Download",
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size14(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
  /* Widget headerTitle() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Row(
            children: [
              Expanded(
                  flex: 1,
                  child: Text(
                    "Total Questions",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    "Max Marks",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    "ATT/Max ATT",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    "View Solution",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
            ],
          ),
        ),
        Expanded(flex: 1, child: buildSolutionContainerTitle())
      ],
    );
  }

  Widget buildSolutionContainerTitle() {
    return Column(
      children: [
        Text(
          "Report",
          style: PoppinsTextStyle.medium(color: Colors.black54).size14(),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                  flex: 1,
                  child: Text(
                    "View",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    "Details",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    "Email",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  )),
              Expanded(
                  flex: 1,
                  child: Text(
                    "Download",
                    style:
                        PoppinsTextStyle.medium(color: Colors.black54).size14(),
                  ))
            ],
          ),
        )
      ],
    );
  }*/

  Widget testList(TestState state) {
    return Expanded(
      child: ListView.separated(
          itemCount: state.testTileList?.length ?? 0,
          itemBuilder: (context, index) {
            final test = state.testTileList?[index];
            return DynamicTestListTabletItemContainer(testTile: test);
          },
          separatorBuilder: (BuildContext context, int index) {
            return const Divider(
              thickness: 1.5,
              color: Colors.black54,
            );
          }),
    );
  }

  void handleFilterButton() {
    AppMessage.showTestFilterAlertDialog(
      context,
      bloc: filterBloc,
      positiveButtonText: "Show",
      negativeButtonText: "Cancel",
      onPositivePressed: () {
        _handleShowFilter();
      },
      onTimePickerPressed: (bloc) {
        showTimePicker(bloc);
        return null;
      },
      onTimePickerPressedTo: (bloc) {
        showTimePickerTo(bloc);
        return null;
      },
    );
  }

  showTimePicker(FilterBloc bloc) {
    final config = CalendarDatePicker2WithActionButtonsConfig(
      calendarType: CalendarDatePicker2Type.range,
      disableModePicker: true,
    );
    AppMessage.showTimePicker(context,
        initValue: _rangeDatePickerWithActionButtonsWithValue,
        config: config, valueChanged: (dates) {
      _getValueText(dates, bloc);
    });
  }

  showTimePickerTo(FilterBloc bloc) {
    final config = CalendarDatePicker2WithActionButtonsConfig(
      calendarType: CalendarDatePicker2Type.range,
      disableModePicker: true,
    );
    AppMessage.showTimePicker(context,
        initValue: _rangeDatePickerWithActionButtonsWithValue,
        config: config, valueChanged: (dates) {
      _getValueText(dates, bloc);
    });
  }

  void _handleShowFilter() {
    String? todayDate = pref.appConfiguration?.config?.today.toString() ?? "";
    String filter = filterBloc.state.applicableFilter ?? "1";
    var startDate = filterBloc.fromDateController.text;
    var endDate = filterBloc.toDateController.text;
    filter = filterBloc.state.applicableFilter ?? "1";
    _bloc.getDynamicTestTileFromDB(
        subjectCode: _bloc.state.subjectList
                ?.elementAt(_tabController?.index ?? 0)
                .subjectCode ??
            "",
        fromDate: startDate,
        toDate: endDate,
        category: filter,
        today: todayDate);
  }

  void _getValueText(
    List<DateTime?> values,
    FilterBloc bloc,
  ) {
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
      startToEndTextValue = valueText;

      bloc.setFromDateControllerText(startDate);
      bloc.setToDateControllerText(endDate);
    }
  }
}
