import 'package:flutter/cupertino.dart';
import 'package:robomate/klt/features/structure/widgets/structure_title_section.dart';
import 'package:robomate/klt/features/structure/widgets/structure_video_section.dart';

class StructureBody extends StatelessWidget {
  const StructureBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StructureVideoSection(),
        StructureTitleSection(
          chapterName: "chapter",
          size: "size",
          duration: "duration",
          view: "view",
          onSave: () {},
          onRate: () {},
        )
      ],
    );
  }
}
