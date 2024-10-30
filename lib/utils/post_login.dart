import 'dart:developer';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/bloc/auth/signIn_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/cubits/login/login_cubit.dart';
import 'package:robomate/helpers/app_logger.dart';
import 'package:robomate/helpers/db_helper/db_helper.dart';
import 'package:robomate/models/demo_video_model.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/utils/data_base_copy.dart';
import 'package:robomate/utils/mt_constants.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/string_extensions.dart';
import 'package:robomate/utils/utils.dart';
import 'package:path/path.dart' as path;

class PostLogin {
  final SignInBloc _bloc = SignInBloc();
  final LoginCubit _loginCubit = LoginCubit();
  String returnPage = Routes.lmsCategoryScreen;
  bool handleOffile = false;
  bool handleOnline = false;

  Future<void> mainMethod() async {
    await getUserDetails();
    AppLogger.info("FLAG ${_bloc.pref.isfreeCourseListDowloaded}");
    if (_bloc.pref.isfreeCourseListDowloaded == false ||
        _bloc.pref.isfreeCourseListDowloaded == null) {
      await demoYoutubeVideo();
    }
  }

  Future doTask() async {
    var productDatabaseName =
        SessionManager.instance.selectedProduct.productCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;

    var result = '';
    if (productCode.isEmptyString) {
      File dbFile =
          File(await _bloc.getDatabasePath(productDatabaseName ?? ""));
      DataBaseCopy dbCopy = DataBaseCopy();
      String? strFolderLocation = _bloc.pref.sdcardLocation;
      String encryptedPath = path.join(
        strFolderLocation ?? "",
        SessionManager.instance.selectedProduct.productCode,
        SessionManager.instance.selectedProduct.courseName,
      );

      bool isDbFileCopied = _bloc.pref.productDBCopySuccessFull;

      if (!isDbFileCopied) {
        if (await dbFile.exists()) {
          await dbFile.delete();
        }
        if (encryptedPath.isNotEmpty && Directory(encryptedPath).existsSync()) {
          String dbPath = path.dirname(dbFile.path);
          bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
              encryptedPath, dbPath, MtConstants.databasePassword);
          if (isSuccess) {
            _bloc.pref.productDBCopySuccessFull = true;
            result = path.join(encryptedPath, dbFile.path);
          } else {
            result = '';
          }
        }
      } else {
        if (!await dbFile.exists()) {
          if (encryptedPath.isNotEmpty &&
              Directory(encryptedPath).existsSync()) {
            String dbPath = path.dirname(dbFile.path);
            bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
                encryptedPath, dbPath, MtConstants.databasePassword);
            if (isSuccess) {
              _bloc.pref.productDBCopySuccessFull = true;
              result = path.join(encryptedPath, dbFile.path);
            } else {
              result = 'success';
            }
          }
        }
      }
    }

    if (result.isEmptyString) {
      File file = File(result);
      if (await file.exists()) {
        DateTime lastModified = await file.lastModified();
        String formattedDate =
            DateFormat('yyyy-MM-dd HH:mm:ss').format(lastModified);

        if (formattedDate.isNotEmpty) {
          _bloc.pref.contentStructureLastDownloadDate = formattedDate;
          _bloc.pref.testLastDownloadDate = formattedDate;
        }
      }
    }
    HomeBloc homeBloc = HomeBloc();
    await homeBloc
        .checkProductDBExist(
            SessionManager.instance.selectedProduct.productCode)
        .then((value) async {
      if ((value == true)) {
        await homeBloc.getCoursePath().then((value) async {
          if (value) {
            homeBloc.insertColumnInCourseDB();
            _loginCubit.getConfigs();
            Map<String, dynamic> afEventValue = {
              "af_customer_user_id": _bloc.pref.userModel?.userCode ?? ""
            };
            Map<String, dynamic> eventValue = {
              "customer_user_id": _bloc.pref.userModel?.userCode ?? ""
            };

            Utils.AFLogEvent("af_login", afEventValue);
            Utils.FALogEvent("login", eventValue);
            Utils.FLlogEvent("login", eventValue);
          }
        });
      } else {
        if (_bloc.pref.sdCartLocation) {
          // await handleOnlineVia();
          handleOffile = false;
          handleOnline = true;
          Map<String, dynamic> afEventValue = {
            "af_customer_user_id": _bloc.pref.userModel?.userCode ?? ""
          };
          Map<String, dynamic> eventValue = {
            "customer_user_id": _bloc.pref.userModel?.userCode ?? ""
          };

          Utils.AFLogEvent("af_login", afEventValue);
          Utils.FALogEvent("login", eventValue);
          Utils.FLlogEvent("login", eventValue);
        } else {
          handleOffile = true;
          handleOnline = false;
          // await showSDCardAlert();
        }
      }
    });
  }

  Future getUserDetails() async {
    // try {
    Directory? externalDir = await getExternalStorageDirectory();
    Directory testDir = Directory('${externalDir?.path}/Test');
    Utils.deleteDir(testDir);

    await Future.wait([
      _bloc.getAllLMSCourseList(),
    ]).then((results) async {
      if (_bloc.pref.selectedProduct != null &&
          _bloc.pref.selectedProduct!.productCode.isEmptyString) {
        await doTask();
      } else {
        Map<String, dynamic> afEventValue = {
          "af_customer_user_id": _bloc.pref.userModel?.userCode ?? ""
        };
        Map<String, dynamic> eventValue = {
          "customer_user_id": _bloc.pref.userModel?.userCode ?? ""
        };

        Utils.AFLogEvent("af_login", afEventValue);
        Utils.FALogEvent("login", eventValue);
        Utils.FLlogEvent("login", eventValue);
        returnPage = Routes.lmsCategoryScreen;
      }
    });
    // } catch (error) {
    //   rethrow;
    // }
  }


   Future<void> saveFreeCourseList() async{
   await    _bloc.demoYoutubeVideo();
   }

  Future<bool> demoYoutubeVideo() async {
    HomeRepository homeRepository = HomeRepository();
    try {
      return await homeRepository.demoYoutubeVideo().then((response) {
        final demoVideo = DemoYoutubeVideoModel.fromJson(response.data[0]);
        saveYoutubeFreeVideos(demoVideo);
        return true;
      });
    } catch (e) {
      rethrow;
    }
  }

  saveYoutubeFreeVideos(DemoYoutubeVideoModel demoYoutubeVideoModel) async {
    await DBHelper.saveYoutubeFreeVideos(demoYoutubeVideoModel).then((val) {
      _bloc.pref.setfreeCourseListDowloadedFlag = true;
    });
    log(_bloc.pref.isfreeCourseListDowloaded.toString());
  }
}
