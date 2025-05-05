import 'package:mtcomman/models/content_structure_delete_model.dart';
import 'package:mtcomman/models/content_structure_model.dart';

class LMSModel {
  final ContentStructureModel? addContentStructure;
  final ContentStructureModel? updateContentStructure;
  final ContentStructureDeleteModel? deleteContentStructure;
  final String? ludt;
  final String? courseVersion;

  LMSModel(
      {this.addContentStructure,
      this.updateContentStructure,
      this.deleteContentStructure,
      this.ludt,
      this.courseVersion});

  LMSModel.fromJson(Map<String, dynamic> json)
      : addContentStructure =
            ContentStructureModel.fromJson(json['add'] as Map<String, dynamic>),
        updateContentStructure = (json['upd'] as Map<String, dynamic>?) != null
            ? ContentStructureModel.fromJson(
                json['upd'] as Map<String, dynamic>)
            : null,
        deleteContentStructure = (json['del'] as Map<String, dynamic>?) != null
            ? ContentStructureDeleteModel.fromJson(
                json['del'] as Map<String, dynamic>)
            : null,
        ludt = json['ludt'] as String?,
        courseVersion = json['CourseVersion'] as String?;

  Map<String, dynamic> toJson() => {
        'add': addContentStructure?.toJson(),
        'upd': updateContentStructure?.toJson(),
        'del': deleteContentStructure?.toJson(),
        'ludt': ludt,
        'CourseVersion': courseVersion
      };
}
