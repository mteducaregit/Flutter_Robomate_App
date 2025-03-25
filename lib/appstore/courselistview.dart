import 'package:flutter/material.dart';
import '../routes/routes.dart';
import 'feature/productListByCourse/productlistbycourse.dart';

class CourseListView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return courseCard(
          course.productName,
          course.subjectName,
          course.maxPrice.toString(),
          course.productCode,
          context,
        );
      },
    );
  }

  Widget courseCard(String title, String subjects, String price,
      String productCode, BuildContext context) {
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
            'borderDisplay': borderDisplayname + " /" + courseDisplayName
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
          width: 350,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(9)),
                  child: Image.asset(
                    "assets/images/banner_purchase.webp",
                    fit: BoxFit.cover,
                    height: 150,
                    width: double.infinity,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Subject: $subjects",
                      style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "\u20B9$price",
                      //  "₹$price",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.green,
                      ),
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
