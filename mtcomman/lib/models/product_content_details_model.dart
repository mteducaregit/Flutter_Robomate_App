import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/VNoteModel.dart';


class ProductContentDetailModel {
  int? videoDownloadStatus;
  double? videoPlayedResumePosition;
  double? videoPlayedResumeWindow;
  bool? isRevisionAdded;
  bool? isAvChanged;
  bool? isQuestionUpdated;
  int? testAttemptCount;

  String? productContentCode;
  String? productContentName;
  String? productContentDisplayName;
  String? productContentDescription;
  String? productCode;
  String? productName;
  String? versionId;
  String? productContentFileUrl;
  String? contentLocationCode;
  String? contentLocationName;
  String? courseCode;
  String? courseName;
  String? subjectCode;
  String? chapterCode;
  String? topicCode;
  String? subTopicCode;
  String? moduleCode;
  String? lpcc;
  String? contentTypeCode;
  String? contentTypeName;
  String? isAssessment;
  String? testCode;
  String? testCategoryCode;
  String? testCategoryName;
  String? dimension1;
  String? dimension1Unit;
  String? dimension1Value;
  String? dimension2;
  String? dimension2Unit;
  String? dimension2Value;
  String? dimension3;
  String? dimension3Unit;
  String? dimension3Value;
  String? dimension4;
  String? dimension4Unit;
  String? dimension4Value;
  String? dimension5;
  String? dimension5Unit;
  String? dimension5Value;
  String? contentStatus;
  String? solutionStatus;
  String? isStantdardTest;
  String? isDeleted;
  String? paperTotalMarks;
  String? contentAccessCount;
  String? totalRating;
  String? myRating;
  String? isTextSolution;
  String? isAvSolution;
  String? questionPaperCode;

  List<VNotesModel>? vNoteList=[];

  ProductContentDetailModel({
    this.productContentCode,
    this.productContentName,
    this.productContentDisplayName,
    this.productContentDescription,
    this.productCode,
    this.productName,
    this.versionId,
    this.productContentFileUrl,
    this.contentLocationCode,
    this.contentLocationName,
    this.courseCode,
    this.courseName,
    this.subjectCode,
    this.chapterCode,
    this.topicCode,
    this.subTopicCode,
    this.moduleCode,
    this.lpcc,
    this.contentTypeCode,
    this.contentTypeName,
    this.isAssessment,
    this.testCode,
    this.testCategoryCode,
    this.testCategoryName,
    this.dimension1,
    this.dimension1Unit,
    this.dimension1Value,
    this.dimension2,
    this.dimension2Unit,
    this.dimension2Value,
    this.dimension3,
    this.dimension3Unit,
    this.dimension3Value,
    this.dimension4,
    this.dimension4Unit,
    this.dimension4Value,
    this.dimension5,
    this.dimension5Unit,
    this.dimension5Value,
    this.contentStatus,
    this.solutionStatus,
    this.isStantdardTest,
    this.testAttemptCount,
    this.paperTotalMarks,
    this.contentAccessCount,
    this.isDeleted,
    this.isQuestionUpdated,
    this.isAvChanged,
    this.videoDownloadStatus,
    this.videoPlayedResumePosition,
    this.isRevisionAdded,
    this.totalRating,
    this.myRating,
    this.isTextSolution,
    this.isAvSolution,
    this.questionPaperCode,
  });

