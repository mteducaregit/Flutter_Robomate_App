class ProductAdditionModel {
  final List<AddInfo> addInfo;
  final List<DiscountOffer> discountOffer;
  final List<ProductDescription> productDescription;

  ProductAdditionModel({
    required this.addInfo,
    required this.discountOffer,
    required this.productDescription,
  });

  factory ProductAdditionModel.fromJson(Map<String, dynamic> json) {
    return ProductAdditionModel(
      addInfo: (json['AddInfo'] as List)
          .map((item) => AddInfo.fromJson(item))
          .toList(),
      discountOffer: (json['DiscountOffer'] as List)
          .map((item) => DiscountOffer.fromJson(item))
          .toList(),
      productDescription: (json['ProductDescription'] as List)
          .map((item) => ProductDescription.fromJson(item))
          .toList(),
    );
  }
}

class AddInfo {
  final String videos;
  final String dyTest;
  final String solExmpl;
  final String eom;
  final String eol;
  final String eoc;

  AddInfo({
    required this.videos,
    required this.dyTest,
    required this.solExmpl,
    required this.eom,
    required this.eol,
    required this.eoc,
  });

  factory AddInfo.fromJson(Map<String, dynamic> json) {
    return AddInfo(
      videos: json['Videos'] ?? "",
      dyTest: json['DYTest'] ?? "",
      solExmpl: json['SolExmpl'] ?? "",
      eom: json['EOM'] ?? "",
      eol: json['EOL'] ?? "",
      eoc: json['EOC'] ?? "",
    );
  }
}

class DiscountOffer {
  final String productCode;
  final String planID;
  final String plantileDesc;
  final String isDiscount;

  DiscountOffer({
    required this.productCode,
    required this.planID,
    required this.plantileDesc,
    required this.isDiscount,
  });

  factory DiscountOffer.fromJson(Map<String, dynamic> json) {
    return DiscountOffer(
      productCode: json['ProductCode'] ?? "",
      planID: json['PlanID'] ?? "",
      plantileDesc: json['PlantileDesc'] ?? "",
      isDiscount: json['IsDiscount'] ?? "",
    );
  }
}

class ProductDescription {
  final String productDescription;
  final String deliver;

  ProductDescription({
    required this.productDescription,
    required this.deliver,
  });

  factory ProductDescription.fromJson(Map<String, dynamic> json) {
    return ProductDescription(
      productDescription: json['ProductDescription'] ?? "",
      deliver: json['deliver'] ?? "",
    );
  }
}
