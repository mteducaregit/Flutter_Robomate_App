import 'package:robomate/klt/features/dynamic_question/model/dynamic_questions_model.dart';
import 'package:robomate/models/dynamic_test_Individual_model.dart';

import 'dynamic_test_question_details_model.dart';

class UserDynamicTestActivityModel {
  DynamicTestIndividualModel? individualVO;
  List<DynamicTestQuestionDetailModel>? questionList;

  UserDynamicTestActivityModel({this.individualVO, this.questionList});

  // Factory method to create an instance from JSON, if necessary
  factory UserDynamicTestActivityModel.fromJson(Map<String, dynamic> json) {
    return UserDynamicTestActivityModel(
      individualVO: json['individualVO'] != null
          ? DynamicTestIndividualModel.fromJson(json['individualVO'])
          : null,
      questionList: json['questionList'] != null
          ? (json['questionList'] as List)
          .map((item) => DynamicTestQuestionDetailModel.fromJson(item))
          .toList()
          : null,
    );
  }

  // Method to convert this instance to JSON, if necessary
  Map<String, dynamic> toJson() {
    return {
      'individualVO': individualVO?.toJson(),
      'questionList': questionList?.map((item) => item.toJson()).toList(),
    };
  }
}

