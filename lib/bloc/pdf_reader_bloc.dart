import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../helpers/db_helper/db_helper.dart';
import '../models/book_analyse_model.dart';
import '../models/book_list_model.dart';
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

  trackerStop(Books? bookItem, double? page) {
    timer?.cancel();
    storeBookAnalyticsDate(bookItem, page);
  }

  Future<void> storeBookAnalyticsDate(Books? bookItem, double? page) async {
    AppLogger.log(
        "storeBookAnalyticsDate timer tick : ${timer?.tick.toString()}");
    var bookAnalyseData = BookAnalyseModel(
        bookId: bookItem?.bookid ?? "NULL",
        bookTocId: bookItem?.id.toString(),
        bookUserId: SessionManager.instance.userModel.userCode,
        bookPageId: page?.toInt().toString() ?? "0",
        bookTimeSpent: timer!.tick < 900 ? timer?.tick : 900);

    await DBHelper.storeBookAnalyticsDate(bookAnalyseData);
  }
}
