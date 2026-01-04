import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LocationController extends GetxController {
  final Location _location = Location();
  final MapController mapController = MapController();

  LatLng? currentLocation;
  LatLng? startLocation;
  LatLng? destinationLocation;

  bool isTracking = false;
  bool isRideRequested = false;
  bool isWaitingForDriver = false;

  List<LatLng> routePoints = [];

  TextEditingController startLocationController = TextEditingController();
  TextEditingController destinationController = TextEditingController();

  List<OSMPlace> startLocationSuggestions = [];
  List<OSMPlace> destinationSuggestions = [];

  String? driverName;
  String? driverStatus;
  bool driverLoading = true;
  String? currentRideId;

  @override
  void onInit() {
    super.onInit();
    getInitialLocation();
    fetchDriverStatus();
  }

  Future<void> fetchDriverStatus() async {
    driverLoading = true;
    update();

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        driverStatus = 'unauthenticated';
        driverLoading = false;
        update();
        return;
      }

      final doc = await FirebaseFirestore.instance.collection('drivers').doc(uid).get();
      if (doc.exists) {
        driverName = doc['name'];
        driverStatus = doc['status'];

        final rides = await FirebaseFirestore.instance
            .collection('rides')
            .where('driverId', isEqualTo: '')
            .where('isActive', isEqualTo: false)
            .limit(1)
            .get();

        if (rides.docs.isNotEmpty) {
          final ride = rides.docs.first;
          currentRideId = ride.id;
          destinationLocation = LatLng(
            ride['destinationLocation'].latitude,
            ride['destinationLocation'].longitude,
          );
          isWaitingForDriver = true;
          generateRoute();
        }
      } else {
        driverStatus = 'not_found';
      }
    } catch (e) {
      driverStatus = 'error';
    }

    driverLoading = false;
    update();
  }

  String getCurrentDriverId() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid ?? '';
  }

  Future<void> getInitialLocation() async {
    final serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled && !await _location.requestService()) return;

    var permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    final locData = await _location.getLocation();
    currentLocation = LatLng(locData.latitude!, locData.longitude!);
    startLocation = currentLocation;
    startLocationController.text = 'Current Location';
    update();
  }

  Future<void> searchStartLocation(String query) async {
    startLocationSuggestions = await fetchLocationSuggestions(query);
    update();
  }

  Future<void> searchDestinationLocation(String query) async {
    destinationSuggestions = await fetchLocationSuggestions(query);
    update();
  }

  Future<List<OSMPlace>> fetchLocationSuggestions(String query) async {
    if (query.isEmpty) return [];
    final url = 'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=5&countrycodes=pk&addressdetails=1';
    final response = await http.get(Uri.parse(url), headers: {
      'User-Agent': 'FlutterMapApp'
    });
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<OSMPlace>.from(data.map((f) => OSMPlace(
        name: f['display_name'],
        latLng: LatLng(double.parse(f['lat']), double.parse(f['lon'])),
      )));
    }
    return [];
  }

  void selectStartLocation(OSMPlace place) {
    startLocation = place.latLng;
    startLocationController.text = place.name;
    startLocationSuggestions = [];
    mapController.move(startLocation!, 15);
    generateRoute();
    update();
  }

  void selectDestinationLocation(OSMPlace place) {
    destinationLocation = place.latLng;
    destinationController.text = place.name;
    destinationSuggestions = [];
    mapController.move(destinationLocation!, 15);
    generateRoute();
    update();
  }

  void recenterMap() {
    if (currentLocation != null) {
      mapController.move(currentLocation!, 15);
      update();
    }
  }

  void startLiveTracking() {
    if (isTracking) return;
    isTracking = true;
    _location.onLocationChanged.listen((locData) {
      currentLocation = LatLng(locData.latitude!, locData.longitude!);
      startLocation = currentLocation;
      startLocationController.text = 'Current Location';
      mapController.move(currentLocation!, mapController.camera.zoom);
      generateRoute();
      update();
    });
  }

  Future<void> generateRoute() async {
    if (currentLocation == null || destinationLocation == null) return;

    final url =
        'https://router.project-osrm.org/route/v1/driving/${currentLocation!.longitude},${currentLocation!.latitude};${destinationLocation!.longitude},${destinationLocation!.latitude}?overview=full&geometries=geojson';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;
      routePoints = coords.map((c) => LatLng(c[1], c[0])).toList();
      update();
    }
  }

  Future<void> bookRide() async {
    if (startLocation == null || destinationLocation == null || routePoints.isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final distanceInKm = const Distance().as(LengthUnit.Kilometer, startLocation!, destinationLocation!);
    final fare = (distanceInKm * 100).toInt();

    final rideDoc = FirebaseFirestore.instance.collection('rides').doc();
    await rideDoc.set({
      'rideId': rideDoc.id,
      'userId': uid,
      'driverId': '',
      'isActive': false,
      'fare': fare,
      'rideCompleted': false,
      'startLocation': GeoPoint(startLocation!.latitude, startLocation!.longitude),
      'destinationLocation': GeoPoint(destinationLocation!.latitude, destinationLocation!.longitude),
      'distance': distanceInKm,
      'createdAt': FieldValue.serverTimestamp(),
      'startRide': false,
    });

    currentRideId = rideDoc.id;
    isRideRequested = true;
    isWaitingForDriver = true;

    // ✅ Start listening for ride status
    listenToRideStatus();
    update();
  }

  void onDriverAcceptedRide(String driverId, String rideId) async {
    await FirebaseFirestore.instance.collection('rides').doc(rideId).update({
      'driverId': driverId,
      'isActive': true,
    });
    isWaitingForDriver = false;
    update();
  }

  void onDriverStartedRide(String rideId) async {
    await FirebaseFirestore.instance.collection('rides').doc(rideId).update({
      'startRide': true,
    });
    startLiveTracking();
    update();
  }

  Future<void> onDriverEndedRide(String rideId) async {
    await FirebaseFirestore.instance.collection('rides').doc(rideId).update({
      'isActive': false,
      'startRide': false,
      'rideCompleted': true,
    });
    isTracking = false;
    update();
  }

  void listenToRideStatus() {
    if (currentRideId == null) return;

    FirebaseFirestore.instance.collection('rides').doc(currentRideId!).snapshots().listen((snapshot) {
      final data = snapshot.data();
      if (data == null) return;

      // 🚗 Driver Accepted
      if (data['driverId'] != '' && data['isActive'] == true) {
        if (isWaitingForDriver) {
          isWaitingForDriver = false;
          update();
          Get.snackbar('Driver Accepted', 'Your driver is on the way.', snackPosition: SnackPosition.BOTTOM);
        }
      }

      // 🚀 Ride Started
      if (data['startRide'] == true && !isTracking) {
        startLiveTracking();
        update();
        Get.snackbar('Ride Started', 'Tracking has begun.', snackPosition: SnackPosition.BOTTOM);
      }

      // ✅ Ride Completed
      if (data['rideCompleted'] == true && Get.context != null && !Get.isDialogOpen!) {
        showDialog(
          context: Get.context!,
          builder: (_) => AlertDialog(
            title: const Text('Ride Completed'),
            content: Text('Your ride is complete. Please pay Rs. ${data['fare']}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(Get.context!).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    });
  }

  List<Marker> getMarkers() {
    List<Marker> markers = [];
    if (currentLocation != null) {
      markers.add(Marker(
        width: 40,
        height: 40,
        point: currentLocation!,
        child: const Icon(Icons.my_location, color: Colors.blue, size: 40),
      ));
    }
    if (destinationLocation != null) {
      markers.add(Marker(
        width: 40,
        height: 40,
        point: destinationLocation!,
        child: const Icon(Icons.flag, color: Colors.red, size: 40),
      ));
    }
    return markers;
  }

  PolylineLayer getRoutePolyline() {
    return PolylineLayer(
      polylines: [
        if (routePoints.isNotEmpty)
          Polyline(
            points: routePoints,
            strokeWidth: 4.0,
            color: Colors.blue,
          ),
      ],
    );
  }
}

class OSMPlace {
  final String name;
  final LatLng latLng;

  OSMPlace({required this.name, required this.latLng});
}
