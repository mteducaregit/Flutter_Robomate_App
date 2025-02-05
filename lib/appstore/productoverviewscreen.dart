import 'package:flutter/material.dart';

class ProductOverviewscreen extends StatefulWidget {
  const ProductOverviewscreen({super.key});

  @override
  State<ProductOverviewscreen> createState() => _ProductOverviewscreenState();
}

class _ProductOverviewscreenState extends State<ProductOverviewscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('National Boards / XI-MAIN & ADVANCED'),
        backgroundColor: Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'XI-XII Prime Combo JEE Main and Advanced\nPCM. 2023-25 (2 Yrs)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.start,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(
                  'Covered Chapters and Topics',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
                const SizedBox(height: 16),
                _buildSubjectSection('CHEMISTRY', [
                  'Mole Concept',
                  'Redox Reactions',
                  'Structure of Atom',
                  'Periodic Properties',
                  'Chemical Bonding',
                  'Gaseous State',
                  'S-Block Elements',
                  'Thermodynamics and Thermochemistry',
                  'Chemical Equilibrium',
                  'Ionic Equilibrium',
                  'Environmental Chemistry',
                  'General Organic Chemistry',
                  'Hydrocarbons',
                  'Hydrogen',
                  'P-Block Elements',
                ]),
                const SizedBox(height: 16),
                _buildSubjectSection('PHYSICS', [
                  'Units and Measurements',
                  'Scalars and Vectors',
                  'Basic Mathematical Tools',
                  'Kinematics - 1D',
                  'Kinematics - 2D',
                ]),
              ],
            ),
          ),
          // Price and Bottom Buttons
          Container(
            color: Colors.yellow[100],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price:',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹ 16,500/-',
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
                      onPressed: () {},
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
                        side: BorderSide(color: Colors.orange, width: 2),
                      ),
                      child: Text(
                        'Add to Cart',
                        style: TextStyle(fontSize: 16, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectSection(String subject, List<String> topics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subject,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
        ),
        const SizedBox(height: 8),
        ...topics.map((topic) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                topic,
                style: const TextStyle(fontSize: 14),
              ),
            )),
      ],
    );
  }
}
