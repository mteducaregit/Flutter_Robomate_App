import 'package:flutter/material.dart';
import 'package:location/location.dart' as loc;
import 'package:geocoding/geocoding.dart';

class LocationService {
  loc.Location location = loc.Location();  // Use the prefix here
  late bool _serviceEnabled;
  late loc.PermissionStatus _permissionGranted;
  late loc.LocationData _locationData;

  Future<String?> getLocation() async {
    // Check if location services are enabled
    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();

    }

    // Check if permission is granted
    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == loc.PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();

    }
    // Get the location
    _locationData = await location.getLocation();

    if (_locationData != null) {
     return  await getCityName(_locationData.latitude!, _locationData.longitude!);
    }
  }

  Future<String?> getCityName(double latitude, double longitude) async {
    try {


      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        String cityName = placemarks[0].locality ?? "Unknown";
        print("City Name: $cityName");
         return cityName;
      }
    } catch (e) {
      print("Error retrieving city name: $e");
    }
  }
}