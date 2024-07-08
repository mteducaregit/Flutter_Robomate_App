class DynamicTestQuestionDetailModel {
  String? deviceUniqueID;
  int? paperQuestionId;
  String? onlineStudentAssignmentPaperID;
  int? paperId;
  int? paperSectionId;
  int? questionId;
  String? studentAnswer;
  String? answerSelected;
  int? timeSpent;
  bool? isQuestionSkipped;
  bool? attemptedAnswer;
  bool? isAnsweredCorrect;
  double? questionMarks;
  double? questionMarksObtained;
  bool? isTextualSolnViewed;
  bool? isAVSolnViewed;
  bool? isTATSolnViewed;
  bool? isQuestonSubmitted;
  int? correctToIncorrect;
  int? incorrectToCorrect;
  int? incorrectToIncorrect;
  int? correctToUnanswered;
  int? inCorrectToUnanswered;
  bool? markforReview;
  bool? answeredMarkedforReview;
  double? bonusMark;

  DynamicTestQuestionDetailModel({
     this.deviceUniqueID,
     this.paperQuestionId,
     this.onlineStudentAssignmentPaperID,
     this.paperId,
     this.paperSectionId,
     this.questionId,
     this.studentAnswer,
     this.answerSelected,
     this.timeSpent,
     this.isQuestionSkipped,
     this.attemptedAnswer,
     this.isAnsweredCorrect,
     this.questionMarks,
     this.questionMarksObtained,
     this.isTextualSolnViewed,
     this.isAVSolnViewed,
     this.isTATSolnViewed,
     this.isQuestonSubmitted,
     this.correctToIncorrect,
     this.incorrectToCorrect,
     this.incorrectToIncorrect,
     this.correctToUnanswered,
     this.inCorrectToUnanswered,
     this.markforReview,
     this.answeredMarkedforReview,
     this.bonusMark,
  });

  factory DynamicTestQuestionDetailModel.fromJson(Map<String?, dynamic> json) {
    return DynamicTestQuestionDetailModel(
      deviceUniqueID: json['deviceUniqueID'],
      paperQuestionId: json['paperQuestionId'],
      onlineStudentAssignmentPaperID: json['onlineStudentAssignmentPaperID'],
      paperId: json['paperId'],
      paperSectionId: json['paperSectionId'],
      questionId: json['questionId'],
      studentAnswer: json['studentAnswer'],
      answerSelected: json['answerSelected'],
      timeSpent: json['timeSpent'],
      isQuestionSkipped: json['isQuestionSkipped'],
      attemptedAnswer: json['attemptedAnswer'],
      isAnsweredCorrect: json['isAnsweredCorrect'],
      questionMarks: json['questionMarks'].todouble(),
      questionMarksObtained: json['questionMarksObtained'].todouble(),
      isTextualSolnViewed: json['isTextualSolnViewed'],
      isAVSolnViewed: json['isAVSolnViewed'],
      isTATSolnViewed: json['isTATSolnViewed'],
      isQuestonSubmitted: json['isQuestonSubmitted'],
      correctToIncorrect: json['correctToIncorrect'],
      incorrectToCorrect: json['incorrectToCorrect'],
      incorrectToIncorrect: json['incorrectToIncorrect'],
      correctToUnanswered: json['correctToUnanswered'],
      inCorrectToUnanswered: json['inCorrectToUnanswered'],
      markforReview: json['markforReview'],
      answeredMarkedforReview: json['answeredMarkedforReview'],
      bonusMark: json['bonusMark'].todouble(),
    );
  }

  Map<String?, dynamic> toJson() {
    return {
      'deviceUniqueID': deviceUniqueID,
      'paperQuestionId': paperQuestionId,
      'onlineStudentAssignmentPaperID': onlineStudentAssignmentPaperID,
      'paperId': paperId,
      'paperSectionId': paperSectionId,
      'questionId': questionId,
      'studentAnswer': studentAnswer,
      'answerSelected': answerSelected,
      'timeSpent': timeSpent,
      'isQuestionSkipped': isQuestionSkipped,
      'attemptedAnswer': attemptedAnswer,
      'isAnsweredCorrect': isAnsweredCorrect,
      'questionMarks': questionMarks,
      'questionMarksObtained': questionMarksObtained,
      'isTextualSolnViewed': isTextualSolnViewed,
      'isAVSolnViewed': isAVSolnViewed,
      'isTATSolnViewed': isTATSolnViewed,
      'isQuestonSubmitted': isQuestonSubmitted,
      'correctToIncorrect': correctToIncorrect,
      'incorrectToCorrect': incorrectToCorrect,
      'incorrectToIncorrect': incorrectToIncorrect,
      'correctToUnanswered': correctToUnanswered,
      'inCorrectToUnanswered': inCorrectToUnanswered,
      'markforReview': markforReview,
      'answeredMarkedforReview': answeredMarkedforReview,
      'bonusMark': bonusMark,
    };
  }
}
