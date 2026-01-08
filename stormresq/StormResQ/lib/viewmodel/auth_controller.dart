import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math';
import 'package:stormresq/helpler_classes/common_toast.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/network/apiClass/api_call.dart';
import 'package:stormresq/network/user_preference.dart';

import 'package:stormresq/views/initform_VC.dart';
import 'package:stormresq/views/tabbar.dart';
import 'package:stormresq/views/login_VC.dart';
import 'package:stormresq/views/signup_VC.dart';
import 'package:stormresq/views/editprofile_VC.dart';

import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/helpler_classes/util.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

enum Selection { myself, someoneElse }

class AuthController extends GetxController {
  final TextEditingController phone = TextEditingController();
  final TextEditingController peopleCount = TextEditingController();
  final TextEditingController situation = TextEditingController();
  final TextEditingController address = TextEditingController();
  RxString addressString = ''.obs;
  LatLng? _currentLocation;
  Selection helpType = Selection.myself;
  Selection? isTermSelected = Selection.myself;

  RxString isPet = '0'.obs;
  RxString isDisable = '0'.obs;

  set currentLocation(LatLng? location) {
    _currentLocation = location;
  }

  Future<void> getCurrentLocation() async {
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

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    _currentLocation = LatLng(position.latitude, position.longitude);

    // 🔽 Reverse geocoding to get address
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        // Example: set full address in the controller's text field
        addressString.value =
            '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}, ${place.postalCode}';
      }
    } catch (e) {
      print("Error getting address: $e");
    }
  }

  void validateForm() {
    if (addressString.value.isEmpty) {
      Commontoast.showToast('Please enter address');
    } else if (phone.text.isEmpty) {
      Commontoast.showToast('Please enter phone number');
    } else if (peopleCount.text.isEmpty) {
      Commontoast.showToast('Please enter people count');
    } else if (situation.text.isEmpty) {
      Commontoast.showToast('Please enter situation');
    } else if (isTermSelected != Selection.someoneElse) {
      Commontoast.showToast('Please select term & condition');
    } else {
      print(phone.text);
      submitFormApi();
    }
  }

  void submitFormApi() async {
    try {
      print('api Call'); // <--- ADD THIS

      String cleanPhone = phone.text.replaceAll(RegExp(r'[^0-9]'), '');

      var response = await ApiCalls.submitFormApi(
        address: addressString.value,
        lat: _currentLocation!.latitude.toString(),
        lng: _currentLocation!.longitude.toString(),
        phone: cleanPhone,
        people_count: peopleCount.text,
        situation: situation.text,
        is_pet: isPet.value,
        is_disable: isDisable.value,
        helpType: helpType == Selection.someoneElse ? 'someone' : 'myself',
      );

      print('✅ signupApi returned');
      print(response?.message);

      if (response != null) {
        cleanForm();
        //  Get.back();
      }
    } catch (e) {
      print('objectssss');
      Commontoast.showToast('$e');
    }
  }

  void cleanForm() {
    phone.text = '';
    peopleCount.text = '';
    situation.text = '';
    isPet.value = '0';
    isDisable.value = '0';
  }

  final TextEditingController phoneLogin = TextEditingController();
  final TextEditingController passwordLogin = TextEditingController();

  void validateLogin(bool isRescuer) {
    if (phoneLogin.text.isEmpty) {
      Commontoast.showToast('Please enter email address');
    } else if (!GetUtils.isEmail(phoneLogin.text)) {
      Commontoast.showToast('Please enter a valid email');
    } else if (passwordLogin.text.isEmpty) {
      Commontoast.showToast('Please enter password');
    } else {
      loginApi(isRescuer);
    }
  }

  void loginApi(bool isRescuer) async {
    try {
    //  final fcmToken = await FirebaseMessaging.instance.getToken();
      print('Check toke');
     // print(fcmToken);
      var response = await ApiCalls.loginApi(
        phone: phoneLogin.text,
        password: passwordLogin.text,
        isRescuer: isRescuer,
      );

      if (response != null) {
        DbHelper.saveUser(response);
        DbHelper.saveUserToken(response.token ?? '');
        DbHelper.saveUserType(isRescuer);
        DbHelper.saveIsGuest(false);

        ApiCalls.genrateFireBaseToken();

        Get.offAllNamed(AppRoutes.tabScreen);
      }
    } catch (e) {
      print('object');
      Commontoast.showToast('$e');
    }
  }

  final TextEditingController phoneSignup = TextEditingController();
  final TextEditingController firstNameSignup = TextEditingController();
  final TextEditingController lastNameSignup = TextEditingController();
  final TextEditingController emailSignup = TextEditingController();
  final TextEditingController passwordSignup = TextEditingController();
  final TextEditingController peopleCountSignup = TextEditingController();

  void validateSignup(bool isRescuer) {
    if (address.text.isEmpty) {
      Commontoast.showToast('Please enter address');
    } else if (phoneSignup.text.isEmpty) {
      Commontoast.showToast('Please enter phone number');
    } else if (firstNameSignup.text.isEmpty && isRescuer == true) {
      Commontoast.showToast('Please enter first name');
    } else if (firstNameSignup.text.isEmpty && isRescuer == false) {
      Commontoast.showToast('Please enter username');
    } else if (lastNameSignup.text.isEmpty && isRescuer == true) {
      Commontoast.showToast('Please enter last name');
    } else if (emailSignup.text.isEmpty) {
      Commontoast.showToast('Please enter email address');
    } else if (!GetUtils.isEmail(emailSignup.text)) {
      Commontoast.showToast('Please enter a valid email');
    } else if (passwordSignup.text.isEmpty) {
      Commontoast.showToast('Please enter password');
    } else if (isRescuer == false && peopleCountSignup.text == '') {
      Commontoast.showToast('Please enter people count');
    } else {
      signUpApi(isRescuer);
    }
  }

  void signUpApi(bool userType) async {
    try {
      print('⏳ about to call signupApi'); // <--- ADD THIS
      var response = await ApiCalls.signupApi(
        phone: phoneSignup.text,
        firstName: firstNameSignup.text,
        lastName: lastNameSignup.text,
        email: emailSignup.text,
        password: passwordSignup.text,
        address: address.text,
        latitude: _currentLocation!.latitude.toString(),
        longitude: _currentLocation!.longitude.toString(),
        username: firstNameSignup.text,
        userCount: peopleCountSignup.text,
        pets: (isPet.value == '1') ? true : false,
        disabled: (isDisable.value == '1') ? true : false,
        type: userType
      );

      print('✅ signupApi returned');
      print(response?.message);

      if (response != null) {
        cleanSignup();
        //  Get.back();
      }
    } catch (e) {
      print('objectssss');
      Commontoast.showToast('$e');
    }
  }

  void cleanSignup() {
    phoneSignup.text = '';
    firstNameSignup.text = '';
    lastNameSignup.text = '';
    emailSignup.text = '';
    passwordSignup.text = '';
    peopleCountSignup.text = '';
    isPet.value = '0';
    isDisable.value = '0';
  }

  final TextEditingController phoneEditProfile = TextEditingController();
  final TextEditingController firstNameEdit = TextEditingController();
  final TextEditingController lastNameEdit = TextEditingController();
  final TextEditingController passwordEdit = TextEditingController();

  final TextEditingController usernameEdit = TextEditingController();
  final TextEditingController peopleCountEditProfile = TextEditingController();
  final TextEditingController emailEditProfile = TextEditingController();
  final TextEditingController addressEditProfile = TextEditingController();

  RxString isPetEditProfile = '0'.obs;
  RxString isDisableProfile = '0'.obs;
  RxString addressEditProfileString = ''.obs;
  LatLng? _currentLocationEditProfile;

  set currentLocationEditProfile(LatLng? location) {
    _currentLocationEditProfile = location;
  }

  Future<bool> saveFireBaseToken() async {
    try {

      await ApiCalls.saveFireBaseTokenToServer();
    } catch (e) {

    }
    return false;
  }

  void setUpEditProflile() {
    var obj = DbHelper.getUser();

    phoneEditProfile.text = obj?.phone ?? '';
    firstNameEdit.text = obj?.first_name ?? '';
    lastNameEdit.text = obj?.last_name ?? '';

    usernameEdit.text = obj?.name ?? '';
    peopleCountEditProfile.text = (obj?.people_count ?? 0).toString();
    emailEditProfile.text = obj?.email ?? '';
    isPetEditProfile.value = (obj?.pets ?? 0).toString();
    isDisableProfile.value = (obj?.disabled ?? 0).toString();
    addressEditProfileString.value = obj?.address ?? '';
    addressEditProfile.text = obj?.address ?? '';
    _currentLocationEditProfile = LatLng(
      double.tryParse(obj?.latitude ?? '') ?? 0.0,
      double.tryParse(obj?.longitude ?? '') ?? 0.0,
    );
  }

  void validateEditProfile() {
    if (phoneEditProfile.text.isEmpty) {
      Commontoast.showToast('Please enter phone number');
    } else if (firstNameEdit.text.isEmpty && DbHelper.getUserType() == true) {
      Commontoast.showToast('Please enter first name');
    } else if (lastNameEdit.text.isEmpty && DbHelper.getUserType() == true) {
      Commontoast.showToast('Please enter last name');
    } else if (usernameEdit.text.isEmpty && DbHelper.getUserType() == false) {
      Commontoast.showToast('Please enter username');
    } else if (peopleCountEditProfile.text.isEmpty &&
        DbHelper.getUserType() == false) {
      Commontoast.showToast('Please enter people count');
    } else {
      editProfileApi();
    }
  }

  void editProfileApi() async {
    try {
      var response = await ApiCalls.editProfileApi(
        phone: phoneEditProfile.text,
        firstName: firstNameEdit.text,
        lastName: lastNameEdit.text,
        password: passwordEdit.text,
        username: usernameEdit.text,
        peopleCount: peopleCountEditProfile.text,
        address: addressEditProfile.text,
        lat: _currentLocationEditProfile!.latitude.toString(),
        lng: _currentLocationEditProfile!.longitude.toString(),
        ispet: isPetEditProfile.value,
        isDiable: isDisableProfile.value
      );

      print(response?.message);

      if (response != null) {

      }
    } catch (e) {
      print('objectssss');
      Commontoast.showToast('$e');
    }
  }

  Future<bool> logoutApi() async {
    try {
      var response = await ApiCalls.logoutApi();
      if (response != null) {
        DbHelper.saveUserToken('');
        return true;
      }
    } catch (e) {
      Commontoast.showToast('$e');
    }
    return false;
  }

  final TextEditingController forgotPasswordEmail = TextEditingController();

  void validateForgetPassword(bool isRescuer) {
    if (forgotPasswordEmail.text.isEmpty) {
      Commontoast.showToast('Please enter email address');
    } else if (!GetUtils.isEmail(forgotPasswordEmail.text)) {
      Commontoast.showToast('Please enter a valid email');
    } else {
      forgetPasswordApi(isRescuer);
    }
  }

  void forgetPasswordApi(bool isRescuer) async {
    try {
      var response = await ApiCalls.forgetPasswordApiCall(
        email: forgotPasswordEmail.text,
        isRescuer: isRescuer,
      );

      if (response != null) {
        forgotPasswordEmail.text = '';
        // Get.back();
      }
    } catch (e) {
      print('object');
      Commontoast.showToast('$e');
    }
  }




  void setUpAddRequestData() {
    var obj = DbHelper.getUser();

    phone.text = obj?.phone ?? '';
    peopleCount.text = (obj?.people_count ?? 0).toString();

    isPet.value = (obj?.pets ?? 0).toString();
    isDisable.value = (obj?.disabled ?? 0).toString();
    addressEditProfileString.value = obj?.address ?? '';
    addressEditProfile.text = obj?.address ?? '';
    _currentLocationEditProfile = LatLng(
      double.tryParse(obj?.latitude ?? '') ?? 0.0,
      double.tryParse(obj?.longitude ?? '') ?? 0.0,
    );
  }


  void validateRequestForm() {
    if (addressEditProfile.text.isEmpty) {
      Commontoast.showToast('Please enter address');
    } else if (phone.text.isEmpty) {
      Commontoast.showToast('Please enter phone number');
    } else if (peopleCount.text.isEmpty) {
      Commontoast.showToast('Please enter people count');
    } else if (situation.text.isEmpty) {
      Commontoast.showToast('Please enter situation');
    }  else {
      print(phone.text);
      submitRequestApi();
    }
  }

  void submitRequestApi() async {
    try {
      print('api Call'); // <--- ADD THIS

      String cleanPhone = phone.text.replaceAll(RegExp(r'[^0-9]'), '');

      var response = await ApiCalls.submitRequestApi(
        address: addressEditProfile.text,
        lat: _currentLocationEditProfile!.latitude.toString(),
        lng: _currentLocationEditProfile!.longitude.toString(),
        phone: cleanPhone,
        people_count: peopleCount.text,
        situation: situation.text,
        is_pet: isPet.value,
        is_disable: isDisable.value,
        helpType: 'myself',
      );

      print(response?.message);

      if (response != null) {

        cleanForm();
        Commontoast.showToast(response.message ?? '', isError: false);

        // Future.delayed(const Duration(milliseconds: 300), () {
        //  // Get.offAllNamed(AppRoutes.tabScreen);
        //   Get.back(result: response.message ?? 'Request submitted');
        // });
      }
    } catch (e) {
      print('objectssss');
      Commontoast.showToast('$e');
    }
  }

}
