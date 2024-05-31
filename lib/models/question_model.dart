import 'dart:collection';

class QuestionModel {
  String? questionCode;
  String? questionText;
  String? questionType;
  String? questionLevel;
  String? option1;
  String? option2;
  String? option3;
  String? option4;
  String? option5;
  String? option6;
  String? rightAns;
  String? wrongAns;
  String? skipMarks;
  String? paragraphCode;
  String? paragraphText;
  bool? isTextualExpl;
  bool? isAVExpl;
  bool? isTATExpl;
  String? answerText;
  String? explanation;
  String? productContentCodeAV;
  String? productContentCodeTAT;
  String? startTime;
  String? endTime;
  bool? isSync;
  bool? isSkip;
  bool? isSubmit;
  String? userSelectedOption;
  String? userAnswerOptionOrder;
  String? questionActivityID;
  bool? isAnswerCorrect;
  String? attemptedAns;
  int? questionDuration;
  String? questionmarks;
  String? questionMarksObtained;
  bool? isAVSolnViewed;
  bool? isTextualSolnViewed;
  bool? isTATSolnViewed;
  List<String>? questionImageList;
  List<String>? multipleSelectedOption;
  String? instructions;
  String? matchA, matchB, matchC;
  String? sectionName;
  int? sectionId,
      sectionSequence,
      questionNo,
      paperId,
      questionId,
      paperQuestionId;
  bool? isFIBInteger;
  bool? isMarkForReview;
  int? optionCount = 4;
  int? columnACount = 5;
  int? columnBCount = 5;
  int? columnCCount = 5;
  HashMap<int, List<String>>? hashMapMatchColumnValues;
  HashMap<int, int>? hashMapFIBValues;
  String? testomaniaQuestionDetailsId;
  String? studentTestomaniaPropertyId;
  String? questionTagId;
  int? maxAnswers;
  int? hasOptionalQuestion = 0;
  bool? isEncrypted;

