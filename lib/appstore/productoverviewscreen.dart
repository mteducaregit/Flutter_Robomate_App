import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/bloc/bloc_observer.dart';
import 'package:robomate/helpers/app_common.dart';

import '../routes/routes.dart';
import '../ui/widgets/ExpandableHtmlWidget.dart';
import 'feature/chapterListByProduct/bloc/chapterlistbyproduct_bloc.dart';
import 'feature/chapterListByProduct/bloc/chapterlistbyproduct_event.dart';
import 'feature/chapterListByProduct/bloc/chapterlistbyproduct_state.dart';
import 'feature/chapterListByProduct/chapterlistbyproduct.dart';

import 'feature/productDetails/product_model.dart';

class ProductOverviewscreen extends StatefulWidget {
  const ProductOverviewscreen({super.key});

  @override
  State<ProductOverviewscreen> createState() => _ProductOverviewscreenState();
}

class _ProductOverviewscreenState extends State<ProductOverviewscreen> {
  final ChapterListProductBloc chapterListBloc_ =
      ChapterListProductBloc(RoboAppstoreRepository());
  String? borderDisplayName;
  String? planName;
  String? productName;
  String? productCode;
  String? price;
  ProductPlanDetails? product;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      borderDisplayName = args?['borderDisplay'] ?? '';
      planName = args?['planeName'] ?? '';
      productName = args?['productName'] ?? '';
      productCode = args?['productCode'] ?? '';
      price = args?['planPrice'] ?? '';
      product = args?['product'];
      chapterListBloc_.add(FetchChapters(productCode.toString()));
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => chapterListBloc_,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.redAccent[700],
            toolbarHeight: 80,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              children: [
                Text(
                  borderDisplayName ?? "",
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                Row(
                  children: [
                    Text(
                      textAlign: TextAlign.start,
                      planName ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                )
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {},
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey, width: 0.5)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Price Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  color: Colors.amber.shade100,
                  child: Center(
                    child: Text("Price : ₹${price.toString()}/-",
                        style: PoppinsTextStyle.regular().size18()),
                  ),
                ),

                const Divider(height: 1, color: Colors.grey),

                // Bottom Action Buttons
                Row(
                  children: [
                    // Add to Cart Button
                    Expanded(
                      child: InkWell(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          alignment: Alignment.center,
                          child: const Text(
                            "Add to Cart",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Vertical Divider
                    Container(width: 1, height: 40, color: Colors.black),

                    // Checkout Button
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            Routes.addCartScreen,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          alignment: Alignment.center,
                          child: const Text(
                            "Check Out",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          body: BlocBuilder<ChapterListProductBloc, ChapterListByProductState>(
              builder: (context, state) {
            if (state is ChapterLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is ChapterLoaded) {
              return Column(
                children: [
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Text(
                                  productName ?? '',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.normal),
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Row(
                      children: [
                        Text(
                          planName ?? '',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.normal),
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Row(
                      children: [
                        Text(
                          'Covered Chapters and Topics',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.normal),
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildChapterList(state.chapters),
                  Container(
                    color: Colors.yellow[100],
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Price:',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "₹${price.toString()}/-",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  Routes.addCartScreen,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                              ),
                              child: Text(
                                'Checkout',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                side:
                                    BorderSide(color: Colors.orange, width: 2),
                              ),
                              child: Text(
                                'Add to Cart',
                                style: TextStyle(
                                    fontSize: 16, color: Colors.orange),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            } else if (state is ChapterError) {
              return Center(child: Text(state.message));
            } else {
              return const Center(child: Text("No Data"));
            }
          }),
        ));
  }

  Widget _buildChapterList(List<ChapterListByProduct> chapters) {
    // Group chapters by SubjectDisplayName
    Map<String, List<ChapterListByProduct>> groupedChapters = {};
    for (var chapter in chapters) {
      groupedChapters
          .putIfAbsent(chapter.subjectDisplayName ?? "", () => [])
          .add(chapter);
    }
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: groupedChapters.keys.length,
        itemBuilder: (context, index) {
          String subject = groupedChapters.keys.elementAt(index);
          List<ChapterListByProduct> subjectChapters =
              groupedChapters[subject]!;

          return Padding(
            padding: const EdgeInsets.fromLTRB(40, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Chapters under this subject
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: subjectChapters
                      .map((chapter) => Padding(
                            padding:
                                const EdgeInsets.only(left: 0.0, bottom: 4.0),
                            child: Text(
                              chapter.chapterDisplayName ?? "",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
