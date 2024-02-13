class TopicModel {
  String? topicCode;
  String? topicName;
  String? topicDisplayName;
  String? topicSequenceNo;

  TopicModel(
      {required this.topicCode,
      required this.topicName,
      required this.topicDisplayName,
      required this.topicSequenceNo});
  TopicModel.fromJson(Map<String, dynamic> json) {
    topicCode = json['TopicCode'];
    topicName = json['TopicName'];
    topicDisplayName = json['TopicDisplayName'];
    topicSequenceNo = json['TopicSequenceNo'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['TopicCode'] = topicCode;
    _data['TopicName'] = topicName;
    _data['TopicDisplayName'] = topicDisplayName;
    _data['TopicSequenceNo'] = topicSequenceNo;

    return _data;
  }
}