  ProductContentDetailModel.fromDb(Map<String, dynamic> json) {
    AppLogger.debug(tag: "linn.fromDb.content", message: json['TestAttemptedCount']);

    productContentCode = json['ProductContentCode'];
    productContentName = json['ProductContentName'];
    productContentDisplayName =json.containsKey("ModuleDisplayName")
        ? json["ModuleDisplayName"]
        : json["ProductContentDisplayName"];
    productContentDescription = json['ProductContentDescription'];
    courseCode = json['CourseCode'];
    subjectCode = json['SubjectCode'];
    chapterCode = json['ChapterCode'];
    topicCode = json['TopicCode'];
    subTopicCode = json['SubTopicCode'];
    moduleCode = json['ModuleCode'];
    contentLocationCode = json['ContentLocationCode'];
    contentLocationName = json['ContentLocationName'];
    contentTypeCode = json['ContentTypeCode'];
    contentTypeName = json['ContentTypeName'];
    productContentFileUrl =json.containsKey('productContentFileUrl') ?json['productContentFileUrl']:json['ProductContentFileUrl'];
    testCode = json['TestCode'];
    dimension1 = json["Dimension1"];
    dimension1Unit = json["Dimension1Unit"];
    dimension1Value = json["Dimension1Value"];
    dimension2 = json["Dimension2"];
    dimension2Unit = json["Dimension2Unit"];
    dimension2Value = json["Dimension2Value"];
    dimension3 = json["Dimension3"];
    dimension3Unit = json["Dimension3Unit"];
    dimension3Value = json["Dimension3Value"];
    dimension4 = json["Dimension4"];
    dimension4Unit = json["Dimension4Unit"];
    dimension4Value = json["Dimension4Value"];
    dimension5 = json["Dimension5"];
    dimension5Unit = json["Dimension5Unit"];
    dimension5Value = json["Dimension5Value"];
    productCode = json['ProductCode'];
    productName = json['ProductCode'];
    testCategoryName = json['TestCategoryName'];
    paperTotalMarks = json['PaperTotalMarks'].toString();
    testAttemptCount = json['TestAttemptedCount'];
    isAssessment = json['IsAssessment'].toString();
    contentStatus = json.containsKey("TestStatus")
        ? json["TestStatus"].toString()
        : json["ContentStatus"];
    solutionStatus = json['SolutionStatus'].toString();

    // isStantdardTest = json['IsStantdardTest'].toString(); //todo
    // isDeleted = json['IsDeleted'].toString(); //todo
    // totalRating = json['ProductContentTotalRating']; // todo
    isAvChanged =json.containsKey('ProductContentAVChanged')? json['ProductContentAVChanged'] == 1?true:false:false; //todo
    // videoDownloadStatus = json['ProductContentDownloadState']; //todo
    // videoPlayedResumePosition = json['ProductContentVidPlayResumePos']; // todo
    // videoPlayedResumeWindow = json['ProductContentVidPlayResumeWindow']; // todo
  }

