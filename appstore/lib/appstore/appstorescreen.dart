import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/feature/productListByCourse/bloc/productlistcourse_bloc.dart';
import 'package:appstore/appstore/feature/productListByCourse/bloc/productlistcourse_event.dart';
import 'package:appstore/appstore/feature/productListByCourse/bloc/productlistcourse_state.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:mtcomman/base/base_page.dart';
import 'package:robomate/bloc/auth/password_bloc.dart';
import 'package:robomate/bloc/bloc_observer.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:robomate/routes/routes.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'courselistview.dart';
import 'feature/board/bloc/board_bloc.dart';
import 'feature/board/bloc/board_event.dart';
import 'feature/board/bloc/board_state.dart';
import 'feature/boarddetails/bloc/boarddetails_bloc.dart';
import 'feature/courselist/bloc/courselist_bloc.dart';
import 'feature/courselist/bloc/courselist_event.dart';
import 'feature/courselist/bloc/courselist_state.dart';

class AppStoreScreens extends BasePage {
  const AppStoreScreens({super.key});

  @override
  _AppStoreState createState() => _AppStoreState();
}

class _AppStoreState extends BaseState<AppStoreScreens>
    with TickerProviderStateMixin {
  final BoardDetailsBloc boardDetails =
  BoardDetailsBloc(RoboAppstoreRepository());
  final BoardBlocName boardBloc = BoardBlocName(RoboAppstoreRepository());
  final CourseListBloc courseBloc = CourseListBloc(RoboAppstoreRepository());
  final ProductListCourseBloc productBloc =
  ProductListCourseBloc(RoboAppstoreRepository());
  TabController? _tabController;
 var countValue=0;
var args;
 var transactionId;
  bool? isSuccess=false;
  @override
  void initState() {
    super.initState();
    initializeData();
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
     try {
       args = context.arguments as Map?;
       transactionId = args["transaction_Id"];
       isSuccess = args["is_success"];
       if(isSuccess==true){
         hideLoader(context);
         AppMessage.showTransactionSuccessDialog(context,transactionId);
       }
       else{
         print("isSuccess =false");
       }
     }catch(e){
print(e.toString());
     }
    });

    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    String boardDisplayName = "";
    countValue=pref.getUserBudgetCount(SessionManager.instance.selectedProduct.productCode) ??0;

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
          title: BlocBuilder<BoardBlocName, BoardNameState>(
            bloc:boardBloc,
            builder: (context, state) {
             if (state is BoardNameLoaded && state.boards.isNotEmpty) {
                boardDisplayName = state.boards[0].boardDisplayName;
                return Text(
                  boardDisplayName,
                  //  state.boards[0].boardDisplayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                );
              }else {
                return Container();
              }
            },
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart, color: Colors.white),
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.addCartScreen);
                  }
                ),
                 Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.yellow,
                    child: Text('${countValue??0}',
                        style: PoppinsTextStyle.regular().size12()
      ),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Container(
          child: BlocBuilder<CourseListBloc, CourseListState>(
            bloc:courseBloc,
            builder: (context, state) {
              if (state is CourseListLoaded) {
                _tabController ??=
                    TabController(length: state.courses.length, vsync: this);
                try
                {

                  int courseIndex = state.courses.indexWhere((course) => course.courseCode == pref.selectedCourseCode);
                       if (courseIndex == -1) courseIndex = 0;
                  productBloc.add(FetchProducts(state.courses[courseIndex].courseCode));

                  //pref.selectedCourseCode  0;
                       _tabController?.animateTo(courseIndex);
                }catch(e){

              }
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
                        tabs: state.courses
                            .map((course) => Tab(text: course.courseDisplayName))
                            .toList(),
                        onTap: (index) {
                          final courseCode = state.courses[index].courseCode;
                          productBloc.add(FetchProducts(courseCode));
                        },
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: state.courses.map((course) {
                          return BlocBuilder<ProductListCourseBloc,
                              ProductListCourseState>(
                            bloc:productBloc,
                            builder: (context, productState) {
                              if (productState is ProductListCourseLoading) {
                                return  Center(
                                    child:Container());
                              } else if (productState
                              is ProductListCourseLoaded) {
                                return CourseListView(
                                    courseDisplayName: course.courseDisplayName,
                                    borderDisplayname: boardDisplayName,
                                    courses: productState.products);
                              } else if (productState is ProductListCourseError) {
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
                    ),
                  ],
                );

              }else {
                return Container();
              }
            },
          ),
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
      boardBloc.add(FetchBoardName(selectedBoardDetail!.boardCode!,context));
      courseBloc.add(FetchCourses(selectedBoardDetail.boardCode!,context));
    } else {
      print("No board detail selected or board code is null.");
    }
  }
}
