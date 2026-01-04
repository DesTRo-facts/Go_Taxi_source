import 'package:flutter/material.dart';

class InfoScreen1 extends StatelessWidget {
  const InfoScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        child: Column(
          spacing: 15,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/Page 1.png"),
            Text(
              "Request Ride",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
            ),
            Text("Request a ride get picked by a\nnearby community driver.",textAlign: TextAlign.center,),
          ],
        ),
      ),
    );
  }
}
