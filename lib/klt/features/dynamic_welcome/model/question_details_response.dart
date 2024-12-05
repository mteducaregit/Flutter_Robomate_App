/// qadd : [{"QuestionCode":"QS0220115","QuestionID":0,"PaperQuestionID":0,"Direction":"","QuestionText":"According to Aristotle, which one will fall at faster rate?","QuestionTypeCode":"QTY001","Options":{"OptionItems":[{"Id":"1","Value":"Heavier object"},{"Id":"2","Value":"Lighter object"},{"Id":"3","Value":"All will fall at same rate"},{"Id":"4","Value":"None of these"}]},"ColumnA":"","ColumnB":"","ColumnC":"","Answer":"1","Explanation":"According to Aristotle, heavier object will fall at faster rate.","CorrectMark":1.000,"IncorrectMark":0.000,"IsTextSolution":false,"IsAVSolution":false,"IsPPTSolution":false,"PaperSectionID":0,"SectionSequence":0,"QuestionNo":0,"PaperID":0,"IsIntegerType":false},{"QuestionCode":"QS0220116","QuestionID":0,"PaperQuestionID":0,"Direction":"","QuestionText":"According to whom, speed keeps on increasing during free fall?","QuestionTypeCode":"QTY001","Options":{"OptionItems":[{"Id":"1","Value":"Aristotle"},{"Id":"2","Value":"Galileo"},{"Id":"3","Value":"Both of them"},{"Id":"4","Value":"None of these"}]},"ColumnA":"","ColumnB":"","ColumnC":"","Answer":"2","Explanation":"According to Galileo,&nbsp; speed keeps on&nbsp; increasing during free fall","CorrectMark":1.000,"IncorrectMark":0.000,"IsTextSolution":false,"IsAVSolution":false,"IsPPTSolution":false,"PaperSectionID":0,"SectionSequence":0,"QuestionNo":0,"PaperID":0,"IsIntegerType":false},{"QuestionCode":"QS0220117","QuestionID":0,"PaperQuestionID":0,"Direction":"","QuestionText":"In a free fall, an object cover x&nbsp;distance in its first &lsquo;t&rsquo; seconds and &lsquo;y&rsquo; in next &lsquo;t&rsquo; seconds.<br />\nWhat&nbsp;is correct relation?","QuestionTypeCode":"QTY001","Options":{"OptionItems":[{"Id":"1","Value":"x&nbsp;= 3y"},{"Id":"2","Value":"y&nbsp;= 5x"},{"Id":"3","Value":"y = 3x"},{"Id":"4","Value":"None of these"}]},"ColumnA":"","ColumnB":"","ColumnC":"","Answer":"3","Explanation":"Distance&nbsp; travelled by a freely falling body in fixed interval of time, is in the ratio of odd numbers<br />\nHence&nbsp; y = 3x","CorrectMark":1.000,"IncorrectMark":0.000,"IsTextSolution":false,"IsAVSolution":false,"IsPPTSolution":false,"PaperSectionID":0,"SectionSequence":0,"QuestionNo":0,"PaperID":0,"IsIntegerType":false},{"QuestionCode":"QS0220118","QuestionID":0,"PaperQuestionID":0,"Direction":"","QuestionText":"An object droped from a height cover how much distance in 2 seconds?","QuestionTypeCode":"QTY001","Options":{"OptionItems":[{"Id":"1","Value":"10 m"},{"Id":"2","Value":"20 m"},{"Id":"3","Value":"30 m"},{"Id":"4","Value":"40 m"}]},"ColumnA":"","ColumnB":"","ColumnC":"","Answer":"2","Explanation":"x = 5t<strong><sup>2</sup></strong><br />\nx = 5(2)<strong><sup>2</sup></strong><br />\nx = 20m","CorrectMark":1.000,"IncorrectMark":0.000,"IsTextSolution":false,"IsAVSolution":false,"IsPPTSolution":false,"PaperSectionID":0,"SectionSequence":0,"QuestionNo":0,"PaperID":0,"IsIntegerType":false},{"QuestionCode":"QS0220119","QuestionID":0,"PaperQuestionID":0,"Direction":"","QuestionText":"An&nbsp;object cover&nbsp;100 m in 10 min, what will be its average speed?","QuestionTypeCode":"QTY001","Options":{"OptionItems":[{"Id":"1","Value":"10 m/s"},{"Id":"2","Value":"100 m/s"},{"Id":"3","Value":"10 m/min"},{"Id":"4","Value":"None of these"}]},"ColumnA":"","ColumnB":"","ColumnC":"","Answer":"3","Explanation":"Average Speed = $$\\left [ \\frac{\\text{Total Distance}}{\\text{Total time}} \\right ]=\\left [ \\frac{100}{10} \\right ]$$= 10 m/min","CorrectMark":1.000,"IncorrectMark":0.000,"IsTextSolution":false,"IsAVSolution":false,"IsPPTSolution":false,"PaperSectionID":0,"SectionSequence":0,"QuestionNo":0,"PaperID":0,"IsIntegerType":false}]
/// qimgadd : []
/// ludt : "2024-05-20 00:11:56"

