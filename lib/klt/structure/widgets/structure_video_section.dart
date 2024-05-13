import 'package:flutter/material.dart';

class StructureVideoSection extends StatelessWidget{
  const StructureVideoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: Container(
        width: double.maxFinite,
        color: Colors.red,
        child: const Center(child: Text("Video View")),
      ),
    );
  }

}