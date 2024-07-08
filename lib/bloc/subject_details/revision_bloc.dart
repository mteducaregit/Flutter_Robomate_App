import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/request_content_model.dart';
import '../../models/revision_model.dart';
import '../../repository/home_repo.dart';
import '../../utils/keys.dart';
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

  final HomeRepository _homeRepository = HomeRepository();
  var platform = const MethodChannel("example.robomate/channel");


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
      return null;
    }
  }

  Future<void> refresh(
      bool isPlayMode, bool isVideoCompleted, double totalDuration) async {

    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    var revisionList = await CourseDBHelper.getRevisionList(
        SessionManager.instance.userModel.userCode ?? "",
        SessionManager.instance.selectedSubject?.subjectCode ?? "");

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

        await CourseDBHelper.setRevisionSequence(
            newRevisionList[i].sequence ?? 0,
            newRevisionList[i].productContentCode ?? "");
      }
    }
    await refresh(true, false, 0);
  }

  setVideoCompleteData(double totalDuration) {}

   Future<RequestContentModel> getContentAccessUrl(RevisionModel? revisionItem) async{
     RequestContentModel  requestContentModel =RequestContentModel();
     await _homeRepository
        .getAccessContentUrl(
        revisionItem?.productContentFileUrl?? "",
        revisionItem?.productContentCode ?? "").then( (response) async{
       var datas = await decodeResponse(response);
       requestContentModel.message=datas?["ContentUrl"];
       requestContentModel.hasToken=datas?["hasToken"];
       requestContentModel.subTitlePath=datas?["SubtitleUrl"];

     });

      return requestContentModel;


  }

  Future<Map<String, dynamic>?> decodeResponse(Response response) async {
    var encVal = response.headers["ENC"] != null ? true : false;
    if (encVal) {
      if (response.data.containsKey("ApiData")) {
        try {
          String strEncResponse = response.data["ApiData"];
          String key =  Keys.adminTempKey; // Retrieve key from resources
          String? strIV;
          if (pref.userModel?.userCode == null ||
              (pref.userModel?.userCode?.length ?? 0) < 16) {
            strIV = key;
          } else {
            strIV = pref.userModel?.userCode?.substring(0, 16);
          }

          var strDecResponse =
          await callNativeEncryption(strEncResponse, strIV ?? "", key);
          Map<String, dynamic> objDec = json.decode(strDecResponse ?? "");
          return objDec;
        } catch (e) {
          return null;
        }
      }
      return null;
    }
    return null;
  }


  Future<String?> callNativeEncryption(
      String response, String strIV, String key) async {
    try {
      var arguments = {'response': response, 'strIV': strIV, 'key': key};
      var v = await platform.invokeMethod("nativeEncryption", arguments);
      // {"response": response, "strIV": strIV, "key": key}
      return v;
    } catch (e) {
    }
    return null;
  }


}
