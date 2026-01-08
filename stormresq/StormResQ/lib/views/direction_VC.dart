import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart' as poly;
import 'package:stormresq/generated/assets.dart';


class DirectionsScreen extends StatefulWidget {
  final double destLat;
  final double destLng;
  final String destName;

  const DirectionsScreen({
    Key? key,
    required this.destLat,
    required this.destLng,
    required this.destName,
  }) : super(key: key);

  @override
  State<DirectionsScreen> createState() => _DirectionsScreenState();
}

class _DirectionsScreenState extends State<DirectionsScreen> {
  final Completer<GoogleMapController> _controller = Completer();

  Position? currentLocation;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  List<LatLng> polylineCoordinates = [];

  bool isLoading = true;
  // late PolylinePoints polylinePoints;
  final String apiKey = "AIzaSyAYEMM51Za1lrTvquxtA6sq1wXvoImv6no"; // Replace with your API key

  StreamSubscription<Position>? _positionStreamSub;
  late BitmapDescriptor carIcon;
  @override
  void initState() {
    super.initState();
    _loadCarIcon();

    // polylinePoints = PolylinePoints(apiKey: 'AIzaSyD7d1HeksV4CvxJ2TqTRabcusDx3R-5p8Y');
    _loadCarIcon().then((_) => _initLocation());
  }

  Future<void> _loadCarIcon() async {
    carIcon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(48, 48)),
        Assets.icCar);
  }


  @override
  void dispose() {
    _positionStreamSub?.cancel();
    super.dispose();
  }

  Future<void> _initLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    // Get initial position
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (!mounted) return;
    setState(() {
      currentLocation = pos;
    });

    _updateRoute();

    // Listen for location updates
    _positionStreamSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((pos) {
      if (!mounted) return;
      setState(() {
        currentLocation = pos;
      });
      _updateRoute();
    });
  }

  Future<List<LatLng>> fetchPolyline(double startLat, double startLng, double endLat, double endLng) async {
    poly.PolylinePoints polylinePoints = poly.PolylinePoints(apiKey: 'AIzaSyAYEMM51Za1lrTvquxtA6sq1wXvoImv6no');

    poly.RoutesApiRequest request = poly.RoutesApiRequest(
      origin: poly.PointLatLng(startLat, startLng),
      destination: poly.PointLatLng(endLat, endLng),
      travelMode: poly.TravelMode.driving,
      routingPreference: poly.RoutingPreference.trafficAware,
    );

    poly.RoutesApiResponse response =
    await polylinePoints.getRouteBetweenCoordinatesV2(request: request);
    print(response.routes);
    if (response.routes.isNotEmpty) {
      poly.Route route = response.routes.first;

      // Convert polyline points to LatLng for Google Maps
      final points = route.polylinePoints
          ?.map((p) => LatLng(p.latitude, p.longitude))
          .toList() ??
          [];

      return points;
    } else {
      print("No routes found.");
      return [];
    }
  }

  Future<void> _updateRoute() async {
    if (currentLocation == null) return;

    final start = LatLng(currentLocation!.latitude, currentLocation!.longitude);
    final end = LatLng(widget.destLat, widget.destLng);

    // Fetch polyline
    polylineCoordinates =
    await fetchPolyline(start.latitude, start.longitude, end.latitude, end.longitude);

    // Update polylines and markers
    setState(() {
      polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: polylineCoordinates,
          color: Colors.blue,
          width: 6,
        ),
      };

      markers = {
        Marker(
          markerId: const MarkerId('start'),
          position: start,
          icon: carIcon,
          infoWindow: const InfoWindow(title: 'Start'),
        ),
        Marker(
          markerId: const MarkerId('end'),
          position: end,
          infoWindow: InfoWindow(title: widget.destName),
        ),
      };
    });

    final controller = await _controller.future;

    // Animate camera **only if map just loaded**
    if (isLoading) {
      controller.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(min(start.latitude, end.latitude),
                min(start.longitude, end.longitude)),
            northeast: LatLng(max(start.latitude, end.latitude),
                max(start.longitude, end.longitude)),
          ),
          50,
        ),
      );
    } else {
      // Follow driver without zooming out
      controller.animateCamera(
        CameraUpdate.newLatLng(start),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Get Directions')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(currentLocation?.latitude ?? 0, currentLocation?.longitude ?? 0),
              zoom: 14,
            ),
            markers: markers,
            polylines: polylines,
            myLocationEnabled: false,
            onMapCreated: (controller) {
              if (!_controller.isCompleted) _controller.complete(controller);
            },
          ),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
