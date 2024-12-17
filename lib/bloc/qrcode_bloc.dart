import 'package:flutter_bloc/flutter_bloc.dart';

class ChapterCodeCubit extends Cubit<String?> {
  ChapterCodeCubit() : super(null);

  void setChapterCodeHandel(String? chapterCode) {
    emit(chapterCode);
  }
}
