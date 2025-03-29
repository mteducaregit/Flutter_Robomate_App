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
import 'package:flutter_html/flutter_html.dart';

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
  ProductPlanDetails? product ;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
     try {
       final args =
       ModalRoute
           .of(context)
           ?.settings
           .arguments as Map<String, dynamic>?;
       borderDisplayName = args?['borderDisplay'] ?? '';
       planName = args?['planeName'] ?? '';
       productName = args?['productName'] ?? '';
       productCode = args?['productCode'] ?? '';
       price = args?['planPrice'] ?? '';
       product= args?['product'] ;
       chapterListBloc_.add(FetchChapters(productCode.toString()));
     }catch(e){

     }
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
                  child:  Center(
                    child: Text(
                      "Price : ₹${price.toString()}/-",
                      style:PoppinsTextStyle.regular().size18()
                    ),
                  ),
                ),

                const Divider(height: 1, color: Colors.grey),

                // Bottom Action Buttons
                Row(
                  children: [
                    // Add to Cart Button
                    Expanded(
                      child: InkWell(
                        onTap: () {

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
              return Container(
                padding: EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                        productName ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:PoppinsTextStyle.bold().size16()
                      /* style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.normal),*/
                    ),
                    Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Row(
                        children: [
                          Text(
                            planName ?? 'N/A',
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
                          style:PoppinsTextStyle.bold().size16(),),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildChapterList(state.chapters),
                
                  ],
                ),
              );
            } else if (state is ChapterError) {
              return Center(child: Text(state.message));
            } else {
              return const Center(child: Text("No Data"));
            }
          }),
        ));
  }
 Widget _buildProductDetails(){
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Text(
           "Validity",
           style: PoppinsTextStyle.regular(
               color: Colors.black,
               overflow: TextOverflow.ellipsis)
               .size16(),
         ),
         const SizedBox(height: 8),
         Text(product?.validityEndDate??"N/A",
             style: PoppinsTextStyle.regular(
                 color: Colors.grey)
                 .size16()),
         const SizedBox(height: 8),
         Text("Available ",
             style: PoppinsTextStyle.semiBold(
                 color: Colors.black)
                 .size18()
         ),
         const SizedBox(height: 8),
         Row(
           children: [
             Text(
                 product?.planName == "Premium+"
                     ? "v"
                     : "§",
                 style: const TextStyle(
                     fontFamily: 'Robo',
                     fontSize: 20,
                     color: Colors.black)),
             const SizedBox(width: 8),
             Text(
                 product?.planName == "Premium+"
                     ? 'Offline'
                     : 'Online',
                 style: PoppinsTextStyle.regular(
                     color: Colors.black)
                     .size16()
             )

           ],
         ),
         const SizedBox(height: 15),
         Text("Deliver",
             style: PoppinsTextStyle.regular(
                 color: Colors.black)
                 .size16()
         ),
         const SizedBox(height: 15),

         Text(product?.deliver??"N/A",
             style: PoppinsTextStyle.regular(
                 color: Colors.grey)
                 .size16()
         )

       ],
     );
 }

  Widget _buildChapterList(List<ChapterListByProduct> chapters) {
    return Flexible(child: SingleChildScrollView(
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

    String subjectDisplayName =chapterList.first.subjectDisplayName;
    StringBuffer strBld = StringBuffer();

    for (var subject in chapterList) {
      if (subject.subjectDisplayName  ==subjectDisplayName ) {
        strBld.write("<font color='black'>${subject.chapterDisplayName}</font><br>");
      } else {
        subjectDisplayName = subject.subjectDisplayName;
        strBld.write("<br><b>${subject.subjectDisplayName}</b><br>");
      }
    }
    return strBld.toString();
  }
}
