import 'package:flutter/cupertino.dart';

import '../../../models/product_content_details_model.dart';
import '../../../ui/widgets/test_item_container.dart';
import '../../../utils/listener/test_display_click_listener.dart';

class KTestListInChaptersScreen extends StatelessWidget
    implements TestDisplayClickListener {
  final List<ProductContentDetailModel> data;

  const KTestListInChaptersScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final bool isLast = (index == data.length - 1);

          return isLast
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 64.0),
                  child: TestItemContainer(
                    lectureTest: data.elementAt(index),
                    listener: this,
                  ),
                )
              : TestItemContainer(
                  lectureTest: data.elementAt(index),
                  listener: this,
                );
        });
  }

  @override
  void testClick(ProductContentDetailModel? model, bool isTest) {
    // TODO: this can be done when I know the logic ( replace with OnClick callback )
  }
}
