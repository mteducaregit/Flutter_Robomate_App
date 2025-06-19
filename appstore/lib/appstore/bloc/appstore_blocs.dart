import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/di.dart';
import '../feature/board/bloc/board_bloc.dart';
import '../feature/board/event/board_one_time_bloc.dart';
import '../feature/boarddetails/bloc/board_Details_bloc.dart';
import '../feature/boarddetails/event/boardDetails_one_time_bloc.dart';
import '../feature/cartitem/bloc/cartitem_bloc.dart';
import '../feature/cartitem/event/cartitem_one_time_bloc.dart';
import '../feature/chapterListByProduct/bloc/chapter_List_Product_bloc.dart';
import '../feature/chapterListByProduct/event/chapterListPro_one_time_bloc.dart';
import '../feature/courseList/event/courseList_one_time_bloc.dart';
import '../feature/courselist/bloc/course_List_bloc.dart';
import '../feature/getUpdateUserDetails/bloc/get_UpdateUser_Details_bloc.dart';
import '../feature/getUpdateUserDetails/event/getUpdateUserDetails_one_time_bloc.dart';
import '../feature/payment_gateway_screen/bloc/payment_gateway_bloc.dart';
import '../feature/payment_gateway_screen/event/payment_one_time_bloc.dart';
import '../feature/pinCode/bloc/pin_code_bloc.dart';
import '../feature/pinCode/event/pincode_one_time_bloc.dart';
import '../feature/productDetails/bloc/product_Details_bloc.dart';
import '../feature/productDetails/event/productDetails_one_time_bloc.dart';
import '../feature/productListByCourse/bloc/product_List_Course_bloc.dart';
import '../feature/productListByCourse/event/productListCourse_one_time_bloc.dart';

List<BlocProvider> appStoreBloc = [
  //BoardBloc
  BlocProvider<BoardBloc>(create: (context) => sls()),
  BlocProvider<BoardOneTimeBloc>(create: (context) => sls()),

  //BoardDetailsBloc
  BlocProvider<BoardDetailsBloc>(create: (context) => sls()),
  BlocProvider<BoardDetailsOneTimeBloc>(create: (context) => sls()),

  BlocProvider<CartitemBloc>(create: (context) => sls()),
  BlocProvider<CartitemOneTimeBloc>(create: (context) => sls()),

  BlocProvider<ChapterListProductBloc>(create: (context) => sls()),
  BlocProvider<ChapterlistproOneTimeBloc>(create: (context) => sls()),

  BlocProvider<CourseListBloc>(create: (context) => sls()),
  BlocProvider<CourseListOneTimeBloc>(create: (context) => sls()),

  BlocProvider<GetUpdateUserDetailsBloc>(create: (context) => sls()),
  BlocProvider<GetUpdateUserDetailsOneTimeBloc>(create: (context) => sls()),

  BlocProvider<PaymentBloc>(create: (context) => sls()),
  BlocProvider<PaymentOneTimeBloc>(create: (context) => sls()),

  BlocProvider<PinCodeBloc>(create: (context) => sls()),
  BlocProvider<PincodeOneTimeBloc>(create: (context) => sls()),

  BlocProvider<ProductDetailsBloc>(create: (context) => sls()),
  BlocProvider<ProductDetailsOneTimeBloc>(create: (context) => sls()),

  BlocProvider<ProductListCourseBloc>(create: (context) => sls()),
  BlocProvider<ProductlistcourseOneTimeBloc>(create: (context) => sls()),
];
