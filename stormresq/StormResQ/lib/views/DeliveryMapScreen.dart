import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DeliveryMapScreen extends StatefulWidget {
  @override
  _DeliveryMapScreenState createState() => _DeliveryMapScreenState();
}

class _DeliveryMapScreenState extends State<DeliveryMapScreen> {
  late GoogleMapController mapController;
  final LatLng driverLocation = LatLng(28.6139, 77.2090);

  void _launchGoogleMaps() async {
    final url = Uri.parse('google.navigation:q=${driverLocation.latitude},${driverLocation.longitude}&mode=d');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      // fallback
      final geoUrl = Uri.parse('geo:${driverLocation.latitude},${driverLocation.longitude}');
      await launchUrl(geoUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Delivery Map")),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: driverLocation,
              zoom: 15,
            ),
            markers: {
              Marker(markerId: MarkerId('driver'), position: driverLocation)
            },
            onMapCreated: (controller) => mapController = controller,
            zoomControlsEnabled: false,
            scrollGesturesEnabled: false,
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: _launchGoogleMaps,
              child: Icon(Icons.navigation),
            ),
          ),
        ],
      ),
    );
  }
}
