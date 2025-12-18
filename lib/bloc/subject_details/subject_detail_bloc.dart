import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_logger.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/chapter_model.dart';
import '../../repository/auth_repo.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum SubjectDetailsStatus {
  invalid,
  valid,
}

// State
class SubjectDetailsState {
  SubjectDetailsStatus status;
  List<ChapterModel>? chapterList = [];

  SubjectDetailsState({
    this.status = SubjectDetailsStatus.invalid,
    this.chapterList = const [],
  });

  SubjectDetailsState copyWith({
    SubjectDetailsStatus? status,
    List<ChapterModel>? chapterList,
  }) {
    return SubjectDetailsState(
      status: status ?? this.status,
      chapterList: chapterList ?? this.chapterList,
    );
  }

  @override
  String toString() {
    return 'SubjectDetailsState { status: $status }';
  }
}

class SubjectDetailsBloc extends BaseCubit<SubjectDetailsState> {
  SubjectDetailsBloc() : super(initialValue: SubjectDetailsState());
  final AuthRepository _authRepository = AuthRepository();



  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  Future<bool> getChapterList() async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<ChapterModel> chapterList = [];
      await CourseDBHelper.getChapterList(
              subjectCode: SessionManager.instance.selectedSubject?.subjectCode
                      .toString() ??
                  "",
              userCode: SessionManager.instance.userModel.userCode ?? "")
          .then((value) {
        chapterList = value;
      });

      commit(state.copyWith(
          status: SubjectDetailsStatus.valid, chapterList: chapterList));

      return true;
    } catch (e) {
      AppLogger.log("$e");
      return false;
    }
  }

  Future<bool> onSignInRequest() async {
    try {
      return await _authRepository
          .onSignInRequest(
              email: pref.userEmail.toString(),
              password: pref.userPassword.toString())
          .then((response) {
        Map<String, List<String>> headers = response.headers.map;
        pref.token = headers["token"]?.first;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
