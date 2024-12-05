import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../models/subject_test_summary_model.dart';
import '../../../../routes/routes.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../../utils/mt_constants.dart';
import '../../../../utils/session_manager.dart';
import '../../../../utils/utils.dart';
import '../../../repository/test_module_repo.dart';
import 'package:disk_space/disk_space.dart';

import '../../upload/bloc/event/answer_upload_bloc.dart';
import '../../upload/bloc/upload_bloc.dart';
import '../../upload/model/upload_model.dart';
import 'event/preview_bloc.dart';

part 'answer_preview_event.dart';
part 'answer_preview_state.dart';

class KTAnswerPreviewBloc
    extends Bloc<KTAnswerPreviewEvent, KTAnswerPreviewState> {
  TestModuleRepository repository;
  AppSharedPref pref = AppSharedPref.instance;
  final connectivityResult = Connectivity().checkConnectivity();

  List< SubjectiveAnswerSheetModel> answerSheetModelList = [];

  KTAnswerPreviewBloc({required this.repository})
      : super(KTAnswerPreviewState.initial()) {
    on<KTAnswerPreviewEvent>((event, emit) async {
      switch (event) {
        case KTAnswerPreviewPassDataEvent():
        await _setupData(emitter: emit, data: event.data , index:  event.index);
          break;
        case KTAnswerPreviewLoadDataEvent():
          _loadData(emitter: emit , index: event.index);
         break;
        case KTAnswerPreviewLoadUpdatedImageEvent():
          _updateImage(emitter: emit,
              imagePath: event.imagePath??"",
              destinationPath: event.destinationPath??"",
              index: event.index);
         break;
        case KTAnswerPreviewUpdateIndexEvent():
          _updateIndex(index: event.index);
         break;
        case KTAnswerPreviewDeleteEvent():
          _deleteItem(index: event.index ,previewBloc:event. previewBloc);
      }
    });
  }

Future<void> _deleteItem({
  required int index,
  required AnswerPreviewBloc  previewBloc
})async{
     try {
       var model = state.imageList?[index];
if(model!=null) {
  model.isDeleted = 1;
  final now = DateTime.now();
  final formattedDate = DateFormat("yyyy-MM-dd HH:mm").format(now);
  model.modifiedOn = formattedDate;
  model.modifiedBy = SessionManager.instance.userModel.userCode;

    var value =await repository.manipulateIndSubjectiveAnswerSheetPaper(
      model: model);

    add(KTAnswerPreviewUpdateIndexEvent(index: 0));

       var tempList = state.imageList;
       tempList?.removeAt(index);

       Completer<KTAnswerPreviewState> completer1 = Completer<KTAnswerPreviewState>();
       completer1.complete(state.setImageData(data: tempList));

       var stateToRetern = await completer1.future;
       emit(stateToRetern);

      previewBloc.add(AnswerPreviewItemDeletedEvent());
}

     }catch(e){
      AppLogger.log(e.toString()) ;
     }

}
  Future<void> _updateIndex({
    required int index,
  })async{
   try{
     Completer<KTAnswerPreviewState> completer1 = Completer<KTAnswerPreviewState>();
     completer1.complete(state.setIndex(index: index));
     var stateToRetern=  await completer1.future;
     emit(stateToRetern);

   }catch(e){
    AppLogger.log(e.toString());
   }
}
 Future<void> _updateImage({
   required Emitter<KTAnswerPreviewState> emitter,
   required String imagePath,
    required String destinationPath,

   required int? index,

 })async{
     try{


       File(imagePath).copySync(destinationPath);
     File(imagePath).deleteSync();

     var updateList=state.imageList;

     updateList?[index??0].answerSheetImagePath=destinationPath;
     Completer<KTAnswerPreviewState> completer1 = Completer<KTAnswerPreviewState>();

     completer1.complete(state.setImageData(data: updateList));
     var stateToRetern=  await completer1.future;
     emit(stateToRetern);
     }catch(e){
       AppLogger.log(e.toString());

     }
 }


 Future<void> _loadData({
   required Emitter<KTAnswerPreviewState> emitter,
   required int  index
 })async{
     try {
       Completer<KTAnswerPreviewState> completer1 = Completer<KTAnswerPreviewState>();

       var answerSheet = await repository.getSubjectiveAnswerSheetList(
           testTypeCode: state.data?.testTypeCode ?? "",
           testCode: state.data?.testCode ?? "",
           userCode: SessionManager.instance.userModel.userCode ?? "");
       completer1.complete(state.setImageData(data: answerSheet));
       var stateToRetern=  await completer1.future;
       emit(stateToRetern);

       add(KTAnswerPreviewUpdateIndexEvent(index: index));

     }catch(e){
       AppLogger.log(e.toString());
     }
 }

  Future<void> _setupData(
      {
        required Emitter<KTAnswerPreviewState> emitter,
        required SubjectiveAnswerSheetModel? data ,
        required int  index
      }) async {
     try {

       emitter(state.setData(data: data));

       add(KTAnswerPreviewLoadDataEvent(data: data , index:index));
     }catch(e){
       AppLogger.log(e.toString());
     }
  }
}

