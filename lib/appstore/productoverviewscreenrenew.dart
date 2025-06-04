import 'package:appstore/appstore/feature/chapterListByProduct/bloc/chapterlistbyproduct_bloc.dart';
import 'package:appstore/appstore/feature/chapterListByProduct/bloc/chapterlistbyproduct_event.dart';
import 'package:appstore/appstore/feature/chapterListByProduct/bloc/chapterlistbyproduct_state.dart';
import 'package:appstore/appstore/feature/chapterListByProduct/chapterlistbyproduct.dart';
import 'package:appstore/appstore/feature/productDetails/product_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';

import 'package:appstore/appstore/routes/Routes.dart';

//import 'package:robomate/utils/session_manager.dart';
import '../helpers/app_common.dart';
import '../helpers/app_message.dart';
import '../helpers/widgets/ExpandableHtmlWidget.dart';
import '../ui/base/base_page.dart';
import 'feature/chapterListByProduct/bloc/chapterListPro_bloc.dart';
import 'feature/chapterListByProduct/bloc/chapterListPro_event.dart';
import 'feature/chapterListByProduct/bloc/chapterListPro_state.dart';
import 'feature/chapterListByProduct/event/chapterListPro_one_time_bloc.dart';

/*import 'base/base_page.dart';
import 'feature/chapterListByProduct/bloc/chapterlistbyproduct_bloc.dart';
import 'feature/chapterListByProduct/bloc/chapterlistbyproduct_event.dart';
import 'feature/chapterListByProduct/bloc/chapterlistbyproduct_state.dart';
import 'feature/chapterListByProduct/chapterlistbyproduct.dart';
import 'feature/productDetails/product_model.dart';
import 'helper/app_common.dart';
import 'helper/app_message.dart';
import 'helper/widgets/ExpandableHtmlWidget.dart';*/

class ProductOverviewscreenrenew extends BasePage {
  const ProductOverviewscreenrenew({super.key});

  @override
  State<ProductOverviewscreenrenew> createState() =>
      _ProductOverviewscreenState();
}

