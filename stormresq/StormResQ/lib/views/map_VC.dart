import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/helpler_classes/common_toast.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stormresq/network/model/rescues_model.dart';
import 'package:stormresq/network/user_preference.dart';
import 'package:geolocator/geolocator.dart';
import 'package:stormresq/views/tabbar.dart';
import 'dart:io';

class MapVc extends StatefulWidget {
  const MapVc({super.key});

  @override
  State<MapVc> createState() => _MapVcState();
}

class _MapVcState extends State<MapVc> {
  final RescueController controller = Get.find<RescueController>();
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _loadCustomMarker();
    // Load assigned rescues when the screen loads
    Future.delayed(Duration.zero, () async {
      await _getCurrentLocation();
      print('happy ');
      print(DbHelper.getUserType());
      print('happy end');
      await controller.loadRescues("Available");
      if (DbHelper.getUserType() == true) {
     //   await controller.loadAllRescues("tab");
      }

      await controller.saveFireBaseToken();
      _setRescueMarkers();
    });
  }

  BitmapDescriptor? customMarker;
  Future<void> _loadCustomMarker() async {
    customMarker = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(30, 30)), // size in logical pixels
      Assets.ic_pin,
    );
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }
    print('test happy1');
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    print('test happy');
    _currentLocation = LatLng(position.latitude, position.longitude);

    // Move the camera to current location
    if (mapController != null) {
      mapController.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLocation!, 14),
      );
    }
  }

  void _setRescueMarkers() {
    final List<RescuesModelBody> rescueList = (DbHelper.getUserType() == true)
        ? controller.rescues
        : controller.rescues;

    Set<Marker> newMarkers = {};

    for (var rescue in rescueList) {
      final lat = double.tryParse(rescue.latitude ?? '');
      final lng = double.tryParse(rescue.longitude ?? '');

      if (lat != null && lng != null) {
        newMarkers.add(
          Marker(
            markerId: MarkerId(rescue.id.toString()),
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(
              title: rescue.phone ?? 'No Address',
              snippet: '${rescue.address}',
              onTap: () {
                print(rescue.status);
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    insetPadding: const EdgeInsets.all(
                      16,
                    ), // margin from screen edges
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: RescueDetailWidget(
                      rescue: rescue,
                      index: rescueList.indexOf(rescue),
                      selectedTab: "Assigned",
                      controller: controller,
                    ),
                  ),
                );
              },
            ),
            icon: customMarker ?? BitmapDescriptor.defaultMarker,
          ),
        );
      }
    }

    setState(() {
      _markers = newMarkers;
    });
  }

  late GoogleMapController mapController;

  final LatLng _center = const LatLng(
    0,
    0,
  ); // Default location (Delhi)
  int selectedIndex = 0;
  bool showingMapView = true;
  Set<Marker> _markers = {};
  //  List<PlaceDetailsModel> placeList = [];

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: (DbHelper.getUserType() == true) ? "" : "",

        showBackButton: false,
        backgroundColor: Colors.transparent,
        action: [
          IconButton(
            icon: Icon(
              showingMapView ? Icons.list_alt_outlined : Icons.map,
              color: Colors.white, // icon color
            ),
            onPressed: () {
              setState(() {
                showingMapView = !showingMapView;
              });
              print("Search tapped");
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all(
                AppColors.buttonColor,
              ), // button background
              shape: WidgetStateProperty.all(
                CircleBorder(), // round shape
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Show + button only when userType is false
          // if (DbHelper.getUserType() == false)
          //   IconButton(
          //     icon: const Icon(Icons.add, color: Colors.white),
          //     onPressed: () {
          //       Get.toNamed(AppRoutes.addRequestScreen);
          //     },
          //     style: ButtonStyle(
          //       backgroundColor: WidgetStateProperty.all(AppColors.buttonColor),
          //       shape: WidgetStateProperty.all(const CircleBorder()),
          //     ),
          //   ),
        ],
      ),
      body: Container(
        width: double.infinity,
        constraints: const BoxConstraints.expand(),
        // decoration: const BoxDecoration(
        //   gradient: LinearGradient(
        //     colors: [Color(0xFF5A788A), Color(0xFF435971)],
        //     begin: Alignment.topLeft,
        //     end: Alignment.bottomRight,
        //   ),
        // ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(top: 0, left: 0, right: 0, bottom: 0),
            child: Stack(
              children: [
                /// 🔹 The Google Map (always visible)
                Positioned.fill(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _currentLocation ?? _center,
                      zoom: 11.0,
                    ),

                    onMapCreated: _onMapCreated,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    markers: _markers,
                    zoomControlsEnabled: true,
                    zoomGesturesEnabled: true,
                    scrollGesturesEnabled: true,
                    tiltGesturesEnabled: true,
                    rotateGesturesEnabled: true,
                  ),
                ),

                /// 🔸 List overlay (conditionally shown when `showingMapView == false`)
                if (!showingMapView)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      color: Colors.white.withOpacity(
                        0.0,
                      ), // Optional: slight transparency
                      padding: const EdgeInsets.all(16),
                      child: Obx(() {
                        return ListView.builder(
                          itemCount: controller
                              .rescues
                              .length, // Replace with actual list length
                          itemBuilder: (context, index) {
                            final rescuessss = controller.rescues[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppTexts(
                                    textValue: controller.formatDate(
                                      rescuessss.created_at ?? '',
                                    ),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      text: "Address:- ",
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Poppins',
                                      ),
                                      children: [
                                        TextSpan(
                                          text: rescuessss?.address ?? '',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            color: Color(0xFF3B83F7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      text: "People:- ",
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Poppins',
                                      ),
                                      children: [
                                        TextSpan(
                                          text: rescuessss.people_count
                                              .toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      text: "Situation:- ",
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Poppins',
                                      ),
                                      children: [
                                        TextSpan(
                                          text: rescuessss.situation ?? '',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      CustomButton(
                                        height: 30,
                                        title: rescuessss.phone ?? '',
                                        btnTextColor: Color(0xFF3B83F7),
                                        btnColor: Colors.transparent,
                                        horizontalPadding: 0,
                                        leading: Image.asset(
                                          Assets.ic_phone,
                                          width: 15,
                                          height: 15,
                                        ),
                                        onTap: () async {
                                          final phone = rescuessss.phone ?? '';
                                          final Uri phoneUri = Uri(
                                            scheme: 'tel',
                                            path: phone,
                                          );

                                          if (await canLaunchUrl(phoneUri)) {
                                            await launchUrl(phoneUri);
                                          } else {
                                            print('Could not launch dialer');
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  if (rescuessss.needs_disabled == 1 ||
                                      rescuessss.needs_pet == 1) ...[
                                    Row(
                                      children: [
                                        if (rescuessss.needs_pet == 1) ...[
                                          CustomButton(
                                            title: "Pet",
                                            btnColor: AppColors.buttonColor.withOpacity(0.3),
                                            btnTextColor: Colors.black,
                                            borderWidth: 1,
                                            borderColor: AppColors.buttonColor,
                                            height: 30,
                                            leading: Image.asset(
                                              Assets.icPet,
                                              width: 20,
                                              height: 20,
                                            ),
                                            onTap: () {

                                            },
                                          ),
                                          SizedBox(width: 15),
                                        ],

                                        if (rescuessss.needs_disabled == 1) ...[
                                          CustomButton(
                                            title: "Disabled",
                                            btnColor: AppColors.buttonColor.withOpacity(0.3),
                                            btnTextColor: Colors.black,
                                            borderWidth: 1,
                                            borderColor: AppColors.buttonColor,
                                            height: 30,
                                            leading: Image.asset(
                                              Assets.icDisabled,
                                              width: 20,
                                              height: 20,
                                            ),
                                            onTap: () {

                                            },
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                  ],

                                  if (DbHelper.getUserType() == true) ...[
                                    Row(
                                      children: [
                                        Expanded(
                                          child: CustomButton(
                                            title: "Assign to me",
                                            btnColor: Color(0xFFFCEED8),
                                            height: 40,
                                            btnTextColor: Color(0xFF8E3B1F),
                                            fontSize: 12,
                                            horizontalPadding: 0,
                                            fontWeight: FontWeight.bold,
                                            onTap: () async {
                                              bool success = await controller
                                                  .rescueAction(
                                                    'Assign',
                                                    rescuessss.id.toString(),
                                                  );
                                              if (success) {
                                                setState(() {
                                                  controller.rescues.removeAt(
                                                    index,
                                                  );
                                                });

                                                Get.dialog(
                                                  AlertDialog(
                                                    title: Text("Success"),
                                                    content: Text("Successfully assigned to you."),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Get.back(); // Close the dialog
                                                          // Navigate to Tabbar with tabIndex 1
                                                          Get.offAll(() => const Tabbar(), arguments: {"tabIndex": 1});
                                                        },
                                                        child: Text("OK"),
                                                      ),
                                                    ],
                                                  ),
                                                  barrierDismissible: false,
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ),
                if (DbHelper.getUserType() == false) ...[
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 20,
                    child: SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        title: 'Request Rescue',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        btnColor: AppColors.buttonColor,
                        onTap: () async {
                          final result = await Get.toNamed(
                            AppRoutes.addRequestScreen,
                          );

                          if (result != null) {
                            Commontoast.showToast(
                              result,
                              isError: false,
                            ); // show here
                            await controller.loadRescues("Available");
                            _setRescueMarkers();
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RescueDetailWidget extends StatefulWidget {
  final RescuesModelBody rescue;
  final int index;
  final String selectedTab;
  final RescueController controller;

  const RescueDetailWidget({
    Key? key,
    required this.rescue,
    required this.index,
    required this.selectedTab,
    required this.controller,
  }) : super(key: key);

  @override
  State<RescueDetailWidget> createState() => _RescueDetailWidgetState();
}

class _RescueDetailWidgetState extends State<RescueDetailWidget> {
  @override
  Widget build(BuildContext context) {
    final rescue = widget.rescue;
    final controller = widget.controller;
    final selectedTab = widget.selectedTab;
    final index = widget.index;

    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.only(bottom: 0),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTexts(
              textValue: controller.formatDate(rescue.created_at ?? ''),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            Text.rich(
              TextSpan(
                text: "Address:- ",
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
                children: [
                  TextSpan(
                    text: rescue?.address ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Color(0xFF3B83F7),
                    ),
                  ),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                text: "People:- ",
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
                children: [
                  TextSpan(
                    text: rescue.people_count.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                text: "Situation:- ",
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
                children: [
                  TextSpan(
                    text: rescue.situation ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                CustomButton(
                  height: 30,
                  title: rescue.phone ?? '',
                  btnTextColor: Color(0xFF3B83F7),
                  btnColor: Colors.transparent,
                  horizontalPadding: 0,
                  leading: Image.asset(Assets.ic_phone, width: 15, height: 15),
                  onTap: () async {
                    final phone = rescue.phone ?? '';
                    final Uri phoneUri = Uri(scheme: 'tel', path: phone);

                    if (await canLaunchUrl(phoneUri)) {
                      await launchUrl(phoneUri);
                    } else {
                      print('Could not launch dialer');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 5),
            if (rescue.needs_disabled == 1 || rescue.needs_pet == 1) ...[
              Row(
                children: [
                  if (rescue.needs_pet == 1) ...[
                    CustomButton(
                      title: "Pet",
                      btnColor: AppColors.buttonColor.withOpacity(0.3),
                      btnTextColor: Colors.black,
                      borderWidth: 1,
                      borderColor: AppColors.buttonColor,
                      height: 30,
                      leading: Image.asset(
                        Assets.icPet,
                        width: 20,
                        height: 20,
                      ),
                      onTap: () {

                      },
                    ),
                    SizedBox(width: 15),
                  ],

                  if (rescue.needs_disabled == 1) ...[
                    CustomButton(
                      title: "Disabled",
                      btnColor: AppColors.buttonColor.withOpacity(0.3),
                      btnTextColor: Colors.black,
                      borderWidth: 1,
                      borderColor: AppColors.buttonColor,
                      height: 30,
                      leading: Image.asset(
                        Assets.icDisabled,
                        width: 20,
                        height: 20,
                      ),
                      onTap: () {

                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
            ],

            if (DbHelper.getUserType() == true) ...[
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      title: (rescue.status == 'pending') ? "Assign to me" :'Assigned' ,
                      btnColor: Color(0xFFFCEED8),
                      height: 40,
                      btnTextColor: Color(0xFF8E3B1F),
                      fontSize: 12,
                      horizontalPadding: 0,
                      fontWeight: FontWeight.bold,
                      onTap: () async {
                        if (rescue.status == 'pending') {

                          bool success = await controller
                              .rescueAction(
                            'Assign',
                            rescue.id.toString(),
                          );
                          if (success) {
                            setState(() {
                              // Make sure RescueController is available
                              if (!Get.isRegistered<RescueController>()) {
                                Get.put(RescueController());
                              }

                              Get.dialog(
                                AlertDialog(
                                  title: Text("Success"),
                                  content: Text("Successfully assigned to you."),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Get.back(); // Close the dialog
                                        // Navigate to Tabbar with tabIndex 1
                                        Get.offAll(() => const Tabbar(), arguments: {"tabIndex": 1});
                                      },
                                      child: Text("OK"),
                                    ),
                                  ],
                                ),
                                barrierDismissible: false,
                              );
                            });
                          }


                        }
                      },
                    ),
                  ),
                ],
              ),

            ],
          ],
        ),
      ),
    );
  }
}
