import 'package:meta/meta.dart';

import '../utils/enums/notification_type.dart';

class NotificationModel {
  String type;
  int featureName;
  String courseCode;
  String notificationId;
  String subPaperSummeryID;
  bool isSynced;
  String studentCode;
  String productCode;
  String url;

  NotificationType getTypeEnum() {
    switch (type.toUpperCase()) {
      case 'App':
        return NotificationType.APP;
      case 'Market':
        return NotificationType.MARKETING;
      case 'banner':
        return NotificationType.BANNER;
      case 'Deeplink':
        return NotificationType.DEEPLINK;
      case 'RoboConnect':
        return NotificationType.ROBOCONNECT;
      default:
        return NotificationType.APP;
    }
  }

  NotificationModel({
    required this.type,
    required this.featureName,
    required this.courseCode,
    required this.notificationId,
    required this.subPaperSummeryID,
    required this.isSynced,
    required this.studentCode,
    required this.productCode,
    required this.url,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      type: json['Type'],
      featureName: json['Feature'],
      courseCode: json['CourseCode'],
      notificationId: json['NotificationId'],
      subPaperSummeryID: json['SubPaperCorSummaryId'],
      isSynced: json['IsSynced'] ?? false,
      studentCode: json['UserCode'],
      productCode: json['ProductCode'],
      url: json['URL'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['Type'] = this.type;
    data['Feature'] = this.featureName;
    data['CourseCode'] = this.courseCode;
    data['NotificationId'] = this.notificationId;
    data['SubPaperCorSummaryId'] = this.subPaperSummeryID;
    data['IsSynced'] = this.isSynced;
    data['UserCode'] = this.studentCode;
    data['ProductCode'] = this.productCode;
    data['URL'] = this.url;
    return data;
  }
}
