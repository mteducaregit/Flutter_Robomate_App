import 'package:appstore/appstore/feature/productListByCourse/productlistbycourse.dart';
import 'package:appstore/appstore/theme/themes.dart';
import 'package:flutter/material.dart';
import 'package:robomate/ui/base/base_page.dart';
import 'package:appstore/appstore/routes/Routes.dart';

class CourseListView extends BasePage {
  final List<ProductListByCourseModel> courses;
  final dynamic borderDisplayname;
  final String? courseDisplayName;
  const CourseListView(
      {Key? key,
      required this.courses,
      required this.borderDisplayname,
      required this.courseDisplayName})
      : super(key: key);

  @override
  State<CourseListView> createState() => _CourseListViewState();
}

class _CourseListViewState extends BaseState<CourseListView> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.courses.length,
      itemBuilder: (context, index) {
        final course = widget.courses[index];
        return courseCard(
          course,
          context,
        );
      },
    );
  }

  Widget courseCard(ProductListByCourseModel course, BuildContext context) {
    var title = course.productName;
    var subjects = course.subjectName;
    var price = course.maxPrice.toString();
    var productCode = course.productCode;

    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.selectedProductScreen,
          arguments: {
            'title': title,
            'subjects': subjects,
            'price': price,
            'productCode': productCode,
            'borderDisplay':
                widget.borderDisplayname + " /" + widget.courseDisplayName
          },
        );
      },
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
        child: Container(
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(9)),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image:
                              AssetImage("assets/images/banner_purchase.webp"),
                          fit: BoxFit.cover,
                        ),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12.0)),
                      ),
                      padding: EdgeInsets.all(12.0),
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: PoppinsTextStyle.medium(color: Colors.white)
                            .size16(),
                      ),
                    )),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      "Subject: $subjects",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          PoppinsTextStyle.medium(color: Colors.grey).size14(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "\u20B9 $price /-",
                      //  "₹$price",
                      style:
                          PoppinsTextStyle.medium(color: Colors.black).size15(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
