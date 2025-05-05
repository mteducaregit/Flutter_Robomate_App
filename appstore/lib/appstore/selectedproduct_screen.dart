import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/base/base_page.dart';
import 'package:appstore/appstore/feature/productDetails/bloc/product_bloc.dart';
import 'package:appstore/appstore/feature/productDetails/bloc/product_state.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';

import 'package:robomate/routes/routes.dart';

import 'package:mtcomman/theme/themes.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'feature/productDetails/bloc/product_event.dart';
import 'feature/productDetails/item/content_check_item.dart';
import 'feature/productDetails/product_model.dart';

class SelectedProductScreen extends BasePage {
  const SelectedProductScreen({super.key});

  @override
  _SelectedProductScreenState createState() => _SelectedProductScreenState();
}

class _SelectedProductScreenState extends BaseState<SelectedProductScreen> {
  final ProductBloc productBloc_ = ProductBloc(RoboAppstoreRepository());
  String? title;
  String? price;
  String? productCode;
  String? borderDisplay;
  bool isFetched = false;
  var countValue=0;

  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      try
      {
      final args =
      ModalRoute
          .of(context)
          ?.settings
          .arguments as Map<String, dynamic>?;
      title = args?['title'] ?? '';
      price = args?['price'] ?? '';
      productCode = args?['productCode'] ?? '';
      borderDisplay = args?['borderDisplay'] ?? '';
    }catch(e)
    {

    }
      if (!isFetched && productCode != null && productCode!.isNotEmpty) {
        productBloc_.add(FetchProduct(productCode!));
        isFetched = true;
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    countValue=pref.getUserBudgetCount(SessionManager.instance.selectedProduct.productCode) ??0;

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
                    '${countValue??0}',
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        child: BlocBuilder<ProductBloc, ProductState>(
          bloc:productBloc_,
          builder: (context, state) {
    if(state is ProductError){
      hideLoader(context);
      AppMessage.errorMessage(state.message);
    } else if(state is ProductLoading){
      showLoader(context);
    }else{
      hideLoader(context);
    }
            if (state is ProductLoaded) {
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
                            overflow: TextOverflow.ellipsis,
                            style: PoppinsTextStyle.regular(
                              color: Colors.black,
                            )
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
        ) ,
      )

     ,
      floatingActionButton: FloatingActionButton(
        onPressed: () {

        },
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
