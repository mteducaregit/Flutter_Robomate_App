
class AppStorePromoCodeModel {
  final List<PromoCodeMsg> promoCodeMsg;
  final List<String> promoCodeCartDetails;

  const AppStorePromoCodeModel({
    required this.promoCodeMsg,
    required this.promoCodeCartDetails,
  });

  /// Factory method to create an instance from JSON
  factory AppStorePromoCodeModel.fromJson(Map<String, dynamic> json) {
    return AppStorePromoCodeModel(
      promoCodeMsg: (json['PromoCodeMsg'] as List<dynamic>?)
          ?.map((item) => PromoCodeMsg.fromJson(item))
          .toList() ??
          [],
      promoCodeCartDetails:
      (json['PromoCodeCartDetails'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  /// Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'PromoCodeMsg': promoCodeMsg.map((msg) => msg.toJson()).toList(),
      'PromoCodeCartDetails': promoCodeCartDetails,
    };
  }
}

class PromoCodeMsg {
  final String? promoCode;
  final String? msgText;
  final String? msgCode;

  const PromoCodeMsg({
    this.promoCode,
    this.msgText,
    this.msgCode,
  });

  /// Factory method to create an instance from JSON
  factory PromoCodeMsg.fromJson(Map<String, dynamic> json) {
    return PromoCodeMsg(
      promoCode: json['PromoCode'],
      msgText: json['MsgText'],
      msgCode: json['MsgCode'],
    );
  }

  /// Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'PromoCode': promoCode,
      'MsgText': msgText,
      'MsgCode': msgCode,
    };
  }
}
