import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import '../controllers/home_screen_controller.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocationController>(
      init: LocationController(),
      builder: (controller) {
        // Show loading spinner if driver info is loading
        if (controller.driverLoading || controller.currentLocation == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Show pending status dialog
        if (controller.driverStatus == 'pending') {
          Future.microtask(() {
            if (context.mounted) {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Approval Pending'),
                  content: const Text('Your driver profile is still under review.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }
          });

          return Scaffold(
            appBar: AppBar(
              title: const Text('Driver Dashboard'),
            ),
            body: const Center(
              child: Text('Status: Pending Approval'),
            ),
          );
        }

        // Render full UI for accepted drivers
        return Scaffold(
          appBar: AppBar(
            title: Text(
              controller.driverName != null
                  ? 'Welcome, ${controller.driverName!}'
                  : 'Driver Dashboard',
            ),
            actions: [
              if (controller.driverStatus != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Center(
                    child: Text(
                      'Status: ${controller.driverStatus!}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
          body: Stack(
            children: [
              FlutterMap(
                mapController: controller.mapController,
                options: MapOptions(
                  initialCenter: controller.currentLocation!,
                  initialZoom: 15,
                  keepAlive: true,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                  ),
                  MarkerLayer(markers: controller.getMarkers()),
                  controller.getRoutePolyline(),
                ],
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: controller.isTracking || controller.currentRideId == null
                          ? null
                          : () {
                        controller.onDriverStartedRide(controller.currentRideId!);
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start Ride'),
                    ),

                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: controller.recenterMap,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Recenter'),
                    ),
                    const SizedBox(height: 10),
                    if (controller.isWaitingForDriver && controller.currentRideId != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          final driverId = controller.getCurrentDriverId(); // Define this
                          controller.onDriverAcceptedRide(
                            driverId,
                            controller.currentRideId!,
                          );
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Accept Ride'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    if (controller.isTracking && controller.currentRideId != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          controller.onDriverEndedRide(controller.currentRideId!);
                          Get.back();
                        },
                        icon: const Icon(Icons.stop),
                        label: const Text('End Ride'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
