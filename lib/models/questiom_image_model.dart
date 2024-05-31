class QuestionImageModel {
  String? questionCode;
  String? imageName;
  String? imageDataUri;

  QuestionImageModel({
    this.questionCode,
    this.imageName,
    this.imageDataUri,
  });

  QuestionImageModel.fromJson(Map<String, dynamic> json) {
    questionCode = json['questionCode'];
    imageName = json['imageName'];
    imageDataUri = json['imageDataUri'];
  }

  Map<String, dynamic> toJson() {
    return {
      'questionCode': questionCode,
      'imageName': imageName,
      'imageDataUri': imageDataUri,
    };
  }
}
