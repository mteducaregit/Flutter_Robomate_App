import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../repository/roboappstore_repository.dart';
import 'chapterlistbyproduct_event.dart';
import 'chapterlistbyproduct_state.dart';

class ChapterListProductBloc
    extends Bloc<ChapterListByProductEvent, ChapterListByProductState> {
  final RoboAppstoreRepository repository;

  ChapterListProductBloc(this.repository) : super(ChapterInitial()) {
    on<FetchChapters>(_onFetchChapters);
  }

  Future<void> _onFetchChapters(
      FetchChapters event, Emitter<ChapterListByProductState> emit) async {
    emit(ChapterLoading());
    try {
      final chapters =
          await repository.chapterListByProductCode(event.productCode);
      emit(ChapterLoaded(chapters));
    } catch (e) {
      emit(ChapterError(e.toString()));
    }
  }
}
