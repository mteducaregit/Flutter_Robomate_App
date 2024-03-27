import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_logger.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/product_content_details_model.dart';
import '../../models/revision_model.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

enum RevisionListStatus {
  invalid,
  valid,
}

// State
class RevisionListState {
  RevisionListStatus status;
  List<RevisionModel>? revisionList;

  RevisionListState(
      {this.status = RevisionListStatus.invalid, this.revisionList});

  RevisionListState copyWith(
      {RevisionListStatus? status, List<RevisionModel>? revisionList}) {
    return RevisionListState(
      status: status ?? this.status,
      revisionList: revisionList ?? this.revisionList,
    );
  }

  @override
  String toString() {
    return 'RevisionListState { status: $status }';
  }
}

class RevisionListBloc extends BaseCubit<RevisionListState> {
  RevisionListBloc() : super(initialValue: RevisionListState());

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

  Future<void> refresh(
      bool isPlayMode, bool isVideoCompleted, double totalDuration) async {
    int accessCount = 0;
    if (isVideoCompleted) {
      accessCount = setVideoCompleteData(totalDuration);
    }

    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    var revisionList = await CourseDBHelper.getRevisionList(
        SessionManager.instance.userModel.userCode ?? "",
        SessionManager.instance.selectedSubject?.subjectCode ?? "");
    AppLogger.log("refresh : ${revisionList?.length}");
    commit(state.copyWith(
        status: RevisionListStatus.valid, revisionList: revisionList));
  }

  Future<void> deleteRevisionListItem(String productContentCode) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    await CourseDBHelper.deleteRevisionListItem(
        productContentCode, SessionManager.instance.userModel.userCode ?? "");
    await refresh(true, false, 0);
  }

  Future<void> setRevisionSequence(List<RevisionModel>? newRevisionList) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    if (newRevisionList != null) {
      for (int i = 0; i < newRevisionList.length; i += 1) {
        newRevisionList[i].sequence = i + 1;
        AppLogger.log(
            "setRevisionSequence  revision  name :  ${newRevisionList[i].revisionName} ");
        AppLogger.log(
            "setRevisionSequence  revision  sequence :  ${newRevisionList[i].sequence} ");

        await CourseDBHelper.setRevisionSequence(
            newRevisionList[i].sequence ?? 0,
            newRevisionList[i].productContentCode ?? "");
      }
    }
    await refresh(true, false, 0);
  }

  setVideoCompleteData(double totalDuration) {}
}
