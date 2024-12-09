import 'package:robomate/helpers/app_common.dart';

class VNotesModel {
  String? id;
  String? noteText;
  String? createdDate;
  bool? isImportant;
  double? position;
  String? productContentCode;
  int? seekBarProgress;
  int? totalDuration;
  String? mode;
  bool? isDeleted;
  bool? isSynced;

  VNotesModel({
    this.id,
    this.noteText,
    this.createdDate,
    this.isImportant,
    this.position,
    this.productContentCode,
    this.seekBarProgress,
    this.totalDuration,
    this.mode,
    this.isSynced,
  });

  VNotesModel.fromJson(Map<String, dynamic> map) {

    id = map['VnoteID'];
    productContentCode = map['VnoteProductContentCode'];
    position =double.tryParse( map['VnotePosition']??"0.00");
    noteText = map['VnoteText'];
    createdDate = map['VnoteDatetime'];
    isImportant = int.tryParse(map['VnoteImportant'].toString()) == 1;
    seekBarProgress =  int.tryParse(map['VnoteSeekBarProgress']);
    totalDuration =int.tryParse( map['VnoteTotalDuration']);
    mode = map['VnoteMode'];
     isDeleted = (mode == "del") ? true : false;
     isSynced = int.tryParse(map['VnoteIsSynced'].toString()) == 1;
  }

  Map<String, dynamic> toJson() {
    return {
      'VnoteID': id,
      'VnoteText': noteText,
      'VnoteDateTime': createdDate,
      'VnoteImportant': isImportant,
      'VnotePosition': position,
      'VnoteProductContentCode': productContentCode,
      'VnoteSeekBarProgress': seekBarProgress,
      'VnoteTotalDuration': totalDuration,
      'VnoteMode': mode,
      'VnoteIsSynced': isSynced,
    };
  }
}
