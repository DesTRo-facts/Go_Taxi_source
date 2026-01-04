import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/home_screen_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocationController>(
      init: LocationController(),
      builder: (controller) {
        if (controller.currentLocation == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Ride Booking and Tracking')),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: controller.startLocationController
                      ..text = 'Current Location',
                    decoration: const InputDecoration(
                      labelText: 'Start Location',
                      prefixIcon: Icon(Icons.my_location),
                    ),
                    readOnly: true,
                  ),

                  if (controller.startLocationSuggestions.isNotEmpty)
                    Container(
                      color: Colors.white,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.startLocationSuggestions.length,
                        itemBuilder: (context, index) {
                          final place = controller.startLocationSuggestions[index];
                          return ListTile(
                            title: Text(place.name),
                            onTap: () => controller.selectStartLocation(place),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller.destinationController,
                    decoration: const InputDecoration(labelText: 'Destination Location'),
                    onChanged: controller.searchDestinationLocation,
                  ),
                  if (controller.destinationSuggestions.isNotEmpty)
                    Container(
                      color: Colors.white,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.destinationSuggestions.length,
                        itemBuilder: (context, index) {
                          final place = controller.destinationSuggestions[index];
                          return ListTile(
                            title: Text(place.name),
                            onTap: () => controller.selectDestinationLocation(place),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // ElevatedButton(
                      //   onPressed: controller.startLiveTracking,
                      //   child: const Text('Start Tracking'),
                      // ),
                      ElevatedButton(
                        onPressed: controller.recenterMap,
                        child: const Text('Recenter'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: FlutterMap(
                      mapController: controller.mapController,
                      options: MapOptions(
                        initialCenter: controller.currentLocation!,
                        initialZoom: 15,
                        keepAlive: true,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c'],
                        ),
                        MarkerLayer(markers: controller.getMarkers()),
                        controller.getRoutePolyline(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    color: const Color(0xff4CE5B1),
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (controller.isRideRequested && !controller.isTracking)
                          const Text(
                            'Waiting for driver to accept...',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          )
                        else if (controller.isTracking)
                          const Text(
                            'Ride in progress...',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Ready to Book?',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: (controller.startLocation != null &&
                                    controller.destinationLocation != null &&
                                    controller.routePoints.isNotEmpty)
                                    ? controller.bookRide
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xff4CE5B1),
                                ),
                                child: const Text('Book Ride'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
