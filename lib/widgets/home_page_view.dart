import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';

import '../controllers/home_controller.dart';
import '../utils/map_utils.dart';
import '../utils/constants.dart';
import '../models/fountain.dart';
import 'custom_map.dart';
import 'floating_button_island.dart';
import 'fountain_cards.dart';
import 'fountain_sheet.dart';
import 'navigation_overview.dart';
import 'navigation_view.dart';
import 'add_fountain.dart';
import 'custom_icons.dart';
import 'arrival_notification.dart';

class HomePageView extends StatelessWidget {
  final LatLng userLocation;
  final AnimatedMapController mapController;
  final bool isMapReady;
  final bool isTrackingUser;
  final List<Fountain> fountains;
  final VoidCallback onMapReady;
  final VoidCallback onMapInteraction;
  final VoidCallback onReposition;
  final VoidCallback? onEnableTracking;

  const HomePageView({
    super.key,
    required this.userLocation,
    required this.mapController,
    required this.isMapReady,
    required this.isTrackingUser,
    required this.fountains,
    required this.onMapReady,
    required this.onMapInteraction,
    required this.onReposition,
    this.onEnableTracking,
  });

  Widget _buildMap(BuildContext context, HomeController controller) {
    return Container(
      color: const Color.fromARGB(255, 34, 34, 34),
      child: CustomMap(
        routePoints: controller.routePoints,
        center: MapUtils.getOffsetLocationForZoom(
          userLocation,
          MapConstants.defaultZoom,
        ),
        markers: [
          // Fountain markers first (rendered underneath)
          ...fountains.map((fountain) {
            return Marker(
              point: LatLng(fountain.latitude, fountain.longitude),
              width: 37,
              height: 50,
              child: GestureDetector(
                onTap: () {
                  controller.showFountainDetails(fountain);

                  if (isMapReady) {
                    final offsetFountain = MapUtils.getOffsetLocationForZoom(
                      LatLng(fountain.latitude, fountain.longitude),
                      MapConstants.defaultZoom,
                      offsetPixels: -170,
                    );
                    mapController.animateTo(
                      dest: offsetFountain,
                      zoom: MapConstants.defaultZoom,
                      rotation: 0.0,
                      duration: const Duration(
                        milliseconds: MapConstants.mapTransitionDuration,
                      ),
                    );
                  }
                },
                child:
                    fountain.isWorking
                        ? CustomIcons.goodFountainIcon()
                        : CustomIcons.faultyFountainIcon(),
              ),
            );
          }),
          // User marker last (rendered on top)
          Marker(
            point: userLocation,
            width: 60,
            height: 60,
            child: CustomIcons.userIcon(),
          ),
        ],
        styleUrl: MapConstants.styleUrl,
        apiKey: MapConstants.apiKey,
        mapController: mapController.mapController,
        onMapInteraction: () {
          onMapInteraction();
          controller.closeButtonLabels(); // Close labels on map interaction
        },
        onMapReady: onMapReady,
      ),
    );
  }

