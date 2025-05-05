import 'package:mtcomman/models/product_content_details_model.dart';

abstract class SchedulerClickListener {
  void schedulerTestClick(
    ProductContentDetailModel? model,
    bool isTest,
  );
}
