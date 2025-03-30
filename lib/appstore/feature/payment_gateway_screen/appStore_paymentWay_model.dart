class AppStorePaymentWayModel {
  List<OnlineGatewayDetails>? onlineGatewayDetails;
  List<OfflineGatewayDetails>? offlineGatewayDetails;

  AppStorePaymentWayModel({this.onlineGatewayDetails, this.offlineGatewayDetails});

  factory AppStorePaymentWayModel.fromJson(Map<String, dynamic> json) {
    return AppStorePaymentWayModel(
      onlineGatewayDetails: (json['OnlineGatewayDetails'] as List?)
          ?.map((e) => OnlineGatewayDetails.fromJson(e))
          .toList(),
      offlineGatewayDetails: (json['OfflineGatewayDetails'] as List?)
          ?.map((e) => OfflineGatewayDetails.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'OnlineGatewayDetails': onlineGatewayDetails?.map((e) => e.toJson()).toList(),
      'OfflineGatewayDetails': offlineGatewayDetails?.map((e) => e.toJson()).toList(),
    };
  }
}

class OnlineGatewayDetails {
  String? id;
  String? gatewayName;

  OnlineGatewayDetails({this.id, this.gatewayName});

  factory OnlineGatewayDetails.fromJson(Map<String, dynamic> json) {
    return OnlineGatewayDetails(
      id: json['ID'],
      gatewayName: json['GatewayName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'GatewayName': gatewayName,
    };
  }
}

class OfflineGatewayDetails {
  int? id;
  String? paymentModeName;
  int? minAmount;

  OfflineGatewayDetails({this.id, this.paymentModeName, this.minAmount});

  factory OfflineGatewayDetails.fromJson(Map<String, dynamic> json) {
    return OfflineGatewayDetails(
      id: json['ID'],
      paymentModeName: json['PaymentModeName'],
      minAmount: json['MinAmount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'PaymentModeName': paymentModeName,
      'MinAmount': minAmount,
    };
  }
}