  ProductContentDetailModel.fromJson(Map<String, dynamic> json) {
    productContentCode =json.containsKey("pcc")? json["pcc"] :json["ProductContentCode"];
    productContentName = json.containsKey("pcn")? json["pcn"] :json["ProductContentName"];
    productContentDisplayName = json.containsKey("pcdn")? json["pcdn"] : json["ProductContentDisplayName"];
    productContentDescription =  json.containsKey("pcdesc")? json["pcdesc"] :json["ProductContentDescription"];
    productCode = json["ProductCode"];
    productName = json["ProductName"];
    versionId = json["VersionId"];
    productContentFileUrl =json.containsKey('productContentFileUrl') ?json['productContentFileUrl']:json['ProductContentFileUrl'];
    contentLocationCode =json.containsKey("clocc")? json["clocc"] : json["ContentLocationCode"];
    contentLocationName =json.containsKey("clocn")? json["clocn"] : json["ContentLocationName"];
    courseCode = json.containsKey("clocn")? json["clocn"] :json["CourseCode"];
    courseName =json.containsKey("con")? json["con"] : json["CourseName"];
    subjectCode =json.containsKey("subjc")? json["subjc"] : json["SubjectCode"];
    chapterCode = json.containsKey("chpc")? json["chpc"] :json["ChapterCode"];
    topicCode =json.containsKey("tpcc")? json["tpcc"] : json["TopicCode"];
    subTopicCode =json.containsKey("stpc")? json["stpc"] : json["SubTopicCode"];
    moduleCode =json.containsKey("mdlc")? json["mdlc"] : json["ModuleCode"];
    lpcc = json["lpcc"];
    contentTypeCode =json.containsKey("ctypec")? json["ctypec"] : json["ContentTypeCode"];
    contentTypeName = json.containsKey("ctypen")? json["ctypen"] : json["ContentTypeName"];
    isAssessment = json.containsKey("isass")? json["isass"] : json["IsAssessment"];
    testCode =json.containsKey("tstmc")? json["tstmc"] : json["TestCode"];
    testCategoryCode =json.containsKey("tstcc")? json["tstcc"] : json["TestCategoryCode"];
    testCategoryName = json.containsKey("tstcn")? json["tstcn"] : json["TestCategoryName"];
    dimension1 = json.containsKey("dim1")? json["dim1"] : json["Dimension1"];
    dimension1Unit =json.containsKey("dim1unit")? json["dim1unit"] :  json["Dimension1Unit"];
    dimension1Value = json.containsKey("dim1val")? json["dim1val"] :  json["Dimension1Value"];
    dimension2 = json.containsKey("dim2")? json["dim2"] :json["Dimension2"];
    dimension2Unit =json.containsKey("dim2unit")? json["dim2unit"] : json["Dimension2Unit"];
    dimension2Value =json.containsKey("dim2val")? json["dim2val"] : json["Dimension2Value"];
    dimension3 = json.containsKey("dim3")? json["dim3"] :json["Dimension3"];
    dimension3Unit = json.containsKey("dim3unit")? json["dim3unit"] :json["Dimension3Unit"];
    dimension3Value = json.containsKey("dim3val")? json["dim3val"] : json["Dimension3Value"];
    dimension4 =json.containsKey("dim4")? json["dim4"] : json["Dimension4"];
    dimension4Unit =json.containsKey("dim4unit")? json["dim4unit"] : json["Dimension4Unit"];
    dimension4Value = json.containsKey("dim4val")? json["dim4val"] : json["Dimension4Value"];
    dimension5 = json.containsKey("dim5")? json["dim5"] : json["Dimension5"];
    dimension5Unit =json.containsKey("dim5unit")? json["dim5unit"] : json["Dimension5Unit"];
    dimension5Value =json.containsKey("dim5val")? json["dim5val"] : json["Dimension5Value"];
    contentStatus = json.containsKey("cstat")? json["cstat"] : json["ContentStatus"];
    solutionStatus =json.containsKey("solstat")? json["solstat"] :  json["SolutionStatus"];
    isStantdardTest = json.containsKey("isstdtst")? json["isstdtst"] : json["IsStantdardTest"];
    testAttemptCount = json["TestAttemptedCount"];
    paperTotalMarks = json["PaperTotalMarks"];
    contentAccessCount = json["ContentAccessCount"];
    isDeleted =  json.containsKey("isdel")? json["isdel"] : json["IsDeleted"];
    myRating=json["Rating"];
    isQuestionUpdated = json["TestUpdateStatus"] == "1" ? true : false;
    isAvChanged = json["IsAvChanged"] == 1 ? true : false;
    videoDownloadStatus = json["ProductContentDownloadState"];
    videoPlayedResumePosition = json["ProductContentVidPlayResumePos"];
    videoPlayedResumeWindow = json["ProductContentVidPlayResumeWindow"];
    isRevisionAdded = json["isRevisionAdded"] == "1" ? true : false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["pcc"] = productContentCode;
    data["pcn"] = productContentName;
    data["pcdn"] = productContentDisplayName;
    data["pcdesc"] = productContentDescription;
    data["phc"] = productCode;
    data["phn"] = productName;
    data["verid"] = versionId;
    data["pcfileurl"] = productContentFileUrl;
    data["clocc"] = contentLocationCode;
    data["clocn"] = contentLocationName;
    data["coc"] = courseCode;
    data["con"] = courseName;
    data["subjc"] = subjectCode;
    data["chpc"] = chapterCode;
    data["tpcc"] = topicCode;
    data["stpc"] = subTopicCode;
    data["mdlc"] = moduleCode;
    data["lpcc"] = lpcc;
    data["ctypec"] = contentTypeCode;
    data["ctypen"] = contentTypeName;
    data["isass"] = isAssessment;
    data["tstmc"] = testCode;
    data["tstcc"] = testCategoryCode;
    data["tstcn"] = testCategoryName;
    data["dim1"] = dimension1;
    data["dim1unit"] = dimension1Unit;
    data["dim1val"] = dimension1Value;
    data["dim2"] = dimension2;
    data["dim2unit"] = dimension2Unit;
    data["dim2val"] = dimension2Value;
    data["dim3"] = dimension3;
    data["dim3unit"] = dimension3Unit;
    data["dim3val"] = dimension3Value;
    data["dim4"] = dimension4;
    data["dim4unit"] = dimension4Unit;
    data["dim4val"] = dimension4Value;
    data["dim5"] = dimension5;
    data["dim5unit"] = dimension5Unit;
    data["dim5val"] = dimension5Value;
    data["contst"] = contentStatus;
    data["solst"] = solutionStatus;
    data["isstdt"] = isStantdardTest;
    data["TestAttemptedCount"] = testAttemptCount;
    data["PaperTotalMarks"] = paperTotalMarks;
    data["contentAccessCount"] = contentAccessCount;
    data["isdel"] = isDeleted;
    data["TestUpdateStatus"] = isQuestionUpdated;
    data["isavchanged"] = isAvChanged;
    data["Rating"]=myRating ;
    return data;
  }

