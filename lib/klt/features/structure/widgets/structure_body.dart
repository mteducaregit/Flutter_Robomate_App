import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:robomate/klt/features/structure/widgets/structure_title_section.dart';
import 'package:robomate/klt/features/structure/widgets/structure_video_section.dart';
import 'package:robomate/klt/util/rate_dialog.dart';

import 'package:mtcomman/models/product_content_details_model.dart';
import '../../chapters/list/test_list.dart';

class StructureBody extends StatelessWidget {
  final List<ProductContentDetailModel> data;
  final String title, size, duration, view, limit;
  final bool enabled,
      hasUnlocked,
      isValidCourse,
      isSubjectivePaperUploadEnabled;
  final RateIconSelection selectedRate;

  final VoidCallback onSave, onRate;
  final Function(ProductContentDetailModel) onAttempt, onSolution;

  const StructureBody({
    super.key,
    required this.data,
    required this.title,
    required this.size,
    required this.duration,
    required this.view,
    required this.limit,
    required this.enabled,
    required this.hasUnlocked,
    required this.isValidCourse,
    required this.isSubjectivePaperUploadEnabled,
    required this.onSave,
    required this.onRate,
    required this.onAttempt,
    required this.onSolution,
    required this.selectedRate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        //todo ;
        const StructureVideoSection(),
        StructureTitleSection(
          chapterName: title,
          size: size,
          duration: duration,
          view: view,
          onSave: onSave,
          onRate: onRate, rate: selectedRate,
        ),
        Expanded(
          child: KTestListInChaptersScreen(
            data: data,
            enabled: enabled,
            hasUnlocked: hasUnlocked,
            isValidCourse: isValidCourse,
            limit: limit,
            isSubjectivePaperUploadEnabled: isSubjectivePaperUploadEnabled,
            onClickAttempt: onAttempt,
            onClickSolution: onSolution,
          ),
        )
      ],
    );
  }
}
