import 'package:robomate/models/product_content_details_model.dart';

class RevisionModel extends ProductContentDetailModel {
  String? revisionName;
  int? sequence;
  String? thumbPath;
  bool? isLocked;

  RevisionModel();

  RevisionModel.fromJson(Map<String, dynamic> json, ) {
    super.chapterCode = json["ChaptercCode"];
    super.productContentCode = json["ProductContentCode"];
    super.contentAccessCount = json["ContentAccessCount"];
     super.moduleCode=json["ModuleCode"];
     super.productContentFileUrl=json["ProductContentFileUrl"];
     super.dimension2=json["Dimension2"];
     super.dimension2Value=json["Dimension2Value"];
    super.dimension2Unit=json["Dimension2Unit"];
    super.dimension3=json["Dimension3"];
    super.dimension3Value=json["Dimension3Value"];
    super.dimension3Unit=json["Dimension3Unit"];
    super.isAvChanged=json["ProductContentAVChanged"]==1?true:false;
    revisionName = json['RevisionName'];
    sequence = json['Sequence'];
    thumbPath = json['ThumbPath'];
    isLocked = json['IsLocked'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['RevisionName'] = revisionName;
    data['Sequence'] = sequence;
    data['ThumbPath'] = thumbPath;
    data['IsLocked'] = isLocked;
    return data;
  }
}
