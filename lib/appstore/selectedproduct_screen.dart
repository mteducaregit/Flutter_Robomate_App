import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/productDetails/bloc/product_bloc.dart';
import 'package:robomate/appstore/feature/productDetails/bloc/product_state.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';

import '../routes/routes.dart';
import '../theme/themes.dart';
import 'feature/productDetails/bloc/product_event.dart';
import 'feature/productDetails/item/content_check_item.dart';
import 'feature/productDetails/product_model.dart';

class SelectedProductScreen extends StatefulWidget {
  const SelectedProductScreen({super.key});

  @override
  _SelectedProductScreenState createState() => _SelectedProductScreenState();
}

class _SelectedProductScreenState extends State<SelectedProductScreen> {
  final ProductBloc productBloc_ = ProductBloc(RoboAppstoreRepository());
  String? title;
  String? price;
  String? productCode;
  String? borderDisplay;
  bool isFetched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    title = args?['title'] ?? '';
    price = args?['price'] ?? '';
    productCode = args?['productCode'] ?? '';
    borderDisplay = args?['borderDisplay'] ?? '';
    if (!isFetched && productCode != null && productCode!.isNotEmpty) {
      productBloc_.add(FetchProduct(productCode!));
      isFetched = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => productBloc_,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              borderDisplay ?? "",
              maxLines: 2,
              style: PoppinsTextStyle.regular(color: Colors.white).size17(),
            ),
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart, color: Colors.white),
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addCartScreen),
                ),
                const Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.yellow,
                    child: Text(
                      '0',
                      style: TextStyle(fontSize: 12, color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProductLoaded) {

              return Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade900, Colors.blue.shade300],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Image.asset(
                        "assets/images/banner_purchase.webp",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            title??"N/A",
                            maxLines: 2,
                            style: PoppinsTextStyle.regular(
                                    color: Colors.black,
                                    overflow: TextOverflow.ellipsis)
                                .size17(),
                          ),
                        ),

                        Expanded(
                          child: ListView.builder(
                              itemCount:state.productModel.productPlanDetails.length ,
                              itemBuilder: (context,index){
                                ProductPlanDetails product =
                                    state.productModel.productPlanDetails[index];

                                return      InkWell(
                              onTap: () => Navigator.pushNamed(
                                context,
                                Routes.productOverViewScreen,
                                arguments: {
                                  'borderDisplay': borderDisplay,
                                  'planeName': product.planName,
                                  'productName': product.productName,
                                  'productCode': productCode,
                                  'planPrice': price ,
                                  'product':product
                                },
                              ),
                              child: ContentCheckItem(product:product)
                            );
                          }),
                        ),




                      ],
                    ),
                  ),
                ],
              );
            } else if (state is ProductError) {
              return Center(child: Text(state.message));
            } else {
              return const Center(child: Text("No Data"));
            }
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          backgroundColor: Colors.green,
          elevation: 10.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
          child: Image.asset(
            "assets/icons/ic_tollfree.png",
            height: 30,
            width: 30,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
