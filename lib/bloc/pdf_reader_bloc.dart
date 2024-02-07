import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/models/book_list_DB_model.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../helpers/db_helper.dart';
import '../models/book_analyse_model.dart';
import '../repository/home_repo.dart';
import 'base_bloc.dart';

enum PdfReaderStatus {
  invalid,
  valid,
}

// State
class PdfReaderState {
  PdfReaderStatus status;

  PdfReaderState({
    this.status = PdfReaderStatus.invalid,
  });

  PdfReaderState copyWith({
    PdfReaderStatus? status,
  }) {
    return PdfReaderState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''PdfReaderState { status: $status }''';
  }
}

class PdfReaderBloc extends BaseCubit<PdfReaderState> {
  PdfReaderBloc() : super(initialValue: PdfReaderState());

  Timer? timer;
  int timerValue = 0;

  trackerStart() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      ++timerValue;
    });
  }

  trackerStop(BooksModel? bookItem) {
    timer?.cancel();
    storeBookAnalyticsDate(bookItem);
  }

  Future<void> storeBookAnalyticsDate(BooksModel? bookItem) async {
    var bookAnalyseData=BookAnalyseModel(
      bookId: bookItem?.bookWebid,

    );
    await DBHelper.storeBookAnalyticsDate(bookAnalyseData);
  }
}
