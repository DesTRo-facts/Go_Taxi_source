import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class DriverController extends GetxController {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final carTypeController = TextEditingController();
  final carNameController = TextEditingController();
  final plateNumberController = TextEditingController();

  List<File> licenseImages = [];
  List<File> carImages = [];
  bool isLoading = false;

  final picker = ImagePicker();

  Future<void> pickLicenseImages() async {
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      licenseImages = pickedFiles.map((e) => File(e.path)).toList();
      update();
    }
  }

  Future<void> pickCarImages() async {
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      carImages = pickedFiles.map((e) => File(e.path)).toList();
      update();
    }
  }

  Future<String> uploadToCloudinary(File file) async {
    const uploadPreset = "GoTaxi";
    final url = Uri.parse("https://api.cloudinary.com/v1_1/drmsyfp0c/image/upload");

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final res = await request.send();
    final resBody = await res.stream.bytesToString();

    if (res.statusCode == 200) {
      final data = json.decode(resBody);
      return data['secure_url'];
    } else {
      throw Exception('Failed to upload image');
    }
  }

  Future<void> submitDriverRegistration() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    isLoading = true;
    update();

    try {
      List<String> licenseUrls = [];
      List<String> carUrls = [];

      for (var file in licenseImages) {
        licenseUrls.add(await uploadToCloudinary(file));
      }
      for (var file in carImages) {
        carUrls.add(await uploadToCloudinary(file));
      }

      await FirebaseFirestore.instance.collection('drivers').doc(uid).set({
        'name': nameController.text,
        'phone': phoneController.text,
        'carType': carTypeController.text,
        'carName': carNameController.text,
        'plateNumber': plateNumberController.text,
        'licenseImages': licenseUrls,
        'carImages': carUrls,
        'uid': uid,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });


      Get.snackbar("Success", "Driver registration completed");
    } catch (e) {
      Get.snackbar("Error", "Failed to register: $e");
    } finally {
      isLoading = false;
      update();
    }
  }
}
