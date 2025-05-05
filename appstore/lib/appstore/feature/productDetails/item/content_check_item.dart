import 'package:flutter/material.dart';
import 'package:mtcomman/theme/themes.dart';

import '../product_model.dart';

class ContentCheckItem extends StatelessWidget {
  ProductPlanDetails product;
   ContentCheckItem({super.key , required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      color: Colors.white,
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child:
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.planName,
          overflow: TextOverflow.ellipsis,
              style: PoppinsTextStyle.bold(
                  color: Colors.black,
                  )
                  .size16(),
            ),
            const SizedBox(height: 8),
            Text(product.validityEndDate,
                style: PoppinsTextStyle.regular(
                    color: Colors.grey)
                    .size16()),
            const SizedBox(height: 8),
            Text("Content : ${product.contentMsg}",
                style: PoppinsTextStyle.regular(
                    color: Colors.grey)
                    .size16()
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                    product.planName == "Premium+"
                        ? "v"
                        : "§",
                    style: const TextStyle(
                        fontFamily: 'Robo',
                        fontSize: 20,
                        color: Colors.grey)),
                const SizedBox(width: 8),
                Text(
                    product.planName == "Premium+"
                        ? 'Offline'
                        : 'Online',
                    style: PoppinsTextStyle.regular(
                        color: Colors.blue)
                        .size16()
                ),
              ],
            ),
            const SizedBox(height: 5),
            Align(
              child:   Container(
                  padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 30),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue, width: 2),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child:Text(
                      "₹ ${product.planPrice}",
                      style: PoppinsTextStyle.regular(
                          color:  Colors.blue
                      )
                          .size18()

                  ) ),
            )
            ,
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Image.asset("assets/images/logo_eduvanz.png" , width: 100,height: 100,),
                SizedBox(width: 16),
                Visibility(
                  visible: product.planPrice >= (product.finServMinAmount ?? 10000),
                  child: Text(
                    product.finServDesc,
                    style: TextStyle(
                        fontSize: 16, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
