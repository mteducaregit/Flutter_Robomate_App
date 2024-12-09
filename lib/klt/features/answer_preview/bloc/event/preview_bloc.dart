import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../../../../models/subjective_answer_sheet_model.dart';
import '../../../../../storage/app_shared_pref.dart';
import '../../../../../utils/utils.dart';
import '../../../../repository/test_module_repo.dart';


part 'preview_event.dart';
part 'preview_state.dart';

class AnswerPreviewBloc
    extends Bloc<AnswerPreviewEvent, AnswerPreviewState> {
  TestModuleRepository repository;

  AnswerPreviewBloc({required this.repository}) : super(AnswerPreviewInitial()) {
    on<AnswerPreviewEvent>((event, emit) {
      switch (event) {
        case AnswerPreviewOkDialogEvent():
          emit(AnswerPreviewOkDialog(title: event.title,  message:event.message,index: event.index));
          break;
        case AnswerPreviewItemDeletedEvent():
         emit(AnswerPreviewItemDeleted());
         break;
      }
    });
  }


}
