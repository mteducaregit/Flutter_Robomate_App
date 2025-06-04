import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:robomate/network/authenticator.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import '../../../network/endpoints.dart';
import '../../feature/board/bloc/board_bloc.dart';
import '../../feature/board/event/board_one_time_bloc.dart';
import '../../feature/boardDetails/bloc/boardDetails_bloc.dart';
import '../../feature/boardDetails/event/boardDetails_one_time_bloc.dart';
import '../../feature/cartitemrenew/bloc/cartitem_bloc.dart';
import '../../feature/cartitemrenew/event/cartitem_one_time_bloc.dart';
import '../../feature/chapterListByProduct/bloc/chapterListPro_bloc.dart';
import '../../feature/chapterListByProduct/event/chapterListPro_one_time_bloc.dart';
import '../../feature/courseList/bloc/courseListre_bloc.dart';
import '../../feature/courseList/event/courseList_one_time_bloc.dart';
import '../../feature/getUpdateUserDetails/bloc/getUpdateUserDetails_bloc.dart';
import '../../feature/getUpdateUserDetails/event/getUpdateUserDetails_one_time_bloc.dart';
import '../../feature/payment_gateway/bloc/payment_gateway_bloc.dart';
import '../../feature/payment_gateway/event/payment_one_time_bloc.dart';
import '../../feature/pincode/bloc/pincoderenew_bloc.dart';
import '../../feature/pincode/event/pincode_one_time_bloc.dart';
import '../../feature/productListByCourse/bloc/productListCourse_bloc.dart';
import '../../feature/productListByCourse/event/productListCourse_one_time_bloc.dart';
import '../../feature/productdetails/bloc/productDetails_bloc.dart';
import '../../feature/productdetails/event/productDetails_one_time_bloc.dart';
import '../../repository/roboappstore_repository.dart';
import '../../repository/roboappstore_repositoryimpl.dart';

final sls = GetIt.instance;

Future<bool> setUpServiceLocators() async {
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

  sls.registerFactory<CourseListReBloc>(
      () => CourseListReBloc(repository: sls()));
  sls.registerFactory<CourselistOneTimeBloc>(() => CourselistOneTimeBloc());

  sls.registerFactory<BoardDetailsBloc>(
      () => BoardDetailsBloc(repository: sls()));
  sls.registerFactory<BoardDetailsOneTimeBloc>(() => BoardDetailsOneTimeBloc());

  sls.registerFactory<ChapterListProBloc>(
      () => ChapterListProBloc(repository: sls()));
  sls.registerFactory<ChapterlistproOneTimeBloc>(
      () => ChapterlistproOneTimeBloc());

  sls.registerFactory<PaymentBloc>(() => PaymentBloc(repository: sls()));
  sls.registerFactory<PaymentOneTimeBloc>(() => PaymentOneTimeBloc());

  sls.registerFactory<ProductDetailsBloc>(
      () => ProductDetailsBloc(repository: sls()));
  sls.registerFactory<ProductDetailsOneTimeBloc>(
      () => ProductDetailsOneTimeBloc());

  sls.registerFactory<ProductListCorBloc>(
      () => ProductListCorBloc(repository: sls()));
  sls.registerFactory<ProductlistcourseOneTimeBloc>(
      () => ProductlistcourseOneTimeBloc());

  sls.registerFactory<GetUpdateUserDetailsBloc>(
      () => GetUpdateUserDetailsBloc(repository: sls()));
  sls.registerFactory<GetUpdateUserDetailsOneTimeBloc>(
      () => GetUpdateUserDetailsOneTimeBloc());

  sls.registerFactory<CartitemBloc>(() => CartitemBloc(repository: sls()));
  sls.registerFactory<CartitemOneTimeBloc>(() => CartitemOneTimeBloc());

  sls.registerFactory<PincoderenewBloc>(
      () => PincoderenewBloc(repository: sls()));
  sls.registerFactory<PincodeOneTimeBloc>(() => PincodeOneTimeBloc());
}
