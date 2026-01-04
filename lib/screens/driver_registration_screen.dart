import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newproject/screens/driver_homescreen.dart';
import '../controllers/driver_controller.dart';

class DriverRegistrationScreen extends StatelessWidget {
  const DriverRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DriverController>(
      init: DriverController(),
      builder: (controller) => Scaffold(
        appBar: AppBar(title: const Text("Driver Registration")),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(controller: controller.nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: controller.phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
              TextField(controller: controller.carTypeController, decoration: const InputDecoration(labelText: 'Car Type')),
              TextField(controller: controller.carNameController, decoration: const InputDecoration(labelText: 'Car Name')),
              TextField(controller: controller.plateNumberController, decoration: const InputDecoration(labelText: 'Plate Number')),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("License Photos"),
                  TextButton(onPressed: controller.pickLicenseImages, child: const Text("Pick Images")),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.licenseImages.map((file) {
                  return Image.file(file, width: 100, height: 100, fit: BoxFit.cover);
                }).toList(),
              ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Car Photos"),
                  TextButton(onPressed: controller.pickCarImages, child: const Text("Pick Images")),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.carImages.map((file) {
                  return Image.file(file, width: 100, height: 100, fit: BoxFit.cover);
                }).toList(),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed:()async{
                  await controller.submitDriverRegistration();
                  Get.to(()=>DriverHomeScreen());
                  },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff4CE5B1)),
                child: const Text("Submit Registration"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
