//import 'package:appstore/appstore/feature/productListByCourse/bloc/productlistcourse_event.dart';
import 'package:appstore/appstore/helper/app_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:appstore/appstore/routes/Routes.dart';
import 'package:robomate/utils/session_manager.dart';
import 'courselistview.dart';
import 'feature/board/bloc/board_bloc.dart';
import 'feature/board/bloc/board_event.dart';
import 'feature/board/bloc/board_state.dart';
import 'feature/board/event/board_one_time_bloc.dart';
import 'package:appstore/appstore/feature/courselist/bloc/course_List_bloc.dart';
import 'package:appstore/appstore/feature/courselist/bloc/course_List_state.dart';
import 'package:appstore/appstore/feature/courselist/bloc/course_List_event.dart';
import 'package:appstore/appstore/feature/courselist/event/courseList_one_time_bloc.dart';
import 'feature/productListByCourse/bloc/product_List_Course_bloc.dart';
import 'feature/productListByCourse/bloc/product_List_Course_state.dart';
import 'feature/productListByCourse/bloc/product_List_Course_event.dart';
import 'feature/productListByCourse/event/productListCourse_one_time_bloc.dart';
import 'helper/app_message.dart';

class AppStoreScreens extends BasePage {
  const AppStoreScreens({super.key});

  @override
  _AppStoreState createState() => _AppStoreState();
}

