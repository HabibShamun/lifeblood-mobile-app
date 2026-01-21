import 'package:flutter/material.dart';

class MyActivities extends StatelessWidget {
  final IconData icon;
  final String cardText;
  const MyActivities({super.key, required this.cardText, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        width: 200,
        height: 80,

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Colors.red),
            Text(
              cardText,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