  QuestionModel({
    this.questionCode,
    this.questionText,
    this.questionType,
    this.questionLevel,
    this.option1,
    this.option2,
    this.option3,
    this.option4,
    this.option5,
    this.option6,
    this.rightAns,
    this.wrongAns,
    this.skipMarks,
    this.paragraphCode,
    this.paragraphText,
    this.isTextualExpl,
    this.isAVExpl,
    this.isTATExpl,
    this.answerText,
    this.explanation,
    this.productContentCodeAV,
    this.productContentCodeTAT,
    this.startTime,
    this.endTime,
    this.isSync,
    this.isSkip,
    this.isSubmit,
    this.userSelectedOption,
    this.userAnswerOptionOrder,
    this.questionActivityID,
    this.isAnswerCorrect,
    this.attemptedAns,
    this.questionDuration,
    this.questionmarks,
    this.questionMarksObtained,
    this.isAVSolnViewed,
    this.isTextualSolnViewed,
    this.isTATSolnViewed,
    this.questionImageList,
    this.multipleSelectedOption,
    this.instructions,
    this.matchA,
    this.matchB,
    this.matchC,
    this.sectionName,
    this.sectionId,
    this.sectionSequence,
    this.questionNo,
    this.paperId,
    this.questionId,
    this.paperQuestionId,
    this.isFIBInteger,
    this.isMarkForReview,
    this.optionCount,
    this.columnACount,
    this.columnBCount,
    this.columnCCount,
    this.hashMapMatchColumnValues,
    this.hashMapFIBValues,
    this.testomaniaQuestionDetailsId,
    this.studentTestomaniaPropertyId,
    this.questionTagId,
    this.maxAnswers,
    this.hasOptionalQuestion,
    this.isEncrypted,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      questionCode: json['QuestionCode'],
      questionText: json['QuestionText'],
      questionType: json.containsKey("QuestionTypeCode")
          ? json['QuestionTypeCode']
          : json['QuestionType'],
      questionLevel: json['QuestionLevel'],
      option1: json['Option1'],
      option2: json['Option2'],
      option3: json['Option3'],
      option4: json['Option4'],
      option5: json['Option5'],
      option6: json['Option6'],
      rightAns:
          json.containsKey("mRightAns") ? json['mRightAns'] : json['RightAns'],
      wrongAns: json.containsKey("IncorrectMark")
          ? json['IncorrectMark']
          : json['WrongAns'],
      skipMarks:
          json.containsKey("SkipMark") ? json['SkipMark'] : json['SkipMarks'],
      paragraphCode: json['ParagraphCode'],
      paragraphText: json['ParagraphText'],
      isTextualExpl: json['IsTextSolution'],
      isAVExpl: json.containsKey("IsAVSolution")
          ? json['IsAVSolution']
          : json['IsAVSolnViewed'],
      isTATExpl: json['IsTATSolnViewed'],
      answerText: json['AnswerText'],
      explanation: json['Explanation'],
      productContentCodeAV: json['ProductContentCodeAV'],
      productContentCodeTAT: json['ProductContentCodeTAT'],
      startTime: json['StartTime'],
      endTime: json['EndTime'],
      isSync: json['IsSync'],
      isSkip: json['mIsSkip'],
      isSubmit: json['mIsSubmit'],
      userAnswerOptionOrder: json['AnswerOrderSeq'] ?? "",
      questionActivityID: json.containsKey("ObjTestResultDetailsId")
          ? json['ObjTestResultDetailsId']
          : json["EOMTestResultDetailsId"],
      isAnswerCorrect: json['IsAnsweredCorrect'],
      attemptedAns: json['AttemptedAnswer'],
      questionDuration: json['QuestionDuration'],
      questionmarks: json['QuestionMarks'],
      questionMarksObtained: json['QuestionMarksObtained'],
      isAVSolnViewed: json['IsAVSolnViewed'],
      isTextualSolnViewed: json['IsTextualSolnViewed'],
      isTATSolnViewed: json['IsTATSolnViewed'],
      instructions: json["Instructions"] ?? json['Direction'],
      matchA: json.containsKey("MatchA") ? json["MatchA"] : json['ColumnA'],
      matchB: json.containsKey("MatchB") ? json["MatchB"] : json['ColumnB'],
      matchC: json.containsKey("MatchC") ? json["MatchC"] : json['ColumnC'],
      sectionName: json.containsKey("SectionName")
          ? json['SectionName']
          : json["DynamicQueSectionName"],
      sectionId: json.containsKey("PaperSectionID")
          ? json['PaperSectionID']
          : json["DynamicQueSectionID"],
      sectionSequence: json.containsKey("SectionSequence")
          ? json['SectionSequence']
          : json["DynamicQueSectionSeq"],
      questionNo: json.containsKey("QuestionNo")
          ? json['QuestionNo']
          : json["DynamicQuestionNum"],
      paperId: json['PaperID'],
      questionId: json.containsKey("QuestionId")
          ? json['QuestionId']
          : json["QuestionID"],
      paperQuestionId: json['PaperQuestionID'],
      isFIBInteger: json.containsKey("IsIntegerType")
          ? json["IsIntegerType"]
          : json['IsTextualExpl'],
      isMarkForReview: json['MarkforReview'],
      optionCount: json.containsKey("OptionCount")
          ? json['OptionCount']
          : json["OmrOptionCount"],
      columnACount: json.containsKey("ColumnACount")
          ? json['ColumnACount']
          : json["OmrColumnACount"],
      columnBCount: json.containsKey("ColumnBCount")
          ? json['ColumnBCount']
          : json["OmrColumnBCount"],
      columnCCount: json.containsKey("ColumnCCount")
          ? json['ColumnCCount']
          : json["OmrColumnCCount"],
      testomaniaQuestionDetailsId: json['TestomaniaQuestionDetailsId'],
      studentTestomaniaPropertyId: json['StudentTestomaniaPropertyId'],
      questionTagId: json['QuestionTagId'],
      maxAnswers: json.containsKey("MaxAnswerallow")
          ? json['MaxAnswerallow']
          : json['maxanswerallowed'],
      hasOptionalQuestion: (json.containsKey("HasOptionalQuestions")
                  ? json["HasOptionalQuestions"]
                  : json['hasoptionalquestions']) ==
              true
          ? 1
          : 0,
      isEncrypted: json['isEncrypted'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'QuestionCode': questionCode,
      'QuestionText': questionText,
      'QuestionTypeCode': questionType,
      'QuestionLevel': questionLevel,
      'Option1': option1,
      'Option2': option2,
      'Option3': option3,
      'Option4': option4,
      'Option5': option5,
      'Option6': option6,
      'mRightAns': rightAns,
      'WrongAns': wrongAns,
      'SkipMarks': skipMarks,
      'ParagraphCode': paragraphCode,
      'ParagraphText': paragraphText,
      'IsTextSolution': isTextualExpl,
      'IsAVSolution': isAVExpl,
      'IsTATSolnViewed': isTATExpl,
      'AnswerText': answerText,
      'Explanation': explanation,
      'ProductContentCodeAV': productContentCodeAV,
      'ProductContentCodeTAT': productContentCodeTAT,
      'StartTime': startTime,
      'EndTime': endTime,
      'IsSync': isSync,
      'mIsSkip': isSkip,
      'mIsSubmit': isSubmit,
      'AnswerOrderSeq': userAnswerOptionOrder,
      'ObjTestResultDetailsId': questionActivityID,
      'IsAnsweredCorrect': isAnswerCorrect,
      'AttemptedAnswer': attemptedAns,
      'QuestionDuration': questionDuration,
      'QuestionMarks': questionmarks,
      'QuestionMarksObtained': questionMarksObtained,
      'IsAVSolnViewed': isAVSolnViewed,
      'IsTextualSolnViewed': isTextualSolnViewed,
      'IsTATSolnViewed': isTATSolnViewed,
      'Instructions': instructions,
      'MatchA': matchA,
      'MatchB': matchB,
      'MatchC': matchC,
      'SectionName': sectionName,
      'PaperSectionID': sectionId,
      'SectionSequence': sectionSequence,
      'QuestionNo': questionNo,
      'PaperID': paperId,
      'QuestionID': questionId,
      'PaperQuestionID': paperQuestionId,
      'IsIntegerType': isFIBInteger,
      'MarkforReview': isMarkForReview,
      'OptionCount': optionCount,
      'ColumnACount': columnACount,
      'ColumnBCount': columnBCount,
      'ColumnCCount': columnCCount,
      'TestomaniaQuestionDetailsId': testomaniaQuestionDetailsId,
      'StudentTestomaniaPropertyId': studentTestomaniaPropertyId,
      'QuestionTagId': questionTagId,
      'maxanswerallowed': maxAnswers,
      'hasoptionalquestions': hasOptionalQuestion,
      'isEncrypted': isEncrypted,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'QuestionCode': questionCode,
      'QuestionText': questionText,
      'QuestionTypeCode': questionType,
      'QuestionLevel': questionLevel,
      'Option1': option1,
      'Option2': option2,
      'Option3': option3,
      'Option4': option4,
      'Option5': option5,
      'Option6': option6,
      'IncorrectMark': rightAns,
      'CorrectMark': wrongAns,
      'SkipMarks': skipMarks,
      'ParagraphCode': paragraphCode,
      'ParagraphText': paragraphText,
      'IsTextSolution': isTextualExpl,
      'IsAVSolution': isAVExpl,
      'IsTATSolnViewed': isTATExpl,
      'AnswerText': answerText,
      'Explanation': explanation,
      'ProductContentCodeAV': productContentCodeAV,
      'ProductContentCodeTAT': productContentCodeTAT,
      'StartTime': startTime,
      'EndTime': endTime,
      'IsSync': isSync,
      'mIsSkip': isSkip,
      'mIsSubmit': isSubmit,
      'AnswerOrderSeq': userAnswerOptionOrder,
      'ObjTestResultDetailsId': questionActivityID,
      'IsAnsweredCorrect': isAnswerCorrect,
      'AttemptedAnswer': attemptedAns,
      'QuestionDuration': questionDuration,
      'QuestionMarks': questionmarks,
      'QuestionMarksObtained': questionMarksObtained,
      'IsAVSolnViewed': isAVSolnViewed,
      'IsTextualSolnViewed': isTextualSolnViewed,
      'IsTATSolnViewed': isTATSolnViewed,
      'Instructions': instructions,
      'MatchA': matchA,
      'MatchB': matchB,
      'MatchC': matchC,
      'SectionName': sectionName,
      'PaperSectionID': sectionId,
      'SectionSequence': sectionSequence,
      'QuestionNo': questionNo,
      'PaperID': paperId,
      'QuestionID': questionId,
      'PaperQuestionID': paperQuestionId,
      'IsIntegerType': isFIBInteger,
      'MarkforReview': isMarkForReview,
      'OptionCount': optionCount,
      'ColumnACount': columnACount,
      'ColumnBCount': columnBCount,
      'ColumnCCount': columnCCount,
      'TestomaniaQuestionDetailsId': testomaniaQuestionDetailsId,
      'StudentTestomaniaPropertyId': studentTestomaniaPropertyId,
      'QuestionID': questionTagId,
      'MaxAnswerallow': maxAnswers,
      'HasOptionalQuestions': hasOptionalQuestion,
      'isEncrypted': isEncrypted,
    };
  }

  setFIBValue(HashMap<int, int> mHashMapFIBValues) {
    hashMapFIBValues = mHashMapFIBValues;
  }

  setMatchColumnValues(HashMap<int, List<String>>? mHashMapMatchColumnValues) {
    hashMapMatchColumnValues = mHashMapMatchColumnValues;
  }

  setMultipleSelectedOption(List<String>? mMultipleSelectedOption) {
    multipleSelectedOption = mMultipleSelectedOption;
  }

  setQuestionImageList(List<String>? mQuestionImageList) {
    questionImageList = mQuestionImageList;
  }

  setQuestionDuration(int? mQuestionDuration) {
    questionDuration = mQuestionDuration;
  }

  setUserSelectedOption(String? mUserSelectedOption) {
    userSelectedOption = userSelectedOption;
  }

  setIsSubmit(bool mIsSubmit) {
    isSubmit = mIsSubmit;
  }

  setExplanation(String? mExplanation) {
    explanation = mExplanation;
  }

  setOption1(String? mOption1) {
    option1 = mOption1;
  }

  setOption2(String? mOption2) {
    option2 = mOption2;
  }

  setOption3(String? mOption3) {
    option3 = mOption3;
  }

  setOption4(String? mOption4) {
    option4 = mOption4;
  }

  setOption5(String? mOption5) {
    option5 = mOption5;
  }

  setOption6(String? mOption6) {
    option6 = mOption6;
  }

  setQuestionText(String? mQuestionText) {
    questionText = mQuestionText;
  }

  setQuestionCode(String? mQuestionCode) {
    questionCode = mQuestionCode;
  }
}
