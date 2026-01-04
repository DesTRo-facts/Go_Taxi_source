import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationScreenController extends GetxController {
  Position? currentPosition;
  Future<void> fetchAndStoreLocation(context) async {

    PermissionStatus permission = await Permission.location.request();

    if (permission.isGranted) {

      bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }
      LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
      );

      currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location permission is required to proceed.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          action: SnackBarAction(
            label: 'Settings',
            textColor: Colors.white,
            onPressed: () => openAppSettings(),
          ),
        ),
      );
    }
  }
}