class QuestionDetailsResponse {
  QuestionDetailsResponse({
      this.qadd, 
      this.qimgadd, 
      this.ludt,});

  QuestionDetailsResponse.fromJson(dynamic json) {
    if (json['qadd'] != null) {
      qadd = [];
      json['qadd'].forEach((v) {
        qadd?.add(Qadd.fromJson(v));
      });
    }
    if (json['qimgadd'] != null) {
      qimgadd = [];
      json['qimgadd'].forEach((v) {
        qimgadd?.add(v);
      });
    }
    ludt = json['ludt'];
  }
  List<Qadd>? qadd;
  List<dynamic>? qimgadd;
  String? ludt;
QuestionDetailsResponse copyWith({  List<Qadd>? qadd,
  List<dynamic>? qimgadd,
  String? ludt,
}) => QuestionDetailsResponse(  qadd: qadd ?? this.qadd,
  qimgadd: qimgadd ?? this.qimgadd,
  ludt: ludt ?? this.ludt,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (qadd != null) {
      map['qadd'] = qadd?.map((v) => v.toJson()).toList();
    }
    if (qimgadd != null) {
      map['qimgadd'] = qimgadd?.map((v) => v.toJson()).toList();
    }
    map['ludt'] = ludt;
    return map;
  }

}

/// QuestionCode : "QS0220115"
/// QuestionID : 0
/// PaperQuestionID : 0
/// Direction : ""
/// QuestionText : "According to Aristotle, which one will fall at faster rate?"
/// QuestionTypeCode : "QTY001"
/// Options : {"OptionItems":[{"Id":"1","Value":"Heavier object"},{"Id":"2","Value":"Lighter object"},{"Id":"3","Value":"All will fall at same rate"},{"Id":"4","Value":"None of these"}]}
/// ColumnA : ""
/// ColumnB : ""
/// ColumnC : ""
/// Answer : "1"
/// Explanation : "According to Aristotle, heavier object will fall at faster rate."
/// CorrectMark : 1.000
/// IncorrectMark : 0.000
/// IsTextSolution : false
/// IsAVSolution : false
/// IsPPTSolution : false
/// PaperSectionID : 0
/// SectionSequence : 0
/// QuestionNo : 0
/// PaperID : 0
/// IsIntegerType : false

class Qadd {
  Qadd({
      this.questionCode, 
      this.questionID, 
      this.paperQuestionID, 
      this.direction, 
      this.questionText, 
      this.questionTypeCode, 
      this.options, 
      this.columnA, 
      this.columnB, 
      this.columnC, 
      this.answer, 
      this.explanation, 
      this.correctMark, 
      this.incorrectMark, 
      this.isTextSolution, 
      this.isAVSolution, 
      this.isPPTSolution, 
      this.paperSectionID, 
      this.sectionSequence, 
      this.questionNo, 
      this.paperID, 
      this.isIntegerType,});

