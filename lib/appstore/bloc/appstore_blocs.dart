import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/boarddetails/bloc/boarddetails_bloc.dart';
import 'package:robomate/appstore/feature/productListByCourse/bloc/productlistcourse_bloc.dart';
import '../feature/board/bloc/board_bloc.dart';
import '../feature/courselist/bloc/courselist_bloc.dart';
import '../feature/getUpdateUserDetails/bloc/getupdateuser_bloc.dart';
import '../feature/payment_gateway_screen/bloc/payment_gateway_bloc.dart';
import '../feature/pinCode/bloc/state_bloc.dart';
import '../feature/productDetails/bloc/product_bloc.dart';
import '../repository/roboappstore_repository.dart';

List<BlocProvider> appStoreBloc = [
  BlocProvider(create: (context) => ProductBloc(RoboAppstoreRepository())),
  BlocProvider<BoardBlocName>(
    create: (context) => BoardBlocName(RoboAppstoreRepository()),
  ),
  BlocProvider(create: (context) => BoardDetailsBloc(RoboAppstoreRepository())),
  BlocProvider(
      create: (context) => ProductListCourseBloc(RoboAppstoreRepository())),

  BlocProvider<StateBloc>(
    create: (context) => StateBloc(RoboAppstoreRepository()),
  ),
  BlocProvider<UserBloc>(
    create: (context) =>  UserBloc(RoboAppstoreRepository()),
  ),
  BlocProvider(create: (_) => CourseListBloc(RoboAppstoreRepository())),

  BlocProvider<PaymentGatewayBloc>(
    create: (context) => PaymentGatewayBloc(RoboAppstoreRepository()),
  )
];
