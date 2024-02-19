class ChapterModuleModel {
  String? moduleCode;
  String? moduleName;
  String? moduleDisplayName;
  String? moduleSequenceNo;
  ChapterModuleModel(
      {required this.moduleCode,
      required this.moduleName,
      required this.moduleDisplayName,
      required this.moduleSequenceNo});

  ChapterModuleModel.fromJson(Map<String, dynamic> json) {
    moduleCode = json['ModuleCode'];
    moduleName = json['ModuleName'];
    moduleDisplayName = json['ModuleDisplayName'];
    moduleSequenceNo = json['ModuleSequenceNo'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['ModuleCode'] = moduleCode;
    _data['ModuleName'] = moduleName;
    _data['ModuleDisplayName'] = moduleDisplayName;
    _data['ModuleSequenceNo'] = moduleSequenceNo;
    return _data;
  }
}