class _AppStoreState extends BaseState<AppStoreScreens>
    with TickerProviderStateMixin {
  /*final BoardBlocName boardBloc = BoardBlocName(RoboAppstoreRepository());*/
  // final CourseListBloc courseBloc = CourseListBloc(RoboAppstoreRepository());
  /* final ProductListCourseBloc productBloc =
      ProductListCourseBloc(RoboAppstoreRepository());*/
  TabController? _tabController;
  var countValue = 0;
  var args;
  var transactionId;
  bool? isSuccess = false;

  @override
  void initState() {
    super.initState();
    initializeData();
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      try {
        args = context.arguments as Map?;
        transactionId = args["transaction_Id"];
        isSuccess = args["is_success"];
        if (isSuccess == true) {
          hideLoader(context);
          AppMessage.showTransactionSuccessDialog(context, transactionId);
        } else {
          print("isSuccess =false");
        }
      } catch (e) {
        print(e.toString());
      }
    });

    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    String boardDisplayName = "";
    countValue =
        pref.getUserBudgetCount(pref.selectedProduct?.productCode) ?? 0;

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushNamedAndRemoveUntil(
          Routes.homeScreen2,
          (r) => false,
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                Routes.homeScreen2,
                (r) => false,
              );
            },
          ),
          title: buildBoardTitle(context, boardDisplayName),
          //  title: buildTitle(context),
          /* title: BlocBuilder<BoardBloc, BoardreState>(
            builder: (context, state) {
              if (state.boardName!.isNotEmpty) {
                boardDisplayName = state.boardName![0].boardDisplayName;
                return Text(
                  boardDisplayName,
                  //  state.boards[0].boardDisplayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                );
              } else {
                return Container();
              }
            },
          ),*/
          actions: [
            Stack(
              children: [
                IconButton(
                    icon: const Icon(Icons.shopping_cart, color: Colors.white),
                    onPressed: () {
                      Navigator.pushNamed(context, Routes.addCartScreen);
                    }),
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.yellow,
                    child: Text('${countValue ?? 0}',
                        style: PoppinsTextStyle.regular().size12()),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: BlocBuilder<CourseListBloc, CourseListState>(
          builder: (context, state) {
            if (state is CourseListHasData) {
              _tabController ??=
                  TabController(length: state.courseList!.length, vsync: this);
              try {
                int courseIndex = state.courseList!.indexWhere(
                    (course) => course.courseCode == pref.selectedCourseCode);
                if (courseIndex == -1) courseIndex = 0;
                /*productBloc.add(
                    FetchProducts(state.courseList![courseIndex].courseCode));*/
                BlocProvider.of<ProductListCourseBloc>(context).add(
                    fetchProductListcr(
                        oneTimeBloc:
                            BlocProvider.of<ProductlistcourseOneTimeBloc>(
                                context),
                        courseCode: state.courseList![courseIndex].courseCode));

                //pref.selectedCourseCode  0;
                _tabController?.animateTo(courseIndex);
              } catch (e) {}
              return Column(
                children: [
                  Container(
                    color: Colors.redAccent[700],
                    child: TabBar(
                      controller: _tabController,
                      labelColor: Colors.yellowAccent,
                      unselectedLabelColor: Colors.white,
                      indicatorColor: Colors.yellowAccent,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: state.courseList!
                          .map((course) => Tab(text: course.courseDisplayName))
                          .toList(),
                      onTap: (index) {
                        final courseCode = state.courseList![index].courseCode;
                        BlocProvider.of<ProductListCourseBloc>(context).add(
                            fetchProductListcr(
                                oneTimeBloc: BlocProvider.of<
                                    ProductlistcourseOneTimeBloc>(context),
                                courseCode: courseCode));
                        // productBloc.add(FetchProducts(courseCode));
                      },
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: state.courseList!.map((course) {
                        return BlocBuilder<ProductListCourseBloc,
                            ProductListCourseState>(
                          builder: (context, productState) {
                            final uiState = productState.uiState;
                            if (uiState is ProductListCorLoading) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            } else if (uiState is ProductListCorHasData) {
                              return CourseListView(
                                courseDisplayName: course.courseDisplayName,
                                borderDisplayname: boardDisplayName,
                                courses: productState.productListByCourse!,
                              );
                            } else if (uiState is ProductListCorError) {
                              return Center(
                                  child: Text("Error: ${uiState.message}"));
                            } else if (uiState is ProductListCorEmpty) {
                              return const Center(child: Text("No Products"));
                            } else {
                              return const Center(child: Text("Unknown State"));
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  /*Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: state.courseList!.map((course) {
                        return BlocBuilder<ProductListCourseBloc,
                            ProductListCourseState>(
                          builder: (context, productState) {
                            if (productState is ProductListCourseLoading) {
                              return Center(child: Container());
                            } else if (productState
                                is ProductListCourseLoaded) {
                              return CourseListView(
                                  courseDisplayName: course.courseDisplayName,
                                  borderDisplayname: boardDisplayName,
                                  courses: productState.products);
                            } else if (productState
                                is ProductListCourseError) {
                              return Center(
                                  child:
                                      Text("Error: ${productState.message}"));
                            } else {
                              return const Center(child: Text("No Products"));
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ),*/
                ],
              );
            } else {
              return Container();
            }
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _makeCall();
          },
          backgroundColor: Colors.green,
          elevation: 10.0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
          child: Image.asset(
            "assets/icons/ic_tollfree.png",
            height: 30,
            width: 30,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  void _makeCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: "1800 2100 009",
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  Future<void> initializeData() async {
    final selectedBoardDetail = SessionManager.instance.selectedBoardDetail ??
        (SessionManager.instance.boardDetailsList.isNotEmpty
            ? SessionManager.instance.boardDetailsList.first
            : null);

    if (selectedBoardDetail?.boardCode != null) {
      BlocProvider.of<BoardBloc>(context).add(getBoard(
        oneTimeBloc: BlocProvider.of<BoardOneTimeBloc>(context),
        boardCode: selectedBoardDetail!.boardCode,
      ));
      BlocProvider.of<CourseListBloc>(context).add(fetchCourseList(
        oneTimeBloc: BlocProvider.of<CourseListOneTimeBloc>(context),
        boardCode: selectedBoardDetail.boardCode.toString(),
      ));

      /*  boardBloc.add(FetchBoardName(selectedBoardDetail!.boardCode!, context));*/
      //  courseBloc.add(FetchCourses(selectedBoardDetail.boardCode!, context));
    } else {
      print("No board detail selected or board code is null.");
    }
  }

  Widget buildTitle(BuildContext context) {
    return Text(
      SessionManager.instance.selectedBoardName?.boardDisplayName.toString() ??
          "",
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: Colors.white),
    );
  }

  Widget buildBoardTitle(BuildContext context, String boardDisplayName) {
    return BlocBuilder<BoardBloc, BoardreState>(
      builder: (context, state) {
        final boardList = state.boardName;

        if (boardList != null && boardList.isNotEmpty) {
          final displayName = boardList[0].boardDisplayName ?? "Boards";
          return Text(
            displayName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white),
          );
        } else {
          return const Text(
            "Boards",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white),
          );
        }
      },
    );
  }
}
