import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:collection/collection.dart';
import '../../helpers/app_logger.dart';
import '../../helpers/course_db_helper.dart';
import '../../models/subject_list_model.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

enum SubjectDetailsStatus {
  invalid,
  valid,
}

// State
class SubjectDetailsState {
  SubjectDetailsStatus status;
  final List<SubjectListModel>? subjectList;
  final SubjectListModel? selectedSubject;
  SubjectDetailsState(
      {this.status = SubjectDetailsStatus.invalid,
      this.subjectList = const [],
      this.selectedSubject});

  SubjectDetailsState copyWith({
    SubjectDetailsStatus? status,
    List<SubjectListModel>? subjectList,
    SubjectListModel? selectedSubject,
  }) {
    return SubjectDetailsState(
        status: status ?? this.status,
        subjectList: subjectList ?? this.subjectList,
        selectedSubject: selectedSubject ?? this.selectedSubject);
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
      AppLogger.log("getProductDatabasePath directory:$directory");
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  Future<void> getTopicList(
      {required String chapterCode,
      required String subjectCode,
      required String userCode}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    await CourseDBHelper.getTopicList(chapterCode, subjectCode, userCode);
  }
}
