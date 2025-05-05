class ProductListByCourseModel {
  final int productId;
  final String productCode;
  final String productName;
  final String productDescription;
  final String academicYearCode;
  final String subjectName;
  final String planPrice;
  final String productType;
  final String productSubtype;
  final String productTypeCode;
  final String sdCardSize;
  final String duration;
  final String graphics;
  final String colorCode;
  final String iconFont;
  final String isDisplayDISC;
  final String productTileDesc;
  final int maxPrice;
  final int minPrice;
  final int maxActualPriceDisplay;
  final int minActualPriceDisplay;

  ProductListByCourseModel({
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.productDescription,
    required this.academicYearCode,
    required this.subjectName,
    required this.planPrice,
    required this.productType,
    required this.productSubtype,
    required this.productTypeCode,
    required this.sdCardSize,
    required this.duration,
    required this.graphics,
    required this.colorCode,
    required this.iconFont,
    required this.isDisplayDISC,
    required this.productTileDesc,
    required this.maxPrice,
    required this.minPrice,
    required this.maxActualPriceDisplay,
    required this.minActualPriceDisplay,
  });

  factory ProductListByCourseModel.fromJson(Map<String, dynamic> json) {
    return ProductListByCourseModel(
      productId: json['ProductId'],
      productCode: json['ProductCode'],
      productName: json['ProductName'],
      productDescription: json['ProductDescription'],
      academicYearCode: json['AcademicYearCode'],
      subjectName: json['SubjectName'],
      planPrice: json['PlanPrice'],
      productType: json['Product_Type'],
      productSubtype: json['Product_Subtype'],
      productTypeCode: json['ProductTypeCode'],
      sdCardSize: json['SDcardsize'],
      duration: json['Duration'],
      graphics: json['Graphics'],
      colorCode: json['ColorCode'],
      iconFont: json['IconFont'],
      isDisplayDISC: json['IsDisplayDISC'],
      productTileDesc: json['ProductTiledesc'],
      maxPrice: json['MaxPrice'],
      minPrice: json['MinPrice'],
      maxActualPriceDisplay: json['MaxActualPriceDisplay'],
      minActualPriceDisplay: json['MinActualPriceDisplay'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ProductId': productId,
      'ProductCode': productCode,
      'ProductName': productName,
      'ProductDescription': productDescription,
      'AcademicYearCode': academicYearCode,
      'SubjectName': subjectName,
      'PlanPrice': planPrice,
      'Product_Type': productType,
      'Product_Subtype': productSubtype,
      'ProductTypeCode': productTypeCode,
      'SDcardsize': sdCardSize,
      'Duration': duration,
      'Graphics': graphics,
      'ColorCode': colorCode,
      'IconFont': iconFont,
      'IsDisplayDISC': isDisplayDISC,
      'ProductTiledesc': productTileDesc,
      'MaxPrice': maxPrice,
      'MinPrice': minPrice,
      'MaxActualPriceDisplay': maxActualPriceDisplay,
      'MinActualPriceDisplay': minActualPriceDisplay,
    };
  }
}
