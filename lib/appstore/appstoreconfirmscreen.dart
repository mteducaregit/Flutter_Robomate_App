import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/cartitem/bloc/cartitem_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/utils/session_manager.dart';

import 'feature/cartitem/bloc/cartitem_event.dart';
import 'feature/cartitem/bloc/cartitem_state.dart';
import 'feature/cartitem/cartitemmodel.dart';

import '../routes/routes.dart';

class AppstoreConfirmScreen extends StatefulWidget {
  const AppstoreConfirmScreen({super.key});

  @override
  State<AppstoreConfirmScreen> createState() => _AppstoreConfirmScreenState();
}

class _AppstoreConfirmScreenState extends State<AppstoreConfirmScreen> {
  late final CartBloc getCartDetails = CartBloc(RoboAppstoreRepository());
  int _selectedOption = 1;

  @override
  void initState() {
    super.initState();
    String userCode = SessionManager.instance.userModel.userCode.toString();
    getCartDetails.add(FetchCartDetails(userCode));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => getCartDetails,
        child: Scaffold(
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
            ),
          ),
          body: BlocBuilder<CartBloc, CartState>(builder: (context, state) {
            if (state is CartLoading) {
              return CircularProgressIndicator();
            } else if (state is CartLoaded) {
              CartItem cart = state.cartItems.first;
              return SafeArea(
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
                            child: Text(cart.productName,
                                //  "Class XII MH Board BEMO. 2024-25",
                                maxLines: 2,
                                style: TextStyle(fontSize: 14)),
                          ),
                          Expanded(
                              child: Text(cart.qty,
                                  style: TextStyle(fontSize: 14))),
                          Expanded(
                            child: Text(cart.price,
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
                      _buildPayment(cart)
                    ],
                  ),
                ),
              );
            } else if (state is CartError) {
              return Center(child: Text(state.message));
            } else {
              return const Center(child: Text("No Data"));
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
        ));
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

  Widget _buildPayment(CartItem cart) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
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
                onPressed: () {},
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
                cart.price,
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
              onPressed: () {
                Navigator.pushNamed(context, Routes.paymentGatewayScreen);
                },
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
              onPressed: () => showParentDetailsDialog(context),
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

  void showParentDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          content: Container(
            height: 500,
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                  decoration: InputDecoration(
                    hintText: "Enter parent Email ID",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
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
                    onPressed: () {},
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
  }
}
