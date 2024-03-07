import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/ui/subject_details/subject_detail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:collection/collection.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_logger.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/chapter_model.dart';
import '../../models/subject_list_model.dart';
import '../../models/topic_model.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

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
}
