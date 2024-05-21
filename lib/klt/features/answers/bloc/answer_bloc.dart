import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';

import '../../../../utils/session_manager.dart';
import '../../../repository/test_module_repo.dart';

part 'answer_event.dart';
part 'answer_state.dart';

class KTAnswerBloc extends Bloc<KTAnswerEvent, KTAnswerState> {
  final TestModuleRepository repository;

  KTAnswerBloc({required this.repository})
      : super(KTAnswerState(
          data: KTAnswerModel.initial(),
          currentIndex: 0,
          subjectDisplayName: '',
          subjectColor: '',
        )) {
    on<KTAnswerEvent>((event, emit) async {
      switch (event) {
        case KTAnswerSetDataEvent():
          await _setData(emitter: emit, model: event.model);
          break;
        case KTAnswerClickPdfEvent():
          await _onClickPdf(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTAnswerUpdateIndexEvent():
          await _onUpdateIndex(emitter: emit, index: event.newIndex);
          break;
      }
    });
  }

  Future<void> _setData(
      {required Emitter<KTAnswerState> emitter,
      required KTAnswerModel model}) async {
    final session = SessionManager.instance;
    final color = session.selectedSubject?.subjectColor ?? "";
    final name = session.selectedSubject?.subjectDisplayName ?? "";
    emitter(state.setTitle(name: name, color: color));
    emitter(state.setData(data: model));
  }

  Future<void> _onClickPdf({required AnswerOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(AnswerOneTimeShowAnswerEvent());
  }

  Future<void> _onUpdateIndex(
      {required Emitter<KTAnswerState> emitter, required int index}) async {
    emitter(state.setIndex(index: index));
  }
}
