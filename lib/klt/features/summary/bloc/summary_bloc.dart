import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';

part 'summary_event.dart';
part 'summary_state.dart';

class KTSummaryBloc extends Bloc<KTSummaryEvent, KTSummaryState> {
  KTSummaryBloc() : super(KTSummaryState(data: SummaryModel.initial(), username: '')) {
    on<KTSummaryEvent>((event, emit) {
      switch (event) {
        case KTSummarySetDataEvent():
          break;
      }
    });
  }
}
