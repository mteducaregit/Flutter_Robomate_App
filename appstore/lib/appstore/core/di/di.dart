import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:robomate/network/authenticator.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../../feature/board/bloc/board_bloc.dart';
import '../../feature/board/event/board_one_time_bloc.dart';
import '../../feature/boarddetails/bloc/board_Details_bloc.dart';
import '../../feature/boarddetails/event/boardDetails_one_time_bloc.dart';
import '../../feature/cartitem/bloc/cartitem_bloc.dart';
import '../../feature/cartitem/event/cartitem_one_time_bloc.dart';
import '../../feature/chapterListByProduct/bloc/chapter_List_Product_bloc.dart';
import '../../feature/chapterListByProduct/event/chapterListPro_one_time_bloc.dart';
import '../../feature/courseList/event/courseList_one_time_bloc.dart';
import '../../feature/courselist/bloc/course_List_bloc.dart';
import '../../feature/getUpdateUserDetails/bloc/get_UpdateUser_Details_bloc.dart';
import '../../feature/getUpdateUserDetails/event/getUpdateUserDetails_one_time_bloc.dart';
import '../../feature/payment_gateway_screen/bloc/payment_gateway_bloc.dart';
import '../../feature/payment_gateway_screen/event/payment_one_time_bloc.dart';
import '../../feature/pinCode/bloc/pin_code_bloc.dart';
import '../../feature/pinCode/event/pincode_one_time_bloc.dart';
import '../../feature/productDetails/bloc/product_Details_bloc.dart';
import '../../feature/productDetails/event/productDetails_one_time_bloc.dart';
import '../../feature/productListByCourse/bloc/product_List_Course_bloc.dart';
import '../../feature/productListByCourse/event/productListCourse_one_time_bloc.dart';
import '../../repository/robo_appstore_repository.dart';
import 'package:robomate/network/endpoints.dart';

import '../../repository/roboappstore_repositoryimpl.dart';

final sls = GetIt.instance;

Future<bool> getUpServiceLocators() async {
  try {
    await _initCore();
    await _provideAppstoreRepository();
    await _provideAppstoreBloc();
    return true;
  } catch (e) {
    return false;
  }
}

Future<void> _initCore() async {
  final AppSharedPref pref = AppSharedPref.instance;

  final dio = Dio()
    ..options.baseUrl = Endpoints.baseUrl ?? ""
    ..options.headers = {'Content-Type': 'application/json; charset=utf-8'}
    ..options.connectTimeout =
        const Duration(seconds: Endpoints.connectionTimeout)
    ..options.receiveTimeout = const Duration(seconds: Endpoints.receiveTimeout)
    ..interceptors.addAll([
      Authenticator(),
      LogInterceptor(
          responseBody: kDebugMode,
          responseHeader: false,
          requestBody: kDebugMode,
          logPrint: (s) => log(s.toString(), name: "DIO")),
    ]);

  sls.registerSingleton<Dio>(dio);
  sls.registerSingleton<AppSharedPref>(pref);
}

Future<void> _provideAppstoreRepository() async {
  //repo
  sls.registerSingleton<AppstoreRepository>(
      RoboAppstoreRepositoryImpl(dio: sls(), pref: sls()));
}

Future<void> _provideAppstoreBloc() async {
  //BoardDetails
  sls.registerFactory<BoardBloc>(() => BoardBloc(repository: sls()));
  sls.registerFactory<BoardOneTimeBloc>(() => BoardOneTimeBloc());

  sls.registerFactory<CourseListBloc>(() => CourseListBloc(repository: sls()));
  sls.registerFactory<CourseListOneTimeBloc>(() => CourseListOneTimeBloc());

  sls.registerFactory<BoardDetailsBloc>(
      () => BoardDetailsBloc(repository: sls()));
  sls.registerFactory<BoardDetailsOneTimeBloc>(() => BoardDetailsOneTimeBloc());

  sls.registerFactory<ChapterListProductBloc>(
      () => ChapterListProductBloc(repository: sls()));
  sls.registerFactory<ChapterlistproOneTimeBloc>(
      () => ChapterlistproOneTimeBloc());

  sls.registerFactory<PaymentBloc>(() => PaymentBloc(repository: sls()));
  sls.registerFactory<PaymentOneTimeBloc>(() => PaymentOneTimeBloc());

  sls.registerFactory<ProductDetailsBloc>(
      () => ProductDetailsBloc(repository: sls()));
  sls.registerFactory<ProductDetailsOneTimeBloc>(
      () => ProductDetailsOneTimeBloc());

  sls.registerFactory<ProductListCourseBloc>(
      () => ProductListCourseBloc(repository: sls()));
  sls.registerFactory<ProductlistcourseOneTimeBloc>(
      () => ProductlistcourseOneTimeBloc());

  sls.registerFactory<GetUpdateUserDetailsBloc>(
      () => GetUpdateUserDetailsBloc(repository: sls()));
  sls.registerFactory<GetUpdateUserDetailsOneTimeBloc>(
      () => GetUpdateUserDetailsOneTimeBloc());

  sls.registerFactory<CartitemBloc>(() => CartitemBloc(repository: sls()));
  sls.registerFactory<CartitemOneTimeBloc>(() => CartitemOneTimeBloc());

  sls.registerFactory<PinCodeBloc>(() => PinCodeBloc(repository: sls()));
  sls.registerFactory<PincodeOneTimeBloc>(() => PincodeOneTimeBloc());
}
