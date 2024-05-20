import 'package:flutter/material.dart';

class CustomTabPage extends StatefulWidget {
  final String title;
  final IconData icon;

  const CustomTabPage({Key? key, required this.title, required this.icon}) : super(key: key);

  @override
  State<CustomTabPage> createState() => _CustomTabPageState();
}

class _CustomTabPageState extends State<CustomTabPage> {
  bool isSelected = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isSelected = !isSelected;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[100] : null,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          children: [
            Icon(widget.icon),
            const SizedBox(width: 8.0),
            Text(widget.title),
          ],
        ),
      ),
    );
  }
}