  Qadd.fromJson(dynamic json) {
    questionCode = json['QuestionCode'];
    questionID = json['QuestionID'];
    paperQuestionID = json['PaperQuestionID'];
    direction = json['Direction'];
    questionText = json['QuestionText'];
    questionTypeCode = json['QuestionTypeCode'];
    options = json['Options'] != null ? QuestionOptions.fromJson(json['Options']) : null;
    columnA = json['ColumnA'];
    columnB = json['ColumnB'];
    columnC = json['ColumnC'];
    answer = json['Answer'];
    explanation = json['Explanation'];
    correctMark = json['CorrectMark'];
    incorrectMark = json['IncorrectMark'];
    isTextSolution = json['IsTextSolution'];
    isAVSolution = json['IsAVSolution'];
    isPPTSolution = json['IsPPTSolution'];
    paperSectionID = json['PaperSectionID'];
    sectionSequence = json['SectionSequence'];
    questionNo = json['QuestionNo'];
    paperID = json['PaperID'];
    isIntegerType = json['IsIntegerType'];
  }
  String? questionCode;
  num? questionID;
  num? paperQuestionID;
  String? direction;
  String? questionText;
  String? questionTypeCode;
  QuestionOptions? options;
  String? columnA;
  String? columnB;
  String? columnC;
  String? answer;
  String? explanation;
  num? correctMark;
  num? incorrectMark;
  bool? isTextSolution;
  bool? isAVSolution;
  bool? isPPTSolution;
  num? paperSectionID;
  num? sectionSequence;
  num? questionNo;
  num? paperID;
  bool? isIntegerType;

Qadd copyWith({  String? questionCode,
  num? questionID,
  num? paperQuestionID,
  String? direction,
  String? questionText,
  String? questionTypeCode,
  QuestionOptions? options,
  String? columnA,
  String? columnB,
  String? columnC,
  String? answer,
  String? explanation,
  num? correctMark,
  num? incorrectMark,
  bool? isTextSolution,
  bool? isAVSolution,
  bool? isPPTSolution,
  num? paperSectionID,
  num? sectionSequence,
  num? questionNo,
  num? paperID,
  bool? isIntegerType,
}) => Qadd(  questionCode: questionCode ?? this.questionCode,
  questionID: questionID ?? this.questionID,
  paperQuestionID: paperQuestionID ?? this.paperQuestionID,
  direction: direction ?? this.direction,
  questionText: questionText ?? this.questionText,
  questionTypeCode: questionTypeCode ?? this.questionTypeCode,
  options: options ?? this.options,
  columnA: columnA ?? this.columnA,
  columnB: columnB ?? this.columnB,
  columnC: columnC ?? this.columnC,
  answer: answer ?? this.answer,
  explanation: explanation ?? this.explanation,
  correctMark: correctMark ?? this.correctMark,
  incorrectMark: incorrectMark ?? this.incorrectMark,
  isTextSolution: isTextSolution ?? this.isTextSolution,
  isAVSolution: isAVSolution ?? this.isAVSolution,
  isPPTSolution: isPPTSolution ?? this.isPPTSolution,
  paperSectionID: paperSectionID ?? this.paperSectionID,
  sectionSequence: sectionSequence ?? this.sectionSequence,
  questionNo: questionNo ?? this.questionNo,
  paperID: paperID ?? this.paperID,
  isIntegerType: isIntegerType ?? this.isIntegerType,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['QuestionCode'] = questionCode;
    map['QuestionID'] = questionID;
    map['PaperQuestionID'] = paperQuestionID;
    map['Direction'] = direction;
    map['QuestionText'] = questionText;
    map['QuestionTypeCode'] = questionTypeCode;
    if (options != null) {
      map['Options'] = options?.toJson();
    }
    map['ColumnA'] = columnA;
    map['ColumnB'] = columnB;
    map['ColumnC'] = columnC;
    map['Answer'] = answer;
    map['Explanation'] = explanation;
    map['CorrectMark'] = correctMark;
    map['IncorrectMark'] = incorrectMark;
    map['IsTextSolution'] = isTextSolution;
    map['IsAVSolution'] = isAVSolution;
    map['IsPPTSolution'] = isPPTSolution;
    map['PaperSectionID'] = paperSectionID;
    map['SectionSequence'] = sectionSequence;
    map['QuestionNo'] = questionNo;
    map['PaperID'] = paperID;
    map['IsIntegerType'] = isIntegerType;
    return map;
  }

}

/// OptionItems : [{"Id":"1","Value":"Heavier object"},{"Id":"2","Value":"Lighter object"},{"Id":"3","Value":"All will fall at same rate"},{"Id":"4","Value":"None of these"}]

class QuestionOptions {
  QuestionOptions({
      this.optionItems,});

  QuestionOptions.fromJson(dynamic json) {
    if (json['OptionItems'] != null) {
      optionItems = [];
      json['OptionItems'].forEach((v) {
        optionItems?.add(OptionItems.fromJson(v));
      });
    }
  }
  List<OptionItems>? optionItems;
QuestionOptions copyWith({  List<OptionItems>? optionItems,
}) => QuestionOptions(  optionItems: optionItems ?? this.optionItems,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (optionItems != null) {
      map['OptionItems'] = optionItems?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// Id : "1"
/// Value : "Heavier object"

class OptionItems {
  OptionItems({
      this.id, 
      this.value,});

  OptionItems.fromJson(dynamic json) {
    id = json['Id'];
    value = json['Value'];
  }
  String? id;
  String? value;
OptionItems copyWith({  String? id,
  String? value,
}) => OptionItems(  id: id ?? this.id,
  value: value ?? this.value,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['Id'] = id;
    map['Value'] = value;
    return map;
  }

}