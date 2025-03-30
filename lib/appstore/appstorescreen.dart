import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/productListByCourse/bloc/productlistcourse_bloc.dart';
import 'package:robomate/appstore/feature/productListByCourse/bloc/productlistcourse_event.dart';
import 'package:robomate/appstore/feature/productListByCourse/bloc/productlistcourse_state.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/bloc/auth/password_bloc.dart';
import 'package:robomate/bloc/bloc_observer.dart';
import 'package:robomate/helpers/app_common.dart';
import '../../routes/routes.dart';
import '../ui/base/base_page.dart';
import '../utils/session_manager.dart';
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

  @override
  void initState() {
    super.initState();
    initializeData();
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    String boardDisplayName = "";
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => boardBloc),
        BlocProvider(create: (_) => courseBloc),
        BlocProvider(create: (_) => productBloc),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: BlocBuilder<BoardBlocName, BoardNameState>(
            builder: (context, state) {
              if (state is BoardNameLoading) {
                return const Text("Loading...",
                    style: TextStyle(color: Colors.white));
              } else if (state is BoardNameLoaded && state.boards.isNotEmpty) {
                boardDisplayName = state.boards[0].boardDisplayName;
                return Text(
                  boardDisplayName,
                  //  state.boards[0].boardDisplayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                );
              } else if (state is BoardNameError) {
                return Text(state.message,
                    style: const TextStyle(color: Colors.white));
              } else {
                return const Text("No Data",
                    style: TextStyle(color: Colors.white));
              }
            },
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart, color: Colors.white),
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addCartScreen),
                ),
                const Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.yellow,
                    child: Text('0',
                        style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: BlocBuilder<CourseListBloc, CourseListState>(
          builder: (context, state) {
            if (state is CourseListLoading) {
              return Container(color: Colors.white,);
            } else if (state is CourseListLoaded) {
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

            } else if (state is CourseListError) {
              return Center(child: Text("Error: ${state.message}"));
            } else {
              return const Center(child: Text("Select a Tab to View Courses"));
            }
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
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

  Future<void> initializeData() async {
    final selectedBoardDetail = SessionManager.instance.selectedBoardDetail ??
        (SessionManager.instance.boardDetailsList.isNotEmpty
            ? SessionManager.instance.boardDetailsList.first
            : null);

    if (selectedBoardDetail?.boardCode != null) {
      boardBloc.add(FetchBoardName(selectedBoardDetail!.boardCode!));
      courseBloc.add(FetchCourses(selectedBoardDetail.boardCode!));
    } else {
      print("No board detail selected or board code is null.");
    }
  }
}