  ProductContentDetailModel.fromMap(Map<String, dynamic> json) {
    productContentCode = json["ProductContentCode"];
    productContentName = json["ProductContentName"];
    productContentDisplayName = json.containsKey("ModuleDisplayName")
        ? json["ModuleDisplayName"]
        : json["ProductContentDisplayName"];
    productContentDescription = json["ProductContentDescription"];
    productCode = json["ProductCode"];
    productName = json["ProductName"];
    versionId = json["VersionId"];
    productContentFileUrl =json.containsKey('productContentFileUrl') ?json['productContentFileUrl']:json['ProductContentFileUrl'];
    contentLocationCode = json["ContentLocationCode"];
    contentLocationName = json["ContentLocationName"];
    courseCode = json["CourseCode"];
    courseName = json["CourseName"];
    subjectCode = json["SubjectCode"];
    chapterCode = json["ChapterCode"];
    topicCode = json["TopicCode"];
    subTopicCode = json["SubTopicCode"];
    moduleCode = json["ModuleCode"];
    lpcc = json["lpcc"];
    contentTypeCode = json["ContentTypeCode"];
    contentTypeName = json["ContentTypeName"];
    isAssessment = json["IsAssessment"];
    testCode = json["TestCode"];
    testCategoryCode = json["TestCategoryCode"];
    testCategoryName = json["TestCategoryName"];
    dimension1 = json["Dimension1"];
    dimension1Unit = json["Dimension1Unit"];
    dimension1Value = json["Dimension1Value"];
    dimension2 = json["Dimension2"];
    dimension2Unit = json["Dimension2Unit"];
    dimension2Value = json["Dimension2Value"];
    dimension3 = json["Dimension3"];
    dimension3Unit = json["Dimension3Unit"];
    dimension3Value = json["Dimension3Value"];
    dimension4 = json["Dimension4"];
    dimension4Unit = json["Dimension4Unit"];
    dimension4Value = json["Dimension4Value"];
    dimension5 = json["Dimension5"];
    dimension5Unit = json["Dimension5Unit"];
    dimension5Value = json["Dimension5Value"];
    contentStatus = json.containsKey("TestStatus")
        ? json["TestStatus"]
        : json["ContentStatus"];
    solutionStatus = json["SolutionStatus"];
    isStantdardTest = json["IsStantdardTest"];
    isDeleted = json["IsDeleted"];
    testAttemptCount = json["TestAttemptedCount"];
    paperTotalMarks = json["PaperTotalMarks"];
    contentAccessCount = json["ContentAccessCount"].toString();
    isQuestionUpdated =
    ( json["TestUpdateStatus"] == 1)
        ? true
        : false;
    isAvChanged = json["IsAvChanged"];
    totalRating= json["ProductContentTotalRating"];
    myRating=json["Rating"];
    isTextSolution = json["IsTextSolution"];
    isAvSolution = json["IsAVSolution"];
    questionPaperCode= json["PaperQuestionCode"];
  }

