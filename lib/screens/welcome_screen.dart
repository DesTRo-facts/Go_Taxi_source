import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newproject/auth/navigation_filter.dart';
import 'package:newproject/controllers/login_controller.dart';

import 'package:newproject/screens/home_screen.dart';
import 'package:newproject/screens/signupScreen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    LoginScreenController controller = Get.put(LoginScreenController());

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text("GoTaxi", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: Color(0xff4CE5B1)),
                child: Text(
                  'Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.drive_eta),
                title: const Text('Driver'),
                onTap: () {
                  Get.to(()=>DriverNavigationFilter());
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () async{
                 await controller.signOut();
                  Get.to(SignupScreen());
                },
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              height: screenHeight * 0.25,
              width: double.infinity,
              color: const Color(0xff4CE5B1),
              child: Center(child: Image.asset("assets/images/Logo.png")),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children:  [
                        Text(
                          'Your Journey, Our Passion',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Safe. Reliable. Convenient. Book your next ride with us and experience excellence.',
                          style: TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        Image.asset("assets/images/cars-1-removebg-preview.png"),
                      ],
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff4CE5B1),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Get.to(()=>HomeScreen());
                        },
                        child: const Text(
                          'Book a Ride',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
