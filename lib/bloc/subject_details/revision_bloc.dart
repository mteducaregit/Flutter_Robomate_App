import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../helpers/app_message.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/request_content_model.dart';
import '../../models/revision_model.dart';
import '../../network/endpoints.dart';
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

  String assetName="";
  String? assetId;
  String? locatorName ;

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

 Future<bool?> getVideoFlag() async{
   try
       {
         return  await _homeRepository.getVideoFlag().then((value) async{
             bool isPythonFlag=value.data["VideoPalyerAPIFlag"].toString().contains("python");
             return isPythonFlag ;
          });
       }catch(e){
     AppMessage.errorMessage("Unknown Error");
   }
 }
  Future<RequestContentModel?>generateUrlWithAssetName(String path, String productContentCode) async{

    try {
      return   await _homeRepository.getMKIOAssetName(path, productContentCode).then((
          value) async {
        assetName = value.data["AssetName"];
        assetId=assetName.substring(assetName.length - 5);
        locatorName="${assetId}_stream_locator";

       return   await getStreamLocator(assetName);
      });
    }catch(e)
    {
      AppMessage.errorMessage("Unknown Error");

    }
    return null;

  }
  Future<RequestContentModel?> getStreamLocator(String assetName) async{
    try {
      return await _homeRepository.getStreamLocator(assetName).then((value) async{
        List<dynamic> streamingLocators = value.data['streamingLocators'];

        if (streamingLocators.length > 0) {
          return await getRetrieveTracksForISMInternal(assetName);
        } else {
          return await getRetrieveTracksForISM(assetName);

        }
      });
    }catch(e)
    {
      AppMessage.errorMessage("Unknown Error");
    }
    return null ;
  }

  Future<RequestContentModel?> getRetrieveTracksForISMInternal(String assetName)async {
    try {
     return  await _homeRepository.getRetrieveTracksForISM(assetName).then((value) async {
// Accessing 'spec' object
        Map<String, dynamic> specObject = value.data['spec'];

// Parsing 'files'
        List<dynamic> filesArray = specObject['files'];
        List<String> filesNames = [];
        for (var fileObject in filesArray) {
          String fileName = fileObject['name'];
          int fileSize = fileObject['size'];
          filesNames.add(fileName);
        }

        bool hasismfile = false;
        String filename = '';

        for (int i = 0; i < filesNames.length - 1; i++) {
          filename = filesNames[i];
          if (filename.contains('.ism')) {
            hasismfile = true;
            break;
          }
        }
       return  await getMP4URLFromStreamLocator(assetName, locatorName, hasismfile);

      });
    }catch(e)
    {
      AppMessage.errorMessage("Unknown Error");
    }
    return null ;
  }



  Future<RequestContentModel?> getRetrieveTracksForISM(String assetName)async {
    try {
      await _homeRepository.getRetrieveTracksForISM(assetName).then((value) async {
// Accessing 'spec' object
        Map<String, dynamic> specObject = value.data['spec'];

// Parsing 'files'
        List<dynamic> filesArray = specObject['files'];
        List<String> filesNames = [];
        for (var fileObject in filesArray) {
          String fileName = fileObject['name'];
          int fileSize = fileObject['size'];
          filesNames.add(fileName);
        }

        bool hasismfile = false;
        String filename = '';

        for (int i = 0; i < filesNames.length - 1; i++) {
          filename = filesNames[i];
          if (filename.contains('.ism')) {
            hasismfile = true;
            break;
          }
        }

        await createLocator(assetName, locatorName,hasismfile);
        //    await getMP4URLFromStreamLocator(assetName, locatorName, hasismfile);

      });
    }catch(e)
    {
      AppMessage.errorMessage("Unknown Error");
    }

  }

  Future<RequestContentModel?> getMP4URLFromStreamLocator(String assetName ,String? locatorName, bool hasISMFile) async{
    try {
      RequestContentModel  requestContentModel =RequestContentModel();

      return  await _homeRepository.getMP4URLFromStreamLocator(locatorName).then((value) async{
        String path="";

        if (hasISMFile == true) {
          List<dynamic> streamingPathsArray = value.data['streamingPaths'];
          if (streamingPathsArray.isNotEmpty) {
            for (var streamingPathObject in streamingPathsArray) {
              if (streamingPathObject['streamingProtocol'] == "Hls") {
                List<dynamic> pathsArray = streamingPathObject['paths'];
                for (var pathItem in pathsArray) {
                  path = pathItem as String; // Assuming path is a String
                }
              }
            }
          } else {
            List<dynamic> downloadPathsArray = value.data['downloadPaths'];
            path = downloadPathsArray[0] as String; // Assuming path is a String
          }
        } else {
          List<dynamic> downloadPathsArray = value.data['downloadPaths'];
          path = downloadPathsArray[0] as String; // Assuming path is a String
        }


        if(isEmpty(path))
        {
          return  await createLocator(assetName,locatorName,false);
        } else {
          var finalUrl =Endpoints.MKIOVideoUrl +path;

          var mPlayableURL = finalUrl ;
          var authUrl="";
          var mIsHasToken = true;
          var SubtitleUrl = "";
          requestContentModel.message=mPlayableURL;
          requestContentModel.hasToken=mIsHasToken;
          requestContentModel.subTitlePath=SubtitleUrl;

           return requestContentModel;

        }

      });

    }catch(e)
    {
      AppMessage.errorMessage("Unknown Error");
    }
  }

  Future<RequestContentModel?> createLocator(String assetName ,String? locatorName, bool hasISMFile) async{
    try{
      return   await _homeRepository.createLocator(assetName,locatorName,hasISMFile).then((value)async{
        var locatorName =value.data["name"];
      return await  getMP4URLFromStreamLocator(assetName,locatorName,hasISMFile);

      });

    }catch(e)
    {
      AppMessage.errorMessage("Unknown Error");
    }
    return null ;
  }


  // todo : base64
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
