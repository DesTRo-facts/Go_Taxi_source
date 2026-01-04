import 'package:flutter/material.dart';
import 'package:newproject/custom_widgets/custom_button.dart';
import 'package:newproject/screens/location_screen.dart';

class InfoScreen3 extends StatelessWidget {
  const InfoScreen3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        child: Column(
          children: [
            Flexible(
              flex: 9,
              child: Column(
                spacing: 15,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 65),
                  Image.asset("assets/images/Page 3.png"),
                  Text(
                    "Track Your Ride",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                  ),
                  Text(
                    "Know your driver in advance and be\nable to view current location in realtime\non the map.",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Flexible(
              flex: 1,
              child: CustomButton(
                text: "Get Started !",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LocationScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
