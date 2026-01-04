import 'package:flutter/material.dart';

class InfoScreen2 extends StatelessWidget {
  const InfoScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        child: Column(
          spacing: 15,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/Page 2.png"),
            Text(
              "Confirm Your Driver",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
            ),
            Text(
              "Huge Driver Network helps you find\ncomfortable,safe and cheap ride.",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
