import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path/path.dart' as path;
import 'package:robomate/helpers/app_common.dart';
import 'package:sprintf/sprintf.dart';

import '../../helpers/app_message.dart';
import '../../models/video_download_model.dart';
import '../../repository/home_repo.dart';
import '../../utils/mtconstants.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';



// State
class VideoDownloadState {
  int? downloadStatus;
  VideoDownloadState({
    this.downloadStatus
  });

  VideoDownloadState copyWith({
   int?  downloadStatus
  }) {
    return VideoDownloadState(
      downloadStatus:downloadStatus ?? this.downloadStatus
    );
  }

  @override
  String toString() {
    return '';
  }
}

class VideoDownloadBloc extends BaseCubit<VideoDownloadState> {
  VideoDownloadBloc() : super(initialValue: VideoDownloadState());
  int? downloadStatus;
  final connectivityResult =   Connectivity().checkConnectivity();
  final HomeRepository _homeRepository = HomeRepository();
int chunksDownloaded=0;
int manifest1Size=0;
int manifest2Size=0;
int manifest3Size=0;
bool isDownloadStarted=false;
  String? productContentCodeAV;

  Future<void> handleVideoDownload({int? downloadStatus , String? productContentCodeAV,String? AVFileUrlOffline ,String? playableUrl}) async{
    try{
      this.productContentCodeAV=productContentCodeAV;
      this.downloadStatus=downloadStatus;
      await _homeRepository.assignVideoDownloadStatus(userCode:SessionManager.instance.userModel.userCode,productContentCode: productContentCodeAV,appAction: 1).then((value)async{
        Map<String,dynamic> response =value.data;
        if(!isEmpty(response.toString()))
        {
          bool isSuccess =response["isSuccess"];

          bool allowDownload =response["AllowDownload"];

          String strErrorMessage=response.containsKey("Message")==true ?response["Message"] :"Unable to download Video.";

          if(isSuccess && allowDownload)
          {
            chunksDownloaded = 0;
            manifest1Size = 0;
            manifest2Size = 0;
            manifest3Size = 0;
            isDownloadStarted=true;
            downloadStatus = MTConstants.DOWLOAD_STATUS_STARTED;
            commit(state.copyWith(downloadStatus: downloadStatus));
if(isEmpty(playableUrl))
  {
    await _homeRepository.getAccessContentUrl(AVFileUrlOffline??"", productContentCodeAV??"").then((value)async{
   Map<String,dynamic> response =value.data;
   if(response["ContentUrl"].toString().contains(".mp4")) {
     downloadStatus = MTConstants.DOWLOAD_STATUS_NOT_STARTED;
     commit(state.copyWith(downloadStatus: downloadStatus));
     AppMessage.errorMessage("Lecture is unavailable for download.");
   } else {
var playableUrl=response["ContentUrl"];
String authUrl = "${pref.appConfiguration?.config?.apiRootUrl ?? "https://roboapi.robomateplus.in/"}${sprintf("ams/getkey?KID=%1\$s", [productContentCodeAV])}";
String loc = path.join(SessionManager.instance.selectedProduct.productCode??"", SessionManager.instance.selectedSubject?.subjectCode, productContentCodeAV);

await getVideoDownloadData(url:playableUrl,authUrl:authUrl,location: loc);


     }
    });
  }
else
  {
    String loc = path.join(SessionManager.instance.selectedProduct.productCode??"", SessionManager.instance.selectedSubject?.subjectCode, productContentCodeAV);
    String authUrl = "${pref.appConfiguration?.config?.apiRootUrl ?? "https://roboapi.robomateplus.in/"}${sprintf("ams/getkey?KID=%1\$s", [productContentCodeAV])}";
    await getVideoDownloadData(url:playableUrl,authUrl:authUrl,location: loc);
  }

          }

        }
        else
        {
          AppMessage.errorMessage('Unable to Download Video');
        }
      });

    }catch(e)
    {

    }

  }

   Future<void>getVideoDownloadData({String? url, String? authUrl, String? location, int? num})
  async{
 await _homeRepository.getVideoDownloadData(url,authUrl,location).then((value){
   var header= value.headers.map;
   var response =value.data;

 VideoDownloadModel vDModel=VideoDownloadModel();

   vDModel.fileName=url?.substring(url.lastIndexOf("/")+1,url.length);
   vDModel.message=location;
   vDModel.downloadMessage=response;
   vDModel.code=num??0;





});

  }


   Future<void> handleAppDownloadManifest()
   async{

   }

  Future<void> downloadVideoChunks(String strings, int num,)
  async{

    String loc = [
      SessionManager.instance.selectedProduct.productCode??"", SessionManager.instance.selectedSubject?.subjectCode, productContentCodeAV,
      strings[1]
    ].join(Platform.pathSeparator);


  }

}
