class ChapterModuleModel {
  String? moduleCode;
  String? moduleName;
  String? moduleDisplayName;
  String? moduleSequenceNo;
  String? contentCode;
int? videoPlayedResumePosition;
  int? videoPlayedResumeWindow;
bool? isCompleted;

  ChapterModuleModel(
      { this.moduleCode,
       this.moduleName,
       this.moduleDisplayName,
       this.moduleSequenceNo,
      this.contentCode,
        this.videoPlayedResumePosition,
        this.videoPlayedResumeWindow
      });

  ChapterModuleModel.fromJson(Map<String, dynamic> json) {
    moduleCode = json['ModuleCode'];
    moduleName = json['ModuleName'];
    moduleDisplayName = json['ModuleDisplayName'];
    moduleSequenceNo = json['ModuleSequenceNo'];
    contentCode=json["ContentTypeCode"];
    videoPlayedResumePosition=json["VideoPlayedResumePosition"];
    videoPlayedResumeWindow=json["VideoPlayedResumeWindow"];
    isCompleted = (json["ContentAccessCount"]=="0" || json["ContentAccessCount"]== null )?false:true ;

  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['ModuleCode'] = moduleCode;
    _data['ModuleName'] = moduleName;
    _data['ModuleDisplayName'] = moduleDisplayName;
    _data['ModuleSequenceNo'] = moduleSequenceNo;
    _data['ContentTypeCode'] = contentCode;
    _data['VideoPlayedResumePosition'] = videoPlayedResumePosition;
    _data['VideoPlayedResumeWindow'] = videoPlayedResumeWindow;

    return _data;
  }
}
