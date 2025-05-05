import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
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
