import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/cartitem/bloc/cartitem_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/utils/session_manager.dart';

import 'feature/appStore_user_model.dart';
import 'feature/cartitem/bloc/cartitem_event.dart';
import 'feature/cartitem/bloc/cartitem_state.dart';
import 'feature/cartitem/cartitemmodel.dart';

import '../routes/routes.dart';
import 'feature/productDetails/product_model.dart';

class AppstoreConfirmScreen extends BasePage {
  const AppstoreConfirmScreen({super.key});

  @override
  State<AppstoreConfirmScreen> createState() => _AppstoreConfirmScreenState();
}

class _AppstoreConfirmScreenState extends BaseState<AppstoreConfirmScreen> {
  late final CartBloc getCartDetails = CartBloc(RoboAppstoreRepository());
  var countValue=0;

   late TextEditingController discountController;
   List<CartItem > cartList=[];
  AppStoreUserModel? user;
  @override
  void initState() {
    super.initState();
    discountController=TextEditingController();
    String userCode = SessionManager.instance.userModel.userCode.toString();
    var cardIds=pref?.appStoreCardId;
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      var args = context.arguments as Map?;
      user=args?["user"];


    });

    getCartDetails.add(FetchCartDetails(userCode , cardIds,context));
  }

  @override
  Widget build(BuildContext context) {
    countValue=pref.getUserBudgetCount(SessionManager.instance.selectedProduct.productCode) ??0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.redAccent[700],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Cart',
          style: TextStyle(color: Colors.white),
        )
      ),
      body: Container(
        child: BlocBuilder<CartBloc, CartState>(
            bloc:getCartDetails,
            builder: (context, state) {
      if(state is CartNavigateToHome){
            Navigator.of(context).pushNamedAndRemoveUntil(
              Routes.appStoreScreens,
                  arguments: {
                    "transaction_Id": state.transactionId,
                    "is_success" :true
                  },
                  (r) => false,
            );
          }
          if (state is CartLoaded) {
            cartList=state.cartItems;

             return  SingleChildScrollView(
               keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
               padding: EdgeInsets.all(16.0),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   // Step indicator
                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       _buildStepCircle("1", true),
                       _buildStepLine(),
                       _buildStepCircle("2", true),
                       _buildStepLine(),
                       _buildStepCircle("3", false),
                     ],
                   ),
                   SizedBox(height: 8),
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Text("Product Details", style: TextStyle(fontWeight: FontWeight.bold)),
                       Text("Qty", style: TextStyle(fontWeight: FontWeight.bold)),
                       Text("Price", style: TextStyle(fontWeight: FontWeight.bold)),
                     ],
                   ),
                   SizedBox(height: 8),
                   Divider(),

                   ListView.builder(
                     padding: EdgeInsets.only(top: 8.0),
                     shrinkWrap: true, // Ensures ListView takes as much space as its content
                     itemCount: state.cartItems.length,
                     itemBuilder: (context, index) {
                       CartItem cart = state.cartItems[index];
                       return Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Row(
                             children: [
                               Expanded(
                                 flex: 3,
                                 child: Text(cart.productName, maxLines: 2, style: TextStyle(fontSize: 14)),
                               ),
                               Expanded(
                                 child: Text(cart.qty.toString(), style: TextStyle(fontSize: 14)),
                               ),
                               Expanded(
                                 child: Text(cart.price.toString(),
                                     style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                               ),
                               TextButton(
                                 onPressed: () {
                                   getCartDetails.add(HandleRemoveItem(context, cart));
                                 },
                                 child: Text('Remove', style: TextStyle(color: Colors.red)),
                               ),
                             ],
                           ),
                           SizedBox(height: 5),
                           Divider(),
                         ],
                       );
                     },
                   ),

                   // Payment section
                   _buildPayment(state),
                 ],
               ),
             );


            /* return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Expanded(
                    child: ListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.all(16.0),
                      itemCount: state.cartItems.length,
                      itemBuilder: (context, index) {
                        CartItem cart = state.cartItems[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (index == 0) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildStepCircle("1", true),
                                  _buildStepLine(),
                                  _buildStepCircle("2", true),
                                  _buildStepLine(),
                                  _buildStepCircle("3", false),
                                ],
                              ),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Product Details", style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text("Qty", style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text("Price", style: TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              SizedBox(height: 8),
                              Divider(),
                            ],
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(cart.productName, maxLines: 2, style: TextStyle(fontSize: 14)),
                                ),
                                Expanded(
                                  child: Text(cart.qty.toString(), style: TextStyle(fontSize: 14)),
                                ),
                                Expanded(
                                  child: Text(cart.price.toString(),
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    getCartDetails.add( HandleRemoveItem(context,cart));
                                  },
                                  child: Text('Remove', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                            SizedBox(height: 5),
                            Divider(),
                          ],
                        );
                      },
                    ),
                  ),
                  _buildPayment(state)
                ],
              ),
            );*/
          }else {
            return  Container();
          }
          /*   return SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildStepCircle("1", true),
                      _buildStepLine(),
                      _buildStepCircle("2", true),
                      _buildStepLine(),
                      _buildStepCircle("3", false),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Product Details",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Qty",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Price",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Divider(),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text("Class XII MH Board BEMO. 2024-25",
                            maxLines: 2, style: TextStyle(fontSize: 14)),
                      ),
                      Expanded(
                          child: Text("1", style: TextStyle(fontSize: 14))),
                      Expanded(
                        child: Text("₹ 9,000/-",
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  TextButton(
                    onPressed: () {},
                    child:
                        Text('Remove', style: TextStyle(color: Colors.red)),
                  ),
                  SizedBox(height: 10),
                  _buildPayment()
                ],
              ),
            ),
          );*/
        }),
      ),
    );
  }

  Widget _buildStepCircle(String step, bool isActive) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: isActive ? Colors.blue : Colors.grey.shade300,
      child: Text(
        step,
        style: TextStyle(color: isActive ? Colors.white : Colors.black),
      ),
    );
  }

  Widget _buildStepLine() {
    return Container(
      width: 30,
      height: 2,
      color: Colors.blue,
    );
  }

  Widget _buildPayment(CartLoaded state) {
    int totalPrice = 0;
     try {
       state.cartItems.forEach((item) {
         totalPrice += int.tryParse(item.price ?? "0") ?? 0;
       });
     }catch(e){

     }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: discountController,
                  decoration: InputDecoration(
                    hintText: "Enter Discount Code",
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed:!isEmpty(discountController.text) ? () {

                } :null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                child: Text(
                  "Verify",
                  style: TextStyle(color: Colors.blue, fontSize: 14),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Total:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                "${totalPrice??0}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 30),

          /// Continue Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: totalPrice >0 ?() {
                Navigator.pushNamed(context, Routes.paymentGatewayScreen,arguments: {
                  "total_price" :totalPrice,
                  "cart_list" : cartList,
                  "user" :user
                });
                } :null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFE5983D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
              child: Text(
                "Continue",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 15),
          Align(
            alignment: Alignment.center,
            child: Text(
              "OR",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: totalPrice >0 ?() => showParentDetailsDialog(context,totalPrice) :null,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Color(0xFFE5983D)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
              child: Text(
                "Ask parent to buy",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE5983D),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

/*  void showParentDetailsDialog(BuildContext context, int totalPrice) {
     TextEditingController emailController = TextEditingController();
     TextEditingController mobileController = TextEditingController();

     showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          content: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Please share your parent details",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                SizedBox(height: 10),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: "Enter parent Email ID",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: mobileController,
                  decoration: InputDecoration(
                    hintText: "Enter parent Mobile No.",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 15),
                Column(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black54),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Radio(
                            value: 1,
                            groupValue: _selectedOption,
                            onChanged: (value) {
                              setState(() {
                                _selectedOption = value as int;
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              "Send parent the direct payment link.",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "OR",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    SizedBox(height: 10),
                    Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black54),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Radio(
                            value: 2,
                            groupValue: _selectedOption,
                            onChanged: (value) {
                              setState(() {
                                _selectedOption = value as int;
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              "Send parent the link to review the cart and make the payment.",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed:
                        () {
                      if(emailController.text.isValidEmail()){
                        if( isEmpty(mobileController.text)){
                          AppMessage.errorMessage("Please Enter Mobile No");
                        }else if(mobileController.text.trim().length>10){
                          getCartDetails.add(FetchReferedTransactionToParent(
                            context,
                            emailController.text,
                            mobileController.text,
                              pref?.appStoreCardId,
                              _selectedOption,
                              totalPrice

                          ));
                        }else{
                          AppMessage.errorMessage("Mobile No should have 10 digit");
                        }
                      }else{
                        AppMessage.errorMessage("EmailId is inValid");
                      }

                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "Submit",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }*/

  void showParentDetailsDialog(BuildContext context, int totalPrice) {
    TextEditingController emailController = TextEditingController();
    TextEditingController mobileController = TextEditingController();
    int _selectedOption =1; // To manage the selected radio button

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (BuildContext buildContext, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return PopScope(
          canPop: false, // To prevent back button dismissal
          child: Align(
            alignment: Alignment.center,
            child: Material(
              type: MaterialType.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Please share your parent details",
                          style: TextStyle(
                            fontSize: 16, // Increased font size for better readability
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        hintText: "Enter parent Email ID",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: mobileController,
                      decoration: InputDecoration(
                        hintText: "Enter parent Mobile No.",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 15),
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _selectedOption = 1;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: _selectedOption == 1
                                      ? Colors.orange
                                      : Colors.black54),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Radio(
                                  value: 1,
                                  groupValue: _selectedOption,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedOption = value as int;
                                    });
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    "Send parent the direct payment link.",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "OR",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 10),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _selectedOption = 2;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: _selectedOption == 2
                                      ? Colors.orange
                                      : Colors.black54),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Radio(
                                  value: 2,
                                  groupValue: _selectedOption,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedOption = value as int;
                                    });
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    "Send parent the link to review the cart and make the payment.",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if(emailController.text.isValidEmail()){
                            if( isEmpty(mobileController.text)){
                              AppMessage.errorMessage("Please Enter Mobile No");
                            }else if(mobileController.text.trim().length>10){
                              getCartDetails.add(FetchReferedTransactionToParent(
                                  context,
                                  emailController.text,
                                  mobileController.text,
                                  pref?.appStoreCardId,
                                  _selectedOption??1,
                                  totalPrice

                              ));

                            }else{
                              AppMessage.errorMessage("Mobile No should have 10 digit");
                            }
                          }else{
                            AppMessage.errorMessage("EmailId is inValid");
                          }

                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          "Submit",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: child,
        );
      },
    );
  }
}
