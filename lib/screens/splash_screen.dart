import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:newproject/auth/auth_gate.dart';


class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});



  @override
  Widget build(BuildContext context) {


    return Scaffold(
      backgroundColor: const Color(0xff4CE5B1),
      body: InkWell(
        onTap: () {
         Get.to(()=>AuthGate());
        },
        child: Column(
          spacing: 70,
          // mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // SizedBox(height: 150,),
            Flexible(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                // crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset("assets/images/Logo.png"),
                  Text(
                    "GoTaxi",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(flex: 1, child: Image.asset("assets/images/Group 2.png")),
          ],
        ),
      ),
    );
  }
}
