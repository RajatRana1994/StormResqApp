import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


class LocationService {
  LocationService._privateConstructor();
  static final LocationService instance = LocationService._privateConstructor();

  final _firestore = FirebaseFirestore.instance;
  StreamSubscription<Position>? _positionStream;

  Stream<Position> getPositionStream({int distanceFilter = 10}) {
    LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  Future<void> startLocationUpdates(String userId) async {
    await _positionStream?.cancel();

    LocationSettings locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {

        _firestore.collection('locations').doc(currentUser.uid).set({
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      // _firestore.collection('locations').doc(userId).set({
      //   'latitude': position.latitude,
      //   'longitude': position.longitude,
      //   'timestamp': FieldValue.serverTimestamp(),
      // }, SetOptions(merge: true));
    });
  }

  Future<void> stopLocationUpdates() async {
    await _positionStream?.cancel();
    _positionStream = null;
  }
}