import 'package:flutter/material.dart';
import 'package:robomate/klt/features/structure/widgets/structure_body.dart';

class KTStructureScreen extends StatefulWidget {
  const KTStructureScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTStructureScreenState();
}

class KTStructureScreenState extends State<KTStructureScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: StructureBody(),
    );
  }
}

// KEY SELECTED MODULE CODE
// String dbName = Utility.getProductDatabaseName(getActivity());
//             String[] strArrContentTypeCode = DatabaseController.getInstance(getActivity())
//                     .getCourseDBManager(dbName, false).getContentTypeCode(MTPreferenceUtils.getString(MTConstants.KEY_SELECTED_MODULE_CODE,
//                             "", getActivity()));
