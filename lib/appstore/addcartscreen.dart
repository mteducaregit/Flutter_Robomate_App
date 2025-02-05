import 'package:flutter/material.dart';

class Addcartscreen extends StatefulWidget {
  const Addcartscreen({super.key});

  @override
  State<Addcartscreen> createState() => _AddcartscreenState();
}

class _AddcartscreenState extends State<Addcartscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart,
              size: 50.0,
              color: Colors.black,
            ),
            SizedBox(
              height: 10.0,
            ),
            Text(
              "There are no items in this cart.",
              style: TextStyle(fontSize: 16.0, color: Colors.black),
            )
          ],
        ),
      ),
    );
  }
}
