import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:mtcomman/models/subject_test_summary_model.dart';
import 'package:robomate/utils/session_manager.dart';

import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import '../../../../../storage/app_shared_pref.dart';
import '../../../../../utils/utils.dart';
import '../../../../repository/test_module_repo.dart';
import '../../model/subjective_test_delete_summary_model.dart';
import '../../model/upload_model.dart';
import '../upload_bloc.dart';
import 'answer_upload_bloc.dart';

part 'answer_upload_event.dart';
part 'answer_upload_state.dart';

class AnswerUploadBloc
    extends Bloc<AnswerUploadEvent, AnswerUploadState> {
  TestModuleRepository repository;

  AnswerUploadBloc({required this.repository}) : super(AnswerUploadInitial()) {
    on<AnswerUploadEvent>((event, emit) {
      switch (event) {
        case AnswerUploadSnackEvent():
          emit(AnswerUploadSnack(message: event.message , isSuccess: event.isSuccess));
          break;
        case AnswerUploadNavigateEvent():
          emit(AnswerUploadNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case AnswerUploadPassDataEvent():
        break;
        case AnswerUploadClearMemoryDialogEvent():
         emit(AnswerUploadClearMemoryDialog(answerSheetList:event.answerSheetList));
         break;
        case AnswerUploadAlertOkDialogEvent():
          emit(AnswerUploadAlertOkDialog(title: event.title,  message:event.message));
          break;
        case AnswerUploadPassPreviewEvent():
          emit(AnswerUploadPassPreview(data:event.data,index: event.index));
        break;
        case AnswerUploadDialogEvent():
          emit(AnswerUploadDialog(title: event.title,  message:event.message));
        break;
        case AnswerUploadLoadingEvent():
          emit(AnswerUploadLoading(message: event.message));
         break;
        case AnswerUploadShowPopUpEvent():
          emit(AnswerUploadShowPopUp());

          break;
      }
    });
  }


}
