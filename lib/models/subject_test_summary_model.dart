import 'package:robomate/models/subjective_answer_sheet_model.dart';

class SubjectiveTestSummaryModel {
  String? subjPaperCorrectionSummaryId;
  String? answersheetId;
  String? testCode;
  String? testTypeCode;
  String? studentUserCode;
  String? centerCode;
  String? batchCode;
  String? productCode;
  String? productContentCode;
  String? submissionDate;
  String? correctionStatus;
  String? totalPaperMark;
  String? totalMarksScored;
  String? correctBy;
  String? correctionDate;
  String? createdOn;
  String? createdBy;
  String? modifiedOn;
  String? modifiedBy;
  int? isDeleted;
  int? isSynced;
  String? productContentName;
  List<SubjectiveAnswerSheetModel>? answersheetList;

  SubjectiveTestSummaryModel({
    this.subjPaperCorrectionSummaryId,
    this.answersheetId,
    this.testCode,
    this.testTypeCode,
    this.studentUserCode,
    this.centerCode,
    this.batchCode,
    this.productCode,
    this.productContentCode,
    this.submissionDate,
    this.correctionStatus,
    this.totalPaperMark,
    this.totalMarksScored,
    this.correctBy,
    this.correctionDate,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.isDeleted,
    this.isSynced,
    this.productContentName,
    this.answersheetList,
  });

  factory SubjectiveTestSummaryModel.fromJson(
      Map<String, dynamic> json, String columnName) {
    return SubjectiveTestSummaryModel(
      subjPaperCorrectionSummaryId: json['SubjPaperCorrectionSummaryId'],
      answersheetId: json['AnswersheetId'],
      testCode: json['TestCode'],
      testTypeCode: json['TestTypeCode'],
      studentUserCode: json['StudentUserCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      productCode: json['ProductCode'],
      productContentCode: json['ProductContentCode'],
      submissionDate: json['SubmissionDate'],
      correctionStatus: json['uploadcompleted'],
      totalPaperMark: json['TotalPaperMark'],
      totalMarksScored: json['TotalMarksScored'],
      correctBy: json['CorrectBy'],
      correctionDate: json['CorrectionStartup'],
      createdOn: json['CreatedOn'],
      createdBy: json['CreatedBy'],
      modifiedOn: json['ModifiedOn'],
      modifiedBy: json['ModifiedBy'],
      isDeleted: json['IsDeleted'],
      isSynced: json['IsSynced'],
      productContentName: json['ProductContantName'],
      answersheetList: (json['AnswersheetList'] as List<dynamic>)
          ?.map((e) => SubjectiveAnswerSheetModel.fromJson(e, columnName))
          ?.toList(),
    );
  }
  factory SubjectiveTestSummaryModel.fromMap(
      Map<String, dynamic> json) {
    return SubjectiveTestSummaryModel(
      subjPaperCorrectionSummaryId: json['SubjPaperCorrectionSummaryId'],
      answersheetId: json['AnswersheetId'],
      testCode: json['TestCode'],
      testTypeCode: json['TestTypeCode'],
      studentUserCode: json['StudentUserCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      productCode: json['ProductCode'],
      productContentCode: json['ProductContentCode'],
      submissionDate: json['SubmissionDate'],
      correctionStatus: json['uploadcompleted'],
      totalPaperMark: json['TotalPaperMark'],
      totalMarksScored: json['TotalMarksScored'],
      correctBy: json['CorrectBy'],
      correctionDate: json['CorrectionStartup'],
      createdOn: json['CreatedOn'],
      createdBy: json['CreatedBy'],
      modifiedOn: json['ModifiedOn'],
      modifiedBy: json['ModifiedBy'],
      isDeleted: json['IsDeleted'],
      isSynced: json['IsSynced'],
      productContentName: json['ProductContantName'],
    );
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['SubjPaperCorrectionSummaryId'] = this.subjPaperCorrectionSummaryId;
    data['AnswersheetId'] = this.answersheetId;
    data['TestCode'] = this.testCode;
    data['TestTypeCode'] = this.testTypeCode;
    data['StudentUserCode'] = this.studentUserCode;
    data['CenterCode'] = this.centerCode;
    data['BatchCode'] = this.batchCode;
    data['ProductCode'] = this.productCode;
    data['ProductContentCode'] = this.productContentCode;
    data['SubmissionDate'] = this.submissionDate;
    data['CorrectionStatus'] = this.correctionStatus;
    data['TotalPaperMark'] = this.totalPaperMark;
    data['TotalMarksScored'] = this.totalMarksScored;
    data['CorrectBy'] = this.correctBy;
    data['CorrectionDate'] = this.correctionDate;
    data['CreatedOn'] = this.createdOn;
    data['CreatedBy'] = this.createdBy;
    data['ModifiedOn'] = this.modifiedOn;
    data['ModifiedBy'] = this.modifiedBy;
    data['IsDeleted'] = this.isDeleted;
    data['IsSynced'] = this.isSynced;
    data['ProductContantName'] = this.productContentName;
    if (this.answersheetList != null) {
      data['AnswersheetList'] =
          this.answersheetList!.map((e) => e.toJson()).toList();
    }
    return data;
  }

  setProductContentName(String? mProductContentName) {
    productContentName = mProductContentName;
  }
}
