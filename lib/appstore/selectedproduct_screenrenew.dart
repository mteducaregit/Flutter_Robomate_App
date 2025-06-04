import 'package:appstore/appstore/feature/productDetails/bloc/product_event.dart';
import 'package:appstore/appstore/feature/productDetails/item/content_check_item.dart';
import 'package:appstore/appstore/feature/productDetails/product_model.dart';
import 'package:appstore/appstore/theme/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/feature/productDetails/bloc/product_bloc.dart';
import 'package:appstore/appstore/feature/productDetails/bloc/product_state.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import '../helpers/app_message.dart';
import '../helpers/widgets/loader.dart';
import '../ui/base/base_page.dart';

import 'package:appstore/appstore/routes/Routes.dart';

import 'feature/productdetails/bloc/productDetails_bloc.dart';
import 'feature/productdetails/bloc/productDetails_event.dart';
import 'feature/productdetails/bloc/productDetails_state.dart';
import 'feature/productdetails/event/productDetails_one_time_bloc.dart';

class SelectedProductScreen extends BasePage {
  const SelectedProductScreen({super.key});

  @override
  _SelectedProductScreenState createState() => _SelectedProductScreenState();
}

class _SelectedProductScreenState extends BaseState<SelectedProductScreen> {
  // final ProductBloc productBloc_ = ProductBloc(RoboAppstoreRepository());
  String? title;
  String? price;
  String? productCode;
  String? borderDisplay;
  bool isFetched = false;
  var countValue = 0;

  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      try {
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        title = args?['title'] ?? '';
        price = args?['price'] ?? '';
        productCode = args?['productCode'] ?? '';
        borderDisplay = args?['borderDisplay'] ?? '';
      } catch (e) {}
      if (!isFetched && productCode != null && productCode!.isNotEmpty) {
        BlocProvider.of<ProductDetailsBloc>(context).add(fetchProducrt(
          oneTimeBloc: BlocProvider.of<ProductDetailsOneTimeBloc>(context),
          productCode: productCode.toString(),
        ));
        // productBloc_.add(FetchProduct(productCode!));
        isFetched = true;
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    countValue =
        pref.getUserBudgetCount(pref.selectedProduct?.productCode) ?? 0;

    return Scaffold(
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
      body: Container(
        child: BlocBuilder<ProductDetailsBloc, ProductDetState>(
          builder: (context, state) {
            final uiState = state.uiState;
            if (uiState is ProductDetEmpty) {
              hideLoader(context);
              // AppMessage.errorMessage(state.message);
            } else if (uiState is ProductDetLoading) {
              showLoader(context);
            } else {
              hideLoader(context);
            }
            if (uiState is ProductDetHasData) {
              final product = state.productDet!.first;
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
                            title ?? "N/A",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: PoppinsTextStyle.regular(
                              color: Colors.black,
                            ).size17(),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                              itemCount: product.productPlanDetails.length,
                              itemBuilder: (context, index) {
                                final plan = product.productPlanDetails[index];
                                return InkWell(
                                    onTap: () => Navigator.pushNamed(
                                          context,
                                          Routes.productOverViewScreen,
                                          arguments: {
                                            'borderDisplay': borderDisplay,
                                            'planeName': plan.planName,
                                            'productName': plan.productName,
                                            'productCode': productCode,
                                            'planPrice': price,
                                            'product': product
                                          },
                                        ),
                                    child: ContentCheckItem(product: plan));
                              }),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            } /*else if (uiState is ProductDetError) {
              return Center(child: Text(state.message));
            } */
            else {
              return const Center(child: Text("No Data"));
            }
          },
        ),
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
    );
  }
}
