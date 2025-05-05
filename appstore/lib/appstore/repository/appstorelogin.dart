import 'package:flutter/material.dart';

class AppstoreLogin extends StatefulWidget {
  const AppstoreLogin({super.key});

  @override
  State<AppstoreLogin> createState() => _AppstoreLoginState();
}

class _AppstoreLoginState extends State<AppstoreLogin> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepIndicator(1, "Login", isActive: true),
                _buildStepDivider(),
                _buildStepIndicator(2, "Address"),
                _buildStepDivider(),
                _buildStepIndicator(3, "Confirm"),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              "Login to proceed with your purchase",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            TextField(
              decoration: InputDecoration(
                labelText: "Enter your Email ID",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              decoration: InputDecoration(
                labelText: "Enter your Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                onPressed: () {},
                child: const Text(
                  "Login",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
// New Account Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                onPressed: () {},
                child: const Text(
                  "I'm new here. Create my Account",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildStepIndicator(int step, String label, {bool isActive = false}) {
  return Column(
    children: [
      CircleAvatar(
        radius: 16,
        backgroundColor: isActive ? Colors.blue : Colors.grey,
        child: Text(
          step.toString(),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(fontSize: 12)),
    ],
  );
}

Widget _buildStepDivider() {
  return Container(
    width: 40,
    height: 2,
    color: Colors.grey,
  );
}
