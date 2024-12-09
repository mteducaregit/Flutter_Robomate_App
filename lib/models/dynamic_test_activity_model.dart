import 'dart:ffi';

import 'package:robomate/models/dynamic_test_question_details_model.dart';

import 'dynamic_test_Individual_model.dart';

class DynamicTestActivityModel {
  List<DynamicTestQuestionDetailModel>? testList = [];
  DynamicTestIndividualModel? individualModel ;

  DynamicTestActivityModel({this.testList,  this.individualModel});

}



