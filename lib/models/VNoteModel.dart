class VNotesModel {
  String? id;
  String? noteText;
  String? createdDate;
  bool? isImportant;
  double? position;
  String? productContentCode;
  double? seekBarProgress;
  double? totalDuration;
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
    id = map['VNoteId'];
    noteText = map['VNoteText'];
    createdDate = map['CreatedDate'];
    isImportant = int.tryParse(map['IsImportant']) == 1;
    position = map['position'];
    productContentCode = map['ProductContentCode'];
    seekBarProgress = map['VnoteSeekBarProgress'] ?? map['seekBarProgress'];
    totalDuration = map['TotalDuration'];
    mode = map['VnoteMode'];
    isDeleted = mode == "IsDeleted" ? true : false;
    isSynced = int.tryParse(map['isSynced']) == 1;
  }

  Map<String, dynamic> toJson() {
    return {
      'VNoteId': id,
      'VNoteText': noteText,
      'CreatedDate': createdDate,
      'IsImportant': isImportant,
      'position': position,
      'ProductContentCode': productContentCode,
      'CurrentPosition': seekBarProgress,
      'TotalDuration': totalDuration,
      'mode': mode,
      'del': isDeleted,
      'isSynced': isSynced,
    };
  }
}
