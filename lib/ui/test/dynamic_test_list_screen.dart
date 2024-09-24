import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/filter_bloc.dart';
import 'package:robomate/bloc/subject_details/test_bloc.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../models/dynamic_test_tile_model.dart';
import '../../models/subject_list_model.dart';
import '../widgets/dynamic_test_list_item_container.dart';

class DynamicTestListScreen extends BasePage {
  const DynamicTestListScreen({super.key});

  @override
  State<DynamicTestListScreen> createState() => _DynamicTestListScreenState();
}

class _DynamicTestListScreenState extends BaseState<DynamicTestListScreen>
    with TickerProviderStateMixin {
  late TestBloc _bloc;
  bool rendered = false;
  bool canPop = false;

  TabController? _tabController;

  List<Tab> _tabs = [];

  List<SubjectListModel> _subjectList = [];

  final List<DateTime?> _rangeDatePickerWithActionButtonsWithValue = [];
    FilterBloc?  filterBloc ;

  @override
  void initState() {
    _bloc = context.read<TestBloc>();
    filterBloc =FilterBloc();
    filterBloc?.createController();

    _subjectList = _bloc.state.subjectList??[];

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
    AppLogger.log("dispose");
    filterBloc?.fromDateController.dispose();
    filterBloc?.toDateController.dispose();
    filterBloc?.close();
    _bloc?.close();
    Intro.of(context).dispose();
    super.dispose();
  }

  void _handleTabSelection() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd');

    String? filter = "1";
    String? fromDate = pref.dynamicSelectFromDate;
    String? toDate = pref.dynamicSelectFromDate;
    try {
      fromDate = formatter.format(formatter.parse(fromDate ?? ""));
      DateTime date2 = formatter.parse(toDate ?? "");
      DateTime tomorrow = date2.add(const Duration(days: 1));
      toDate = formatter.format(tomorrow);
      String? todayDate = pref.appConfiguration?.config?.today.toString() ?? "";
      _bloc.getDynamicTestTileFromDB(
          _bloc.state.subjectList
                  ?.elementAt(_tabController?.index ?? 0)
                  .subjectCode ??
              "",
          fromDate,
          toDate,
          filter,
          todayDate);
    } on FormatException catch (e) {
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TestBloc, TestState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(state),
            body: (state.testTileList?.length != null &&
                    state.testTileList!.isNotEmpty)
                ? testList(state)
                : emptyTestList(state),
            floatingActionButton:(state.testTileList?.length != null &&
                state.testTileList!.isNotEmpty)
                ? buildFilter():null,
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
      bottom: _bloc.state.subjectList?.isNotEmpty== true
          ? PreferredSize(
              preferredSize:
                  const Size.fromHeight(50), // Adjust the height as needed
              child: /*_tabBarView("")*/
              IntroStepBuilder(
                order: 2,

                overlayBuilder: (params) {
                  return buildHelperOverlay(params, _bloc.subjectListHelpText);
                },
                builder: (context, key) =>  _tabBarView(""),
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
          icon: const Icon(Icons.help_outline, color: Colors.white),
          onPressed: () {
            Intro.of(context).start();
          },
        )
      ],
    );
  }

  PreferredSizeWidget _tabBarView(key) {
    return TabBar(
    //  key: key,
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
      child:
    /*  FloatingActionButton(
       //   key: key,
        //  heroTag: "uniqueFilterButtonTag",
          onPressed: () {
            handleFilterButton();
          },
          backgroundColor: redDarkColor,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          child: const Text(
            "ñ",
            style: TextStyle(fontFamily: "Robo", fontSize: 16),
          ))*/

      IntroStepBuilder(
        order: 1,
        overlayBuilder: (params) {
          return buildHelperOverlay(params, _bloc.buyNowHelpText);
        },
        builder: (context, key) => FloatingActionButton(
            key: key,
            heroTag: "uniqueFilterButtonTag",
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

  Widget testList(TestState state) {
    return Expanded(
        flex: 1,
        child: ListView.separated(
            itemCount:state.testTileList?.length ?? 0,
            itemBuilder: (context, index) {
              final test = state.testTileList?[index];
              return  DynamicTestListItemContainer( testTile: test,testList:state.testTileList??[]);
            },
            separatorBuilder: (BuildContext context, int index) {
              return const Divider(
                thickness: 1.5,
                color: Colors.black54,
              );
            }));
  }

  void handleFilterButton() {
    AppMessage.showTestFilterAlertDialog(context,
        bloc: filterBloc!,
        positiveButtonText: "Show",
        negativeButtonText: "Cancel", onTimePickerPressed: (bloc) {
      showTimePicker(bloc);
    });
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
      bloc.fromDateController.text = startDate;
      bloc.toDateController.text = endDate;
    }
  }
}
