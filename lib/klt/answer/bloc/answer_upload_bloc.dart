import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/answer/model/answer_upload_model.dart';

part 'answer_upload_event.dart';
part 'answer_upload_state.dart';

class KTAnswerUploadBloc
    extends Bloc<KTAnswerUploadEvent, KTAnswerUploadState> {
  KTAnswerUploadBloc() : super(KTAnswerUploadState.initial()) {
    on<KTAnswerUploadEvent>((event, emit) async {
      switch (event) {
        case KTAnswerUploadPassDataEvent():
          await _setupData(emitter: emit, data: event.data);
          break;
      }
    });
  }

  Future<void> _setupData(
      {required Emitter<KTAnswerUploadState> emitter,
      required KTAnswerUploadModel data}) async {
    emitter(state.setData(data: data));
  }
}
