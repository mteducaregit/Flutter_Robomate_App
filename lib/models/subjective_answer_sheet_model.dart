import 'dart:typed_data';

class SubjectiveAnswerSheetModel {
  String? answerSheetId;
  String? subjPaperCorrectionSummaryId;
  String? subjAnswerSheetServerID;
  Uint8List? answerSheetImage;
  String? answerSheetImageName;
  String? correctionDetails;
  int? sheetSequenceNo;
  int? sheetSequenceName;
  String? createdOn;
  String? createdBy;
  String? modifiedOn;
  String? modifiedBy;
  int? isDeleted;
  String? testTypeCode;
  String? testCode;
  String? answerSheetImagePath;
  int? isSynced;

  SubjectiveAnswerSheetModel({
    this.answerSheetId,
    this.subjPaperCorrectionSummaryId,
    this.subjAnswerSheetServerID,
    this.answerSheetImage,
    this.answerSheetImageName,
    this.correctionDetails,
    this.sheetSequenceNo,
    this.sheetSequenceName,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.isDeleted,
    this.testTypeCode,
    this.testCode,
    this.answerSheetImagePath,
    this.isSynced,
  });

  SubjectiveAnswerSheetModel.fromJson(
      Map<String, dynamic> json, String columnName) {
    answerSheetId = columnName;
    subjPaperCorrectionSummaryId = json['subjPaperCorrectionSummaryId'];
    subjAnswerSheetServerID = json['subjAnswerSheetServerID'];
    answerSheetImage = json['answersheetImage'];
    answerSheetImageName = json['answersheetImageName'];
    correctionDetails = json['correctionDetails'];
    sheetSequenceNo = json['sheetSequenceNo'];
    sheetSequenceName = json['sheetSequenceName'];
    createdOn = json['createdOn'];
    createdBy = json['createdBy'];
    modifiedOn = json['modifiedOn'];
    modifiedBy = json['modifiedBy'];
    isDeleted = json['isDeleted'];
    testTypeCode = json['testTypeCode'];
    testCode = json['testCode'];
    answerSheetImagePath = json['answersheetImagePath'];
    isSynced = json['isSynced'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['answersheetId'] = this.answerSheetId;
    data['subjPaperCorrectionSummaryId'] = this.subjPaperCorrectionSummaryId;
    data['subjAnswerSheetServerID'] = this.subjAnswerSheetServerID;
    data['answersheetImage'] = this.answerSheetImage;
    data['answersheetImageName'] = this.answerSheetImageName;
    data['correctionDetails'] = this.correctionDetails;
    data['sheetSequenceNo'] = this.sheetSequenceNo;
    data['sheetSequenceName'] = this.sheetSequenceName;
    data['createdOn'] = this.createdOn;
    data['createdBy'] = this.createdBy;
    data['modifiedOn'] = this.modifiedOn;
    data['modifiedBy'] = this.modifiedBy;
    data['isDeleted'] = this.isDeleted;
    data['testTypeCode'] = this.testTypeCode;
    data['testCode'] = this.testCode;
    data['answersheetImagePath'] = this.answerSheetImagePath;
    data['isSynced'] = this.isSynced;
    return data;
  }

  setAnswerSheetId(String? mAnswerSheetId) {
    answerSheetId = mAnswerSheetId;
  }
}
