import 'package:intl/intl.dart';
import 'package:robomate/utils/listener/scheduler_click_listener.dart';
import 'package:sprintf/sprintf.dart';
import '../../helpers/app_common.dart';
import '../../models/product_content_details_model.dart';

class ClassSchedulerItem extends BasePage {
  ProductContentDetailModel? item;
  final SchedulerClickListener listner;

  ClassSchedulerItem({super.key, required this.item, required this.listner});

  @override
  State<ClassSchedulerItem> createState() => _ClassSchedulerItemState();
}

class _ClassSchedulerItemState extends BaseState<ClassSchedulerItem> {
  final DateFormat formatterHMMA = DateFormat('h:mm a');
  final DateFormat formatterYYYYMMDD = DateFormat('yyyy-MM-dd');
  var totalMark = "0";
  @override
  void initState() {
    if (widget.item?.testCode != null) {
      if (widget.item?.testCode?.contains(".") == true) {
        totalMark =
            sprintf("%.2f", [double.parse(widget.item?.testCode ?? "0")]);
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          if (widget.item?.isAssessment.toString().equalsIgnoreCase("1") ==
                  true ||
              widget.item?.isAssessment.toString().equalsIgnoreCase("true") ==
                  true)
            buildTestDataWithSolution(
                widget.item,
                widget.item?.productCode.toString(),
                widget.item?.productCode
                            .toString()
                            .equalsIgnoreCase("NotAvailable") ==
                        true
                    ? false
                    : true)
          else
            buildAVLecture(
                widget.item,
                widget.item?.productCode.toString(),
                widget.item?.productCode
                            .toString()
                            .equalsIgnoreCase("NotAvailable") ==
                        true
                    ? false
                    : true)
        ],
      ),
    );
  }

  Widget buildTestDataWithSolution(
      ProductContentDetailModel? item, String? productCode, bool isClickable) {
    return SizedBox(
      height: 200,
      child: Column(
        children: [
          buildTestData(item, productCode, isClickable),
          buildSolutionContainer(item)
        ],
      ),
    );
  }

  Widget buildTestData(
      ProductContentDetailModel? item, String? productCode, bool isClickable) {
    return productCode.toString().equalsIgnoreCase("NotAvailable")
        ? InkWell(
            onTap: isClickable
                ? () {
                    handleTestDataContainer(item);
                  }
                : null,
            child: Container(
              color: testTopBackground,
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        item?.productContentDisplayName ?? "",
                        style:
                            const PoppinsTextStyle.medium(color: Colors.white)
                                .size16(),
                      ),
                      Container(
                          color: testTopBackground,
                          decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(40)),
                            border: Border.all(
                              width: 3,
                              color: Colors.white,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: const Text(">",
                              style:
                                  TextStyle(fontFamily: 'Robo', fontSize: 25))),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                      "${item?.dimension3}: ${item?.dimension3Value}  ${item?.dimension3Unit}",
                      style: const PoppinsTextStyle.medium(color: Colors.white)
                          .size14()),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(item?.testCategoryName ?? "",
                      style: const PoppinsTextStyle.medium(color: Colors.white)
                          .size14()),
                  const SizedBox(
                    height: 10,
                  ),
                  buildQMA(item)
                ],
              ),
            ),
          )
        : const Center(
            child: Text(
                "This is new content that is not yet synced. To update content, tap 'Sync' icon  and select 'New Content'."),
          );
  }

  Widget buildAVLecture(
      ProductContentDetailModel? item, String? productCode, bool isClickable) {
    return productCode.toString().equalsIgnoreCase("NotAvailable")
        ? InkWell(
            onTap: isClickable
                ? () {
                    handleTestSolutionContainer(item);
                  }
                : null,
            child: Container(
              height: 200,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/video_thumbnail.webp"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        "title",
                        style: const PoppinsTextStyle.medium().size14(),
                      ),
                      Container(
                          color: testTopBackground,
                          decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(40)),
                            border: Border.all(
                              width: 3,
                              color: Colors.white,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: const Text(">",
                              style:
                                  TextStyle(fontFamily: 'Robo', fontSize: 25)))
                    ],
                  ),
                  Text(
                    "${item?.dimension3Value}  ${item?.dimension3Unit}",
                    style: const PoppinsTextStyle.medium().size14(),
                  )
                ],
              ),
            ))
        : const Center(
            child: Text(
                "This is new content that is not yet synced. To update content, tap 'Sync' icon  and select 'New Content'."),
          );
  }

  Widget buildSolutionContainer(ProductContentDetailModel? item) {
    return InkWell(
      onTap: item?.testAttemptCount != null
          ? () {
              handleTestSolutionContainer(item);
            }
          : null,
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: "Š",
              style: TextStyle(
                  fontFamily: 'Robo', fontSize: 25, color: testTopBackground),
            ),
            TextSpan(
              text: "View Solution",
              style:
                  PoppinsTextStyle.semiBold(color: testTopBackground).size18(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildQMA(ProductContentDetailModel? item) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          buildQMAContainer(item),
          const Text(
            "l",
            style: TextStyle(
                fontFamily: "Robo", fontSize: 25, color: Colors.white),
          )
        ],
      ),
    );
  }

  Widget buildQMAContainer(ProductContentDetailModel? item) {
    return IntrinsicHeight(
      child: Row(
        children: [
          buildQMAItemColumn(
              title: "Questions", value: item?.dimension2Value ?? "0"),
          const VerticalDivider(
            thickness: 1,
          ),
          buildQMAItemColumn(title: "Marks", value: totalMark),
          const VerticalDivider(
            thickness: 1,
          ),
          buildQMAItemColumn(
              title: "Attempt", value: item?.testAttemptCount ?? "0"),
        ],
      ),
    );
  }

  Widget buildQMAItemColumn({title, value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                title,
                style: const PoppinsTextStyle.bold().size14(),
              ),
              Text(value, style: const PoppinsTextStyle.medium().size14()),
            ],
          ),
        ),
      ],
    );
  }

  handleTestDataContainer(ProductContentDetailModel? item) {
    widget.listner.schedulerTestClick(item, true);
  }

  handleTestSolutionContainer(ProductContentDetailModel? item) {
    widget.listner.schedulerTestClick(item, false);
  }
}
