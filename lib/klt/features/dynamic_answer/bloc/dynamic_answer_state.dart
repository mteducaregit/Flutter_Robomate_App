
import 'package:mtcomman/models/question_model.dart';
import '../../answers/model/answer_model.dart';
import '../model/dynamic_answer_model.dart';

class KTDynamicAnswerState {
  final KTDynamicAnswerModel data;
  final int currentIndex;
  final int sectionCurrentIndex;

  final String subjectDisplayName;
  final String subjectColor;
  final List<QuestionModel> showAnswer;
  final List<QuestionModel> section;

 final bool drawerIsOpen;
  KTDynamicAnswerState({
    required this.data,
    required this.currentIndex,
    required this.sectionCurrentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.showAnswer,
    required this.section,
required this.drawerIsOpen
  });

  KTDynamicAnswerState copyWith({
    KTDynamicAnswerModel? data,
    int? currentIndex,
    int? sectionCurrentIndex,

    String? subjectDisplayName,
    String? subjectColor,
    List<QuestionModel>? showAnswer,
    List<QuestionModel>? section,

    bool? drawerIsOpen
  }) =>
      KTDynamicAnswerState(
          data: data ?? this.data,
          currentIndex: currentIndex ?? this.currentIndex,
          sectionCurrentIndex: sectionCurrentIndex ?? this.sectionCurrentIndex,
          subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
          subjectColor: subjectColor ?? this.subjectColor,
          showAnswer: showAnswer??this.showAnswer,
          section:section ?? this.section,
          drawerIsOpen:drawerIsOpen ?? this.drawerIsOpen
      );

  KTDynamicAnswerState setData({required KTDynamicAnswerModel data}) => copyWith(data: data);

  KTDynamicAnswerState setQuestions({
    required List<QuestionModel> showAnswer,
    required List<QuestionModel> section,

  }) =>
      copyWith(
          showAnswer: showAnswer,
          section: section
      );

  KTDynamicAnswerState setIndex({required int index}) => copyWith(currentIndex: index);

  KTDynamicAnswerState setSectionIndex({required int index}) => copyWith(sectionCurrentIndex: index);

  KTDynamicAnswerState setTitle({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);

  KTDynamicAnswerState updateSectionCurrentPage({required int sectionIndex , required int questionIndex}) {
    return  copyWith(
      sectionCurrentIndex: sectionIndex,
      currentIndex: questionIndex,
    );
  }

  KTDynamicAnswerState drawerOpen({ required bool? isDrawerOpen}) =>
      copyWith(drawerIsOpen: isDrawerOpen);

}
