import 'package:flutter/cupertino.dart';
import 'package:robomate/klt/features/chapters/list/test_list_item.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/product_content_details_model.dart';

class KTestListInChaptersScreen extends StatelessWidget {
  final List<ProductContentDetailModel> data;
  final bool enabled;
  final bool hasUnlocked;
  final bool isValidCourse;
  final String limit;
  final bool isSubjectivePaperUploadEnabled;
  final Function(ProductContentDetailModel data) onClickAttempt;
  final Function(ProductContentDetailModel data) onClickSolution;

  const KTestListInChaptersScreen({
    super.key,
    required this.data,
    required this.enabled,
    required this.hasUnlocked,
    required this.isValidCourse,
    required this.limit,
    required this.isSubjectivePaperUploadEnabled,
    required this.onClickAttempt,
    required this.onClickSolution,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final currentItem = data.elementAt(index);
          final bool isLast = (index == data.length - 1);
          return isLast
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 64.0),
                  child: KTestListItem(
                    data: currentItem,
                    hasUnlocked: hasUnlocked,
                    isValidCourse: isValidCourse,
                    limit: limit,
                    enabled: enabled,
                    isSubjectivePaperUploadEnabled:
                        isSubjectivePaperUploadEnabled,
                    onClickAttempt: () {
                      onClickAttempt(currentItem);
                    },
                    onClickSolution: () {
                      onClickSolution(currentItem);
                    },
                  ),
                )
              : KTestListItem(
                  data: currentItem,
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  enabled: enabled,
                  isSubjectivePaperUploadEnabled:
                      isSubjectivePaperUploadEnabled,
                  onClickAttempt: () {
                    onClickAttempt(currentItem);
                  },
                  onClickSolution: () {
                    onClickSolution(currentItem);
                  },
                );
        });
  }
}
