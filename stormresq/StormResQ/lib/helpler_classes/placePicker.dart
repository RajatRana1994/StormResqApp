import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

const kGoogleApiKey = "AIzaSyAYEMM51Za1lrTvquxtA6sq1wXvoImv6no"; // Replace with your actual API key

class PlacePickerPage extends StatefulWidget {
  const PlacePickerPage({super.key});

  @override
  State<PlacePickerPage> createState() => _PlacePickerPageState();
}

class _PlacePickerPageState extends State<PlacePickerPage> {
  @override
  void initState() {
    super.initState();
    // Wait for build to complete before showing place picker
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openPlacePicker();
    });
  }

  Future<void> _openPlacePicker() async {
    LocationResult? selectedResult;

    // Request location permission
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
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // Get current position
    Position currentPosition = await Geolocator.getCurrentPosition();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlacePicker(
          apiKey: kGoogleApiKey,
          initialLocation: LatLng(
            currentPosition.latitude,
            currentPosition.longitude,
          ),
          myLocationEnabled: true,
          onPlacePicked: (result) {
            selectedResult = result;
            Navigator.of(context).pop();
          },
        ),
      ),
    );

    if (selectedResult != null) {
      final lat = selectedResult!.latLng?.latitude;
      final lng = selectedResult!.latLng?.longitude;
      final country = selectedResult!.country?.longName ?? '';
      final state = selectedResult!.administrativeAreaLevel1?.longName ?? '';
     // final fullAddress = selectedResult!.formattedAddress ?? '';

      final street = selectedResult!.name ?? '';
      final city = selectedResult!.locality?.longName ?? '';

      final postalCode = selectedResult!.postalCode?.longName ?? '';

      final fullAddress = [
        street,
        city,
        state,
        postalCode,
        country,
      ].where((e) => e.isNotEmpty).join(', ');

      Navigator.pop(context, {
        'lat': lat,
        'lng': lng,
        'country': country,
        'state': state,
        'address': fullAddress,
      });
    } else {
      Navigator.pop(context, null); // Cancelled
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()), // While waiting
    );
  }
}