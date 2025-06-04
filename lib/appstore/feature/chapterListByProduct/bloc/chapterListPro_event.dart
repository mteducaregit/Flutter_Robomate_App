import '../event/chapterListPro_one_time_bloc.dart';

sealed class ChapterlistproEvent {}

final class getChapterListPro extends ChapterlistproEvent {
  final ChapterlistproOneTimeBloc oneTimeBloc;
  final String productCode;
  getChapterListPro({required this.oneTimeBloc, required this.productCode});
}

final class getAddToCart extends ChapterlistproEvent {
  final ChapterlistproOneTimeBloc oneTimeBloc;
  final String product;
  final String deviceCode;
  getAddToCart(
      {required this.oneTimeBloc,
      required this.product,
      required this.deviceCode});
}
