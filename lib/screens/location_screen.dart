import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:newproject/controllers/location_screen_controller.dart';
import 'package:newproject/screens/signupScreen.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final LocationScreenController locationController = Get.put(LocationScreenController());

    return Scaffold(
      body: Container(
        width: double.infinity,
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height*0.1,
            ),
            SizedBox(
              width: double.infinity,
              child: Image.asset("assets/images/location_page.png"),
            ),
            Text(
              "Hi, nice to meet you!",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            Text(
              "Choose your location to start find\ndrives around you.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                    await locationController.fetchAndStoreLocation(context);
                    Get.to(SignupScreen());
                    print("lat : ${locationController.currentPosition!.latitude} ...... long : ${locationController.currentPosition!.longitude}");
              },
              icon: Icon(Icons.navigation, color: Color(0xFF00C98D)),
              label: Text(
                'Use current location',
                style: TextStyle(
                  color: Color(0xFF00C98D),
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Color(0xFF00C98D), width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
