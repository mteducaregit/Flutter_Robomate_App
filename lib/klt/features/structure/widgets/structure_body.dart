import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:robomate/klt/features/structure/widgets/structure_title_section.dart';
import 'package:robomate/klt/features/structure/widgets/structure_video_section.dart';

import '../../../../models/product_content_details_model.dart';
import '../../chapters/list/test_list.dart';

class StructureBody extends StatelessWidget {
  final List<ProductContentDetailModel> data;
  final String title, size, duration, view;

  const StructureBody(
      {super.key,
      required this.data,
      required this.title,
      required this.size,
      required this.duration,
      required this.view});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const StructureVideoSection(),
        StructureTitleSection(
          chapterName: title,
          size: size,
          duration: duration,
          view: view,
          onSave: () {},
          onRate: () {},
        ),
        Expanded(
          child: Container(
            alignment: Alignment.topCenter,
            child: KTestListInChaptersScreen(
              data: data,
              enabled: true,
              hasUnlocked: true,
              isValidCourse: true,
              limit: '',
              isSubjectivePaperUploadEnabled: true,
              onClickAttempt: (ProductContentDetailModel data) {},
              onClickSolution: (ProductContentDetailModel data) {},
            ),
          ),
        )
      ],
    );
  }
}
