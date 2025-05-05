class BoardNameModel {
  final int boardId;
  final String boardCode;
  final String boardName;
  final String boardDisplayName;
  final String boardShortName;
  final String boardDescription;
  final int boardSequenceNo;
  final String createdOn;
  final String createdBy;
  final String modifiedOn;
  final String modifiedBy;
  final bool isActive;
  final bool isDeleted;
  final String boardURLName;

  BoardNameModel({
    required this.boardId,
    required this.boardCode,
    required this.boardName,
    required this.boardDisplayName,
    required this.boardShortName,
    required this.boardDescription,
    required this.boardSequenceNo,
    required this.createdOn,
    required this.createdBy,
    required this.modifiedOn,
    required this.modifiedBy,
    required this.isActive,
    required this.isDeleted,
    required this.boardURLName,
  });

  factory BoardNameModel.fromJson(Map<String, dynamic> json) {
    return BoardNameModel(
      boardId: json["BoardId"] ?? 0,
      boardCode: json["BoardCode"] ?? '',
      boardName: json["BoardName"] ?? '',
      boardDisplayName: json["BoardDisplayName"] ?? '',
      boardShortName: json["BoardShortName"] ?? '',
      boardDescription: json["BoardDescription"] ?? '',
      boardSequenceNo: json["BoardSequenceNo"] ?? 0,
      createdOn: json["CreatedOn"] ?? '',
      createdBy: json["CreatedBy"] ?? '',
      modifiedOn: json["ModifiedOn"] ?? '',
      modifiedBy: json["ModifiedBy"] ?? '',
      isActive: json["IsActive"] ?? false,
      isDeleted: json["IsDeleted"] ?? false,
      boardURLName: json["BoardURLName"] ?? '',
    );
  }
}