class _ProductOverviewscreenState
    extends BaseState<ProductOverviewscreenrenew> {
  /* final ChapterListProductBloc chapterListBloc_ =
      ChapterListProductBloc(RoboAppstoreRepository());*/
  String? borderDisplayName;
  String? planName;
  String? productName;
  String? productCode;
  String? price;
  ProductPlanDetails? product;
  var countValue = 0;
  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 10)).then((value) {
      try {
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        borderDisplayName = args?['borderDisplay'] ?? '';
        planName = args?['planeName'] ?? '';
        productName = args?['productName'] ?? '';
        productCode = args?['productCode'] ?? '';
        price = args?['planPrice'] ?? '';
        product = args?['product'];
        BlocProvider.of<ChapterListProBloc>(context).add(getChapterListPro(
          oneTimeBloc: BlocProvider.of<ChapterlistproOneTimeBloc>(context),
          productCode: productCode.toString(),
        ));
        // chapterListBloc_.add(FetchChapters(productCode.toString(), context));
      } catch (e) {}
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    countValue =
        pref.getUserBudgetCount(pref.selectedProduct?.productCode) ?? 0;

    return Scaffold(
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
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                onPressed: () =>
                    Navigator.pushNamed(context, Routes.addCartScreen),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.yellow,
                  child: Text(
                    '${countValue ?? 0}',
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ),
              ),
            ],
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
            Row(
              children: [
                // Add to Cart Button
                Expanded(
                  child: InkWell(
                    onTap: () {
                      if (pref.getAppStoreCardCountForProduct(
                                  product?.productCode) ==
                              0 ||
                          pref.getAppStoreCardCountForProduct(
                                  product?.productCode) ==
                              null) {
                        if ((product?.isSubscription ?? false) &&
                            ((product?.totalAvailMonth ?? 0) <= 0)) {
                          AppMessage.errorMessage(
                              "You can not extend subscription");
                        } else {
                          BlocProvider.of<ChapterListProBloc>(context)
                              .add(getChapterListPro(
                            oneTimeBloc:
                                BlocProvider.of<ChapterlistproOneTimeBloc>(
                                    context),
                            productCode: productCode.toString(),
                          ));
                          /* chapterListBloc_
                              .add(FetchAddToCart(product!, context));*/
                          setState(() {});
                        }
                      } else {
                        AppMessage.errorMessage(
                            "Already added for same product");
                      }
                    },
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
                      if (pref.getAppStoreCardCountForProduct(
                                  product?.productCode) ==
                              0 ||
                          pref.getAppStoreCardCountForProduct(
                                  product?.productCode) ==
                              null) {
                        if ((product?.isSubscription ?? false) &&
                            ((product?.totalAvailMonth ?? 0) <= 0)) {
                          AppMessage.errorMessage(
                              "You can not extend subscription");
                        } else {
                          BlocProvider.of<ChapterListProBloc>(context)
                              .add(getChapterListPro(
                            oneTimeBloc:
                                BlocProvider.of<ChapterlistproOneTimeBloc>(
                                    context),
                            productCode: productCode.toString(),
                          ));
                          /*chapterListBloc_
                              .add(FetchAddToCart(product!, context));*/
                        }
                      } else {
                        AppMessage.successMessage(
                            "Already added for same product");
                      }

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
      body: Container(
        child: BlocBuilder<ChapterListProBloc, ChapterlistproState>(
            builder: (context, state) {
          if (state is ChapterlistproHasData) {
            final chapters = state.chapterListByProduct ?? [];
            hideLoader(context);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Text(
                    productName ?? 'N/A',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PoppinsTextStyle.regular().size16(),
                    textAlign: TextAlign.start,
                  ),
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
                _buildChapterList(chapters),
              ],
            );
          } else {
            return const Center(child: Text("No Data"));
          }
        }),
      ),
    );
  }

  Widget _buildChapterList(List<ChapterListByProduct> chapters) {
    return Flexible(
        child: SingleChildScrollView(
      child: Column(
        children: [
          ExpandableHtmlWidget(htmlData: generateChapterText(chapters)),
          const SizedBox(height: 8),
          _buildProductDetails()
        ],
      ),
    ));
  }

  String generateChapterText(List<ChapterListByProduct> chapterList) {
    String subjectDisplayName = chapterList.first.subjectDisplayName;
    StringBuffer strBld = StringBuffer();

    for (var subject in chapterList) {
      if (subject.subjectDisplayName == subjectDisplayName) {
        strBld.write(
            "<font color='black'>${subject.chapterDisplayName}</font><br>");
      } else {
        subjectDisplayName = subject.subjectDisplayName;
        strBld.write("<br><b>${subject.subjectDisplayName}</b><br>");
      }
    }
    return strBld.toString();
  }

  Widget _buildProductDetails() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        "Validity",
        overflow: TextOverflow.ellipsis,
        style: PoppinsTextStyle.regular(
          color: Colors.black,
        ).size16(),
      ),
      const SizedBox(height: 8),
      Text(product?.validityEndDate ?? "N/A",
          style: PoppinsTextStyle.regular(color: Colors.grey).size16()),
      const SizedBox(height: 8),
      Text("Available ",
          style: PoppinsTextStyle.semiBold(color: Colors.black).size18()),
      const SizedBox(height: 8),
      Row(children: [
        Text(product?.planName == "Premium+" ? "v" : "§",
            style: const TextStyle(
                fontFamily: 'Robo', fontSize: 20, color: Colors.black)),
        const SizedBox(width: 8),
        Text(product?.planName == "Premium+" ? 'Offline' : 'Online',
            style: PoppinsTextStyle.regular(color: Colors.black).size16())
      ])
    ]);
  }
}