  Map<String, dynamic> toMap() {
    return {
      "ProductContentCode": productContentCode,
      "ProductContentName": productContentName,
      "ModuleDisplayName": productContentDisplayName,
      "ProductContentDescription": productContentDescription,
      "ProductCode": productCode,
      "ProductName": productName,
      "VersionId": versionId,
      "productContentFileUrl": productContentFileUrl,
      "ContentLocationCode": contentLocationCode,
      "ContentLocationName": contentLocationName,
      "CourseCode": courseCode,
      "CourseName": courseName,
      "SubjectCode": subjectCode,
      "ChapterCode": chapterCode,
      "TopicCode": topicCode,
      "SubTopicCode": subTopicCode,
      "ModuleCode": moduleCode,
      "lpcc": lpcc,
      "ContentTypeCode": contentTypeCode,
      "ContentTypeName": contentTypeName,
      "IsAssessment": isAssessment,
      "TestCode": testCode,
      "TestCategoryCode": testCategoryCode,
      "TestCategoryName": testCategoryName,
      "Dimension1": dimension1,
      "Dimension1Unit": dimension1Unit,
      "Dimension1Value": dimension1Value,
      "Dimension2": dimension2,
      "Dimension2Unit": dimension2Unit,
      "Dimension2Value": dimension2Value,
      "Dimension3": dimension3,
      "Dimension3Unit": dimension3Unit,
      "Dimension3Value": dimension3Value,
      "Dimension4": dimension4,
      "Dimension4Unit": dimension4Unit,
      "Dimension4Value": dimension4Value,
      "Dimension5": dimension5,
      "Dimension5Unit": dimension5Unit,
      "Dimension5Value": dimension5Value,
      "ContentStatus": contentStatus,
      "SolutionStatus": solutionStatus,
      "IsStantdardTest": isStantdardTest,
      "IsDeleted": isDeleted == "true" ? '1' : '0',
      "TestAttemptedCount": testAttemptCount,
      "PaperTotalMarks": paperTotalMarks,
      "ContentAccessCount": contentAccessCount,
      "TestUpdateStatus": isQuestionUpdated == true ? 1 : 0,
      "IsAvChanged": isAvChanged == true ? 1 : 0,
      "ProductContentTotalRating": totalRating,
      "IsTextSolution": isTextSolution,
      "IsAVSolution": isAvSolution,
      "PaperQuestionCode": questionPaperCode,
        "Rating":myRating
    };
  }
  Map<String, dynamic> toCSInsertMap() {
    return {
      "ProductContentCode": productContentCode,
      "ProductContentName": productContentName,
      "ProductContentDisplayName": productContentDisplayName,
      "ProductContentDescription": productContentDescription,
      "ModuleNo": productContentDescription,
      "ProductCode": productCode,
      "ProductName": productName,
      "ProductContentFileUrl": productContentFileUrl,
      "ContentLocationCode": contentLocationCode,
      "ContentLocationName": contentLocationName,
      "CourseCode": courseCode,
      "SubjectCode": subjectCode,
      "ChapterCode": chapterCode,
      "TopicCode": topicCode,
      "SubTopicCode": subTopicCode,
      "ModuleCode": moduleCode,
      "LessonPlanCode": lpcc,
      "ContentTypeCode": contentTypeCode,
      "ContentTypeName": contentTypeName,
      "IsAssessment": isAssessment,
      "TestCode": testCode,
      "TestCategoryName": testCategoryName,
      "Dimension1": dimension1,
      "Dimension1Unit": dimension1Unit,
      "Dimension1Value": dimension1Value,
      "Dimension2": dimension2,
      "Dimension2Unit": dimension2Unit,
      "Dimension2Value": dimension2Value,
      "Dimension3": dimension3,
      "Dimension3Unit": dimension3Unit,
      "Dimension3Value": dimension3Value,
      "Dimension4": dimension4,
      "Dimension4Unit": dimension4Unit,
      "Dimension4Value": dimension4Value,
      "Dimension5": dimension5,
      "Dimension5Unit": dimension5Unit,
      "Dimension5Value": dimension5Value,
      "IsStantdardTest": isStantdardTest,
      "IsDeleted": isDeleted == "true" ? '1' : '0',
      "ProductContentAVChanged": isAvChanged == true ? 1 : 0,
    };
  }
}
/*class ProductContentDetailModel {
  String? productContentCode;
  String? productContentName;
  String? productContentDisplayName;
  String? productContentDescription;
  String? productCode;
  String? productName;
  String? versionId;
  String? productContentFileUrl;
  String? contentLocationCode;
  String? contentLocationName;
  String? courseCode;
  String? courseName;
  String? subjectCode;
  String? chapterCode;
  String? topicCode;
  String? subTopicCode;
  String? moduleCode;
  String? lpcc;
  String? contentTypeCode;
  String? contentTypeName;
  String? isAssessment;
  String? testCode;
  String? testCategoryCode;
  String? testCategoryName;
  String? dimension1;
  String? dimension1Unit;
  String? dimension1Value;
  String? dimension2;
  String? dimension2Unit;
  String? dimension2Value;
  String? dimension3;
  String? dimension3Unit;
  String? dimension3Value;
  String? dimension4;
  String? dimension4Unit;
  String? dimension4Value;
  String? dimension5;
  String? dimension5Unit;
  String? dimension5Value;
  String? contentStatus;
  String? solutionStatus;
  String? isStantdardTest;
  String? isDeleted;
  bool? isAvChanged;
  String? testAttemptCount;
  String? paperTotalMarks;
  bool? isQuestionUpdated;
  String? contentAccessCount;

  int? videoDownloadStatus;
  double? videoPlayedResumePosition;
  double? videoPlayedResumeWindow;
  bool? isRevisionAdded;

  ProductContentDetailModel(
      {this.productContentCode,
        this.productContentName,
        this.productContentDisplayName,
        this.productContentDescription,
        this.productCode,
        this.productName,
        this.versionId,
        this.productContentFileUrl,
        this.contentLocationCode,
        this.contentLocationName,
        this.courseCode,
        this.courseName,
        this.subjectCode,
        this.chapterCode,
        this.topicCode,
        this.subTopicCode,
        this.moduleCode,
        this.lpcc,
        this.contentTypeCode,
        this.contentTypeName,
        this.isAssessment,
        this.testCode,
        this.testCategoryCode,
        this.testCategoryName,
        this.dimension1,
        this.dimension1Unit,
        this.dimension1Value,
        this.dimension2,
        this.dimension2Unit,
        this.dimension2Value,
        this.dimension3,
        this.dimension3Unit,
        this.dimension3Value,
        this.dimension4,
        this.dimension4Unit,
        this.dimension4Value,
        this.dimension5,
        this.dimension5Unit,
        this.dimension5Value,
        this.contentStatus,
        this.solutionStatus,
        this.isStantdardTest,
        this.testAttemptCount,
        this.paperTotalMarks,
        this.contentAccessCount,
        this.isDeleted,
        this.isQuestionUpdated,
        this.isAvChanged,
        this.videoDownloadStatus,
        this.videoPlayedResumePosition,
        this.isRevisionAdded});



  ProductContentDetailModel.fromUpdateDB(Map<String, dynamic> json) {
  productContentCode = json["ProductContentCode"];
  productContentName = json["ProductContentName"];
  productContentDisplayName = json.containsKey("ModuleDisplayName")
  ? json["ModuleDisplayName"]
      : json["ProductContentDisplayName"];
  productContentDescription = json["ProductContentDescription"];
  productCode = json["ProductCode"];
  productName = json["ProductName"];
  versionId = json["VersionId"];
  productContentFileUrl = json["productContentFileUrl"];
  contentLocationCode = json["ContentLocationCode"];
  contentLocationName = json["ContentLocationName"];
  courseCode = json["CourseCode"];
  courseName = json["CourseName"];
  subjectCode = json["SubjectCode"];
  chapterCode = json["ChapterCode"];
  topicCode = json["TopicCode"];
  subTopicCode = json["SubTopicCode"];
  moduleCode = json["ModuleCode"];
  lpcc = json["lpcc"];
  contentTypeCode = json["ContentTypeCode"];
  contentTypeName = json["ContentTypeName"];
  isAssessment = json["IsAssessment"];
  testCode = json["TestCode"];
  testCategoryCode = json["TestCategoryCode"];
  testCategoryName = json["TestCategoryName"];
  dimension1 = json["Dimension1"];
  dimension1Unit = json["Dimension1Unit"];
  dimension1Value = json["Dimension1Value"];
  dimension2 = json["Dimension2"];
  dimension2Unit = json["Dimension2Unit"];
  dimension2Value = json["Dimension2Value"];
  dimension3 = json["Dimension3"];
  dimension3Unit = json["Dimension3Unit"];
  dimension3Value = json["Dimension3Value"];
  dimension4 = json["Dimension4"];
  dimension4Unit = json["Dimension4Unit"];
  dimension4Value = json["Dimension4Value"];
  dimension5 = json["Dimension5"];
  dimension5Unit = json["Dimension5Unit"];
  dimension5Value = json["Dimension5Value"];
  contentStatus = json.containsKey("TestStatus")
  ? json["TestStatus"]
      : json["ContentStatus"];
  solutionStatus = json["SolutionStatus"];
  isStantdardTest = json["IsStantdardTest"];
  isDeleted = json["IsDeleted"];
  testAttemptCount = json["TestAttemptedCount"];
  paperTotalMarks = json["PaperTotalMarks"];
  contentAccessCount = json["ContentAccessCount"];
  isQuestionUpdated =
  (json["TestUpdateStatus"] == true || json["TestUpdateStatus"] == 1)
  ? true
      : false;
  isAvChanged = json["IsAvChanged"];
  totalRating:
  json["ProductContentTotalRating"];
  isTextSolution = json["IsTextSolution"];
  isAvSolution = json["IsAVSolution"];
  questionPaperCode:
  json["PaperQuestionCode"];
  }

  ProductContentDetailModel.fromDb(Map<String, dynamic> json) {
    productContentCode = json["ProductContentCode"];
    productContentName = json["ProductContentName"];
    productContentDisplayName = json["ProductContentDisplayName"];
    productContentDescription = json["ProductContentDescription"];
    productCode = json["ProductCode"];
    productName = json["ProductName"];
    versionId = json["VersionId"];
    productContentFileUrl = json["productContentFileUrl"];
    contentLocationCode = json["ContentLocationCode"];
    contentLocationName = json["ContentLocationName"];
    courseCode = json["CourseCode"];
    courseName = json["CourseName"];
    subjectCode = json["SubjectCode"];
    chapterCode = json["ChapterCode"];
    topicCode = json["TopicCode"];
    subTopicCode = json["SubTopicCode"];
    moduleCode = json["ModuleCode"];
    lpcc = json["lpcc"];
    contentTypeCode = json["ContentTypeCode"];
    contentTypeName = json["ContentTypeName"];
    isAssessment = json["IsAssessment"];
    testCode = json["TestCode"];
    testCategoryCode = json["TestCategoryCode"];
    testCategoryName = json["TestCategoryName"];
    dimension1 = json["Dimension1"];
    dimension1Unit = json["Dimension1Unit"];
    dimension1Value = json["Dimension1Value"];
    dimension2 = json["Dimension2"];
    dimension2Unit = json["Dimension2Unit"];
    dimension2Value = json["Dimension2Value"];
    dimension3 = json["Dimension3"];
    dimension3Unit = json["Dimension3Unit"];
    dimension3Value = json["Dimension3Value"];
    dimension4 = json["Dimension4"];
    dimension4Unit = json["Dimension4Unit"];
    dimension4Value = json["Dimension4Value"];
    dimension5 = json["Dimension5"];
    dimension5Unit = json["Dimension5Unit"];
    dimension5Value = json["Dimension5Value"];
    contentStatus = json["ContentStatus"];
    solutionStatus = json["SolutionStatus"];
    isStantdardTest = json["IsStantdardTest"];
    testAttemptCount = json["TestAttemptedCount"];
    paperTotalMarks = json["PaperTotalMarks"];
    contentAccessCount = json["ContentAccessCount"];
    isDeleted = json["IsDeleted"];
    isQuestionUpdated = json["TestUpdateStatus"]=='1';
    isAvChanged = json["IsAvChanged"];
    videoDownloadStatus = json["ProductContentDownloadState"];
    videoPlayedResumePosition = json["ProductContentVidPlayResumePos"];
    videoPlayedResumeWindow = json["ProductContentVidPlayResumeWindow"];
    isRevisionAdded = json["isRevisionAdded"];
  }

  ProductContentDetailModel.fromJson(Map<String, dynamic> json) {
    productContentCode = json["ProductContentCode"];
    productContentName = json["ProductContentName"];
    productContentDisplayName = json["ProductContentDisplayName"];
    productContentDescription = json["ProductContentDescription"];
    productCode = json["ProductCode"];
    productName = json["ProductName"];
    versionId = json["VersionId"];
    productContentFileUrl = json["productContentFileUrl"];
    contentLocationCode = json["ContentLocationCode"];
    contentLocationName = json["ContentLocationName"];
    courseCode = json["CourseCode"];
    courseName = json["CourseName"];
    subjectCode = json["SubjectCode"];
    chapterCode = json["ChapterCode"];
    topicCode = json["TopicCode"];
    subTopicCode = json["SubTopicCode"];
    moduleCode = json["ModuleCode"];
    lpcc = json["lpcc"];
    contentTypeCode = json["ContentTypeCode"];
    contentTypeName = json["ContentTypeName"];
    isAssessment = json["IsAssessment"];
    testCode = json["TestCode"];
    testCategoryCode = json["TestCategoryCode"];
    testCategoryName = json["TestCategoryName"];
    dimension1 = json["Dimension1"];
    dimension1Unit = json["Dimension1Unit"];
    dimension1Value = json["Dimension1Value"];
    dimension2 = json["Dimension2"];
    dimension2Unit = json["Dimension2Unit"];
    dimension2Value = json["Dimension2Value"];
    dimension3 = json["Dimension3"];
    dimension3Unit = json["Dimension3Unit"];
    dimension3Value = json["Dimension3Value"];
    dimension4 = json["Dimension4"];
    dimension4Unit = json["Dimension4Unit"];
    dimension4Value = json["Dimension4Value"];
    dimension5 = json["Dimension5"];
    dimension5Unit = json["Dimension5Unit"];
    dimension5Value = json["Dimension5Value"];
    contentStatus = json["ContentStatus"];
    solutionStatus = json["SolutionStatus"]?.toString();
    isStantdardTest = json["IsStantdardTest"];
    testAttemptCount = json["TestAttemptedCount"];
    paperTotalMarks = json["PaperTotalMarks"];
    contentAccessCount = json["ContentAccessCount"];
    isDeleted = json["IsDeleted"];
    isQuestionUpdated = json["TestUpdateStatus"];
    isAvChanged = json["IsAvChanged"];
    videoDownloadStatus = json["ProductContentDownloadState"];
    videoPlayedResumePosition = json["ProductContentVidPlayResumePos"];
    videoPlayedResumeWindow = json["ProductContentVidPlayResumeWindow"];
    isRevisionAdded = json["isRevisionAdded"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["pcc"] = productContentCode;
    data["pcn"] = productContentName;
    data["pcdn"] = productContentDisplayName;
    data["pcdesc"] = productContentDescription;
    data["phc"] = productCode;
    data["phn"] = productName;
    data["verid"] = versionId;
    data["pcfileurl"] = productContentFileUrl;
    data["clocc"] = contentLocationCode;
    data["clocn"] = contentLocationName;
    data["coc"] = courseCode;
    data["con"] = courseName;
    data["subjc"] = subjectCode;
    data["chpc"] = chapterCode;
    data["tpcc"] = topicCode;
    data["stpc"] = subTopicCode;
    data["mdlc"] = moduleCode;
    data["lpcc"] = lpcc;
    data["ctypec"] = contentTypeCode;
    data["ctypen"] = contentTypeName;
    data["isass"] = isAssessment;
    data["tstmc"] = testCode;
    data["tstcc"] = testCategoryCode;
    data["tstcn"] = testCategoryName;
    data["dim1"] = dimension1;
    data["dim1unit"] = dimension1Unit;
    data["dim1val"] = dimension1Value;
    data["dim2"] = dimension2;
    data["dim2unit"] = dimension2Unit;
    data["dim2val"] = dimension2Value;
    data["dim3"] = dimension3;
    data["dim3unit"] = dimension3Unit;
    data["dim3val"] = dimension3Value;
    data["dim4"] = dimension4;
    data["dim4unit"] = dimension4Unit;
    data["dim4val"] = dimension4Value;
    data["dim5"] = dimension5;
    data["dim5unit"] = dimension5Unit;
    data["dim5val"] = dimension5Value;
    data["contst"] = contentStatus;
    data["solst"] = solutionStatus;
    data["isstdt"] = isStantdardTest;
    data["TestAttemptedCount"] = testAttemptCount;
    data["PaperTotalMarks"] = paperTotalMarks;
    data["contentAccessCount"] = contentAccessCount;
    data["isdel"] = isDeleted;
    data["TestUpdateStatus"] = isQuestionUpdated;
    data["isavchanged"] = isAvChanged;
    return data;
  }

  ProductContentDetailModel.fromMap(Map<String, dynamic> json) {
    productContentCode = json["ProductContentCode"];
    productContentName = json["ProductContentName"];
    productContentDisplayName = json["ModuleDisplayName"];
    productContentDescription = json["ProductContentDescription"];
    productCode = json["ProductCode"];
    productName = json["ProductName"];
    versionId = json["VersionId"];
    productContentFileUrl = json["productContentFileUrl"];
    contentLocationCode = json["ContentLocationCode"];
    contentLocationName = json["ContentLocationName"];
    courseCode = json["CourseCode"];
    courseName = json["CourseName"];
    subjectCode = json["SubjectCode"];
    chapterCode = json["ChapterCode"];
    topicCode = json["TopicCode"];
    subTopicCode = json["SubTopicCode"];
    moduleCode = json["ModuleCode"];
    lpcc = json["lpcc"];
    contentTypeCode = json["ContentTypeCode"];
    contentTypeName = json["ContentTypeName"];
    isAssessment = json["IsAssessment"];
    testCode = json["TestCode"];
    testCategoryCode = json["TestCategoryCode"];
    testCategoryName = json["TestCategoryName"];
    dimension1 = json["Dimension1"];
    dimension1Unit = json["Dimension1Unit"];
    dimension1Value = json["Dimension1Value"];
    dimension2 = json["Dimension2"];
    dimension2Unit = json["Dimension2Unit"];
    dimension2Value = json["Dimension2Value"];
    dimension3 = json["Dimension3"];
    dimension3Unit = json["Dimension3Unit"];
    dimension3Value = json["Dimension3Value"];
    dimension4 = json["Dimension4"];
    dimension4Unit = json["Dimension4Unit"];
    dimension4Value = json["Dimension4Value"];
    dimension5 = json["Dimension5"];
    dimension5Unit = json["Dimension5Unit"];
    dimension5Value = json["Dimension5Value"];
    contentStatus = json["ContentStatus"];
    solutionStatus = json["SolutionStatus"];
    isStantdardTest = json["IsStantdardTest"];
    isDeleted = json["IsDeleted"];
    testAttemptCount = json["TestAttemptedCount"];
    paperTotalMarks = json["PaperTotalMarks"];
    contentAccessCount = json["ContentAccessCount"];
    isQuestionUpdated =
    (json["TestUpdateStatus"] == true || json["TestUpdateStatus"] == 1)
        ? true
        : false;
    isAvChanged = json["IsAvChanged"];
  }
}*/