  void _showTopSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
          )
          ),
        backgroundColor: const Color.fromARGB(255, 34, 34, 34),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).size.height - 170,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildFloatingButtons(
    BuildContext context,
    HomeController controller,
  ) {
    // Only show when no overlays are active
    final show =
        !(controller.showNearbyFountains ||
            controller.showFountainSheet ||
            controller.showNavigationOverview ||
            controller.showNavigation ||
            controller.showAddFountain);

    return AnimatedOpacity(
      opacity: show ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: IgnorePointer(
        ignoring: !show,
        child: Stack(
          children: [
            FloatingButtonIsland(
              showButtonLabels: controller.showButtonLabels,
              userLocation: userLocation,
              mapController: mapController.mapController,
              onToggleNearbyFountains: () {
                controller.showNearbyFountains =
                    !controller.showNearbyFountains;
                controller.updateData();
              },
              onReposition: onReposition,
              onAddFountain: () {
                onMapInteraction();
                controller.startAddingFountain();

                if (isMapReady) {
                  mapController.animateTo(
                    dest: mapController.mapController.camera.center,
                    zoom: MapConstants.addFountainZoom,
                    rotation: 0.0,
                    duration: const Duration(
                      milliseconds: MapConstants.mapTransitionDuration,
                    ),
                    curve: Curves.easeInOut,
                  );
                }
              },
              onToggleButtonLabels: controller.toggleButtonLabels,
              onCloseLabels: controller.closeButtonLabels,
            ),

            Positioned(
              bottom: 50,
              left: 30,
              child: FloatingActionButton(
                heroTag: "left_fab",
                onPressed: controller.toggleButtonLabels,
                backgroundColor: const Color.fromARGB(255, 34, 34, 34),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.info),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFountainCards(BuildContext context, HomeController controller) {
    final show =
        controller.showNearbyFountains &&
        !controller.showFountainSheet &&
        !controller.showAddFountain;

    return AnimatedSlide(
      offset: show ? Offset.zero : const Offset(0, 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: show ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: IgnorePointer(
          ignoring: !show,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: MediaQuery.of(context).size.height * 0.6,
                child: IgnorePointer(
                  ignoring: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Color(0xD9000000), // 85% black
                          Color(0x8C000000), // 55% black
                          Color(0x40000000), // 25% black
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.35, 0.65, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 50,
                child: GestureDetector(
                  onVerticalDragUpdate: (details) {
                    if (details.primaryDelta != null &&
                        details.primaryDelta! > 12) {
                      controller.showNearbyFountains = false;
                      controller.updateData();
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 38.0, bottom: 12.0),
                        child: Text(
                          "Working fountains near you:",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      FountainCards(
                        fountains: fountains,
                        userLocation: userLocation,
                        onFountainTap: (fountain) {
                          controller.showFountainDetails(fountain);

                          if (isMapReady) {
                            final offsetFountain =
                                MapUtils.getOffsetLocationForZoom(
                                  LatLng(fountain.latitude, fountain.longitude),
                                  MapConstants.defaultZoom,
                                  offsetPixels: -170,
                                );

                            mapController.animateTo(
                              dest: offsetFountain,
                              zoom: MapConstants.addFountainZoom,
                              rotation: 0.0,
                              duration: const Duration(
                                milliseconds:
                                    MapConstants.mapTransitionDuration,
                              ),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFountainSheet(BuildContext context, HomeController controller) {
    final show =
        controller.showFountainSheet && controller.selectedFountain != null;

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedSlide(
        offset: show ? Offset.zero : const Offset(0, 1), // Slide up from bottom
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: show ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: IgnorePointer(
            ignoring: !show,
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.primaryDelta != null &&
                    details.primaryDelta! > 12) {
                  controller.closeFountainSheet();
                }
              },
              child:
                  show && controller.selectedFountain != null
                      ? FountainSheet(
                        fountain: controller.selectedFountain!,
                        onClose: controller.closeFountainSheet,
                        onStatusChanged: (bool isWorking) {
                          controller.updateFountainStatus(isWorking, fountains);
                          _showTopSnackBar(
                            context,
                            "Fountain status updated to ${isWorking ? 'Good' : 'Faulty'}",
                          );
                        },
                        onChangeLocation: () {
                          controller.startModifyingFountain(
                            controller.selectedFountain!,
                          );

                          if (isMapReady) {
                            final offsetFountain = MapUtils.getOffsetLocation(
                              LatLng(
                                controller.selectedFountain!.latitude,
                                controller.selectedFountain!.longitude,
                              ),
                              mapController.mapController,
                            );
                            mapController.animateTo(
                              dest: offsetFountain,
                              zoom: MapConstants.defaultZoom,
                              rotation: 0.0,
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeInOut,
                            );
                          }
                        },

                        onDelete: () {
                          controller.deleteFountain(fountains);
                          _showTopSnackBar(context, "Fountain deleted successfully");
                        },
                        onDirections: () async {
                          await controller.updateRoute(
                            userLocation,
                            controller.selectedFountain!,
                          );

                          // Fallback points if API failed
                          final points =
                              controller.routePoints.isNotEmpty
                                  ? controller.routePoints
                                  : [
                                    userLocation,
                                    LatLng(
                                      controller.selectedFountain!.latitude,
                                      controller.selectedFountain!.longitude,
                                    ),
                                  ];

                          if (points.length == 1) {
                            // Single point fallback
                            mapController.animateTo(
                              dest: points.first,
                              zoom: 17.0,
                              rotation: 0.0,
                              duration: const Duration(
                                milliseconds:
                                    MapConstants.mapTransitionDuration,
                              ),
                              curve: Curves.easeInOut,
                            );
                            controller.showNavigationOverviewScreen();
                            return;
                          }

                          // Build bounds
                          final bounds = LatLngBounds.fromPoints(points);

                          //extra bottom padding for widgets
                          const bottomSheetApproxHeight = 240.0; 

                          // Use CameraFit API
                          final cameraFit = CameraFit.bounds(
                            bounds: bounds,
                            padding: EdgeInsets.fromLTRB(
                              50, // left
                              150, // top
                              50, // right
                              50 + (bottomSheetApproxHeight),
                            ),
                          );

                          final fitted = cameraFit.fit(
                            mapController.mapController.camera,
                          );

                          mapController.animateTo(
                            dest: fitted.center,
                            zoom: fitted.zoom,
                            rotation: 0.0,
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.fastOutSlowIn,
                          );

                          controller.showNavigationOverviewScreen();
                        },
                      )
                      : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationOverview(BuildContext context, HomeController controller) {
  final show = controller.showNavigationOverview &&
      controller.selectedFountain != null &&
      controller.routeDistance != null &&
      controller.routeDuration != null;

  return Positioned(
    left: 0,
    right: 0,
    bottom: 0,
    child: AnimatedSlide(
      offset: show ? Offset.zero : const Offset(0, 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: show ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: IgnorePointer(
          ignoring: !show,
          child: show
              ? NavigationOverview(
                  fountain: controller.selectedFountain!,
                  distanceMeters: controller.routeDistance!,
                  durationSeconds: controller.routeDuration!.toInt().round(),
                  userLocation: userLocation,
                  onStartNavigation: () {
                    controller.startNavigation();
                    onEnableTracking?.call();

                    if (isMapReady) {
                      mapController.animateTo(
                        dest: userLocation,
                        zoom: MapConstants.defaultZoom,
                        rotation: 0.0,
                        duration: const Duration(
                          milliseconds: MapConstants.mapTransitionDuration,
                        ),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  onBack: () {
                    controller.backToFountainSheet();

                    if (isMapReady && controller.selectedFountain != null) {
                      final offsetFountain = MapUtils.getOffsetLocationForZoom(
                        LatLng(
                          controller.selectedFountain!.latitude,
                          controller.selectedFountain!.longitude,
                        ),
                        MapConstants.defaultZoom,
                        offsetPixels: -170,
                      );

                      mapController.animateTo(
                        dest: offsetFountain,
                        zoom: MapConstants.defaultZoom,
                        rotation: 0.0,
                        duration: const Duration(
                          milliseconds: MapConstants.mapTransitionDuration,
                        ),
                        curve: Curves.easeInOutCubic,
                      );
                    }
                  },
                )
              : const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

  Widget _buildNavigationView(BuildContext context, HomeController controller) {

    final show = controller.showNavigation && !controller.hasArrivedAtFountain;


    return Positioned(
      left: 16,
      right: 16,
      bottom: 50,
      child: AnimatedSlide(
        offset: show ? Offset.zero : const Offset(0, 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: show ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: !show,
            child: NavigationView(
              steps: controller.routeSteps,
              routePoints: controller.routePoints,
              totalDistance: controller.routeDistance ?? 0.0,
              totalDuration: controller.routeDuration ?? 0.0,
              userLocation: userLocation,
              onExit: () {
                controller.exitNavigation();
            
                if (isMapReady && controller.selectedFountain != null) {
                  final offsetFountain = MapUtils.getOffsetLocationForZoom(
                    LatLng(
                      controller.selectedFountain!.latitude,
                      controller.selectedFountain!.longitude,
                    ),
                    MapConstants.defaultZoom,
                    offsetPixels: -170,
                  );
            
                  mapController.animateTo(
                    dest: offsetFountain,
                    zoom: MapConstants.addFountainZoom,
                    rotation: 0.0,
                    duration: const Duration(
                      milliseconds: MapConstants.mapTransitionDuration,
                    ),
                    curve: Curves.easeInOut,
                  );
                }
              },
              onReposition: onReposition,
              onLocationUpdate: (LatLng newLocation) {
                if (isMapReady && isTrackingUser) {
                  mapController.animateTo(
                    dest: newLocation,
                    zoom: mapController.mapController.camera.zoom,
                    rotation:
                        Provider.of<HomeController>(
                          context,
                          listen: false,
                        ).currentHeading,
                    duration: const Duration(
                      milliseconds: MapConstants.mapTransitionDuration,
                    ),
                    curve: Curves.easeOut,
                  );
                }
              },
              onMapInteraction: onMapInteraction,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArrivalNotification(BuildContext context, HomeController controller) {
    final fountain = controller.selectedFountain;
    final show = controller.hasArrivedAtFountain && controller.selectedFountain != null;

    if (!show || fountain == null) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: 16,
      right: 16,
      bottom: 50,
      child: AnimatedSlide(
        offset: show ? Offset.zero : const Offset(0, 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: show ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: !show,
            child: ArrivalNotification(
              fountain: fountain,
              onBackToFountainSheet: () {
                controller.completeArrival();
            
                if (isMapReady) {
                  final offsetFountain = MapUtils.getOffsetLocation(
                    LatLng(fountain.latitude, fountain.longitude),
                    mapController.mapController,
                  );
                  mapController.animateTo(
                    dest: offsetFountain,
                    zoom: 17.0,
                    rotation: 0.0,
                    duration: const Duration(
                      milliseconds: MapConstants.mapTransitionDuration,
                    ),
                    curve: Curves.easeInOut,
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddFountain(BuildContext context, HomeController controller) {
    return AddFountain(
      show: controller.showAddFountain,
      onCancel: controller.cancelAddFountain,
      onDone: () async {
        final crosshairLocation = MapUtils.getCrosshairLocation(
          mapController.mapController,
        );
        if (controller.isModifyingFountain &&
            controller.fountainToModify != null) {
          try {
            await controller.modifyFountainLocation(
              controller.fountainToModify!,
              crosshairLocation,
              fountains,
            );
            _showTopSnackBar(context, "Fountain location and name updated!");
          } catch (e) {
            _showTopSnackBar(context, "Location updated, but couldn't update name: $e");
          }
        } else {
          controller
              .addNewFountain(crosshairLocation, fountains)
              .then((_) {
                _showTopSnackBar(context, "New fountain added!");
              })
              .catchError((e) {
                _showTopSnackBar(context, "Error adding fountain: $e");
              });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeController>(
      // listens for changes in the controller
      builder: (context, controller, child) {
        return Stack(
          children: [
            _buildMap(context, controller),
            _buildFloatingButtons(context, controller),
            _buildFountainCards(context, controller),
            _buildFountainSheet(context, controller),
            _buildNavigationOverview(context, controller),
            _buildNavigationView(context, controller),
            _buildAddFountain(context, controller),
            _buildArrivalNotification(context, controller),
          ],
        );
      },
    );
  }
}
