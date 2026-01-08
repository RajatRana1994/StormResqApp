import 'dart:developer';
import 'dart:ffi';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:stormresq/network/user_preference.dart';
import 'package:stormresq/helpler_classes/common_toast.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';
import '../web_service.dart';
import 'package:http_parser/http_parser.dart';
import 'package:stormresq/network/model/user_model.dart';
import 'package:stormresq/constants/constants.dart';
import 'package:stormresq/network/model/rescues_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class ApiCalls {
  ApiCalls._();

  static Future<UserModel?> loginApi({
    required String phone,
    required String password,
    required bool isRescuer,
  }) async {
    final body = {'email': phone ?? '', 'password': password ?? ''};

    print(body);
    var response = await ApiService.apiRequest(
      endPoint: (isRescuer == true) ? '$login' : '$loginUser',
      type: RequestType.post,
      body: body,
    );

    final statusCode = response.statusCode ?? 0;
    var apiData = UserModel.fromJson(response.data);

    switch (statusCode) {
      case 200:
        return apiData;
      default:
        print(apiData.message);

        Commontoast.showToast(apiData.message ?? 'An error occured');
        return null;
    }
  }

  static Future<FireBaseModel?> genrateFireBaseToken() async {
    final body = {};

    print(body);
    var response = await ApiService.apiRequest(
      endPoint: '$genrateToken',
      type: RequestType.post,
      body: null,
    );

    final statusCode = response.statusCode ?? 0;

    var apiData = FireBaseModel.fromJson(response.data);
    switch (statusCode) {
      case 200:
        await FirebaseAuth.instance.signInWithCustomToken(
          apiData.firebase_token ?? '',
        );
        print('Signed in as UID: ${FirebaseAuth.instance.currentUser?.uid}');
        return apiData;
      default:
        Commontoast.showToast('An error occured');
        return null;
    }
  }

  static Future<UserModel?> signupApi({
    required String phone,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String address,
    required String latitude,
    required String longitude,
    required String username,
    required String userCount,
    required bool pets,
    required bool disabled,
    required bool type,
  }) async {
    final body = {
      'phone': phone,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'password': password,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'disabled': disabled,
      'pets': pets,
      'peopleCount': userCount,
      'name': username,
    };

    print(body);

    try {
      var response = await ApiService.apiRequest(
        endPoint: (type == true) ? '$signup' : '$signupUser',
        type: RequestType.post,
        body: body,
      );

      final statusCode = response.statusCode ?? 0;
      print('📦 StatusCode: $statusCode');

      if (response.data is! Map) {
        print(response.data);
        print('⚠️ Response is not valid JSON');
        Commontoast.showToast('Invalid response from server');
        return null;
      }

      var apiData = UserModel.fromJson(response.data);
      print('✅ Message: ${apiData.message}');

      if (statusCode == 201) {
        Commontoast.showToast(apiData.message ?? '', isError: false);
        return apiData;
      } else {
        Commontoast.showToast(apiData.message ?? 'An error occurred');
        return null;
      }
    } catch (e) {
      print('❌ Error in signupApi: $e');
      Commontoast.showToast('Signup failed: $e');
      return null;
    }
  }

  static Future<CommonModel?> submitFormApi({
    required String address,
    required String lat,
    required String lng,
    required String phone,
    required String people_count,
    required String situation,
    required String is_pet,
    required String is_disable,
    required String helpType,
  }) async {
    final body = {
      'phone': phone,
      'peopleCount': people_count,
      'situation': situation,
      'address': address,
      'request_for': helpType,
      'latitude': lat,
      'longitude': lng,
      'needs_pet': is_pet,
      'needs_disabled': is_disable,
    };

    print(body);

    try {
      var response = await ApiService.apiRequest(
        endPoint: '$evacuees',
        type: RequestType.post,
        body: body,
      );

      final statusCode = response.statusCode ?? 0;

      if (response.data is! Map) {
        print(response.data);
        print('⚠️ Response is not valid JSON');
        Commontoast.showToast('Invalid response from server');
        return null;
      }

      var apiData = CommonModel.fromJson(response.data);
      print('✅ Message: ${apiData.message}');

      if (statusCode == 201) {
        Commontoast.showToast(apiData.message ?? '', isError: false);
        return apiData;
      } else {
        Commontoast.showToast(apiData.message ?? 'An error occurred');
        return null;
      }
    } catch (e) {
      Commontoast.showToast('Signup failed: $e');
      return null;
    }
  }

  static Future<CommonModel?> submitRequestApi({
    required String address,
    required String lat,
    required String lng,
    required String phone,
    required String people_count,
    required String situation,
    required String is_pet,
    required String is_disable,
    required String helpType,
  }) async {
    var obj = DbHelper.getUser();
    final body = {
      'phone': phone,
      'peopleCount': people_count,
      'situation': situation,
      'address': address,
      'request_for': helpType,
      'latitude': lat,
      'longitude': lng,
      'needsPet': is_pet,
      'needsDisabled': is_disable,
      'user_id': obj!.id,
    };

    print(body);

    try {
      var response = await ApiService.apiRequest(
        endPoint: '$evacuees',
        type: RequestType.post,
        body: body,
      );

      final statusCode = response.statusCode ?? 0;

      if (response.data is! Map) {
        print(response.data);
        print('⚠️ Response is not valid JSON');
        Commontoast.showToast('Invalid response from server');
        return null;
      }

      var apiData = CommonModel.fromJson(response.data);
      print('✅ Message: ${apiData.message}');

      if (statusCode == 201) {
        return apiData;
      } else {
        Commontoast.showToast(apiData.message ?? 'An error occurred');
        return null;
      }
    } catch (e) {
      Commontoast.showToast('Signup failed: $e');
      return null;
    }
  }

  static Future<UserModel?> editProfileApi({
    required String phone,
    required String firstName,
    required String lastName,
    required String password,
    required String username,
    required String peopleCount,
    required String address,
    required String lat,
    required String lng,
    required String ispet,
    required String isDiable,
  }) async {
    var userType = DbHelper.getUserType();

    Map<String, dynamic> body;
    if (userType == true) {
      body = {
        'phone': phone,
        'first_name': firstName,
        'last_name': lastName,
        'password': password,
      };
    } else {
      body = {
        'phone': phone,
        'name': username,
        'people_count': peopleCount,
        'pets': (ispet == '1') ? true : false,
        'disabled': (isDiable == '1') ? true : false,
        'address': address,
        'latitude': lat,
        'longitude': lng,
        'password': password,
      };
    }

    try {
      var response = await ApiService.apiRequest(
        endPoint: (userType == true) ? '$profile' : '$profileUser',
        type: RequestType.put,
        body: body,
      );

      final statusCode = response.statusCode ?? 0;
      print('📦 StatusCode: $statusCode');

      if (response.data is! Map) {
        print(response.data);
        print('⚠️ Response is not valid JSON');
        Commontoast.showToast('Invalid response from server');
        return null;
      }

      var apiData = UserModel.fromJson(response.data);
      print('✅ Message: ${apiData.message}');

      if (statusCode == 200) {
        var obj = DbHelper.getUser();
        obj?.first_name = firstName;
        obj?.last_name = lastName;
        obj?.name = username;
        obj?.people_count = int.tryParse(peopleCount) ?? 0;
        obj?.pets = (ispet == '1') ? 1 : 0;
        obj?.disabled = (isDiable == '1') ? 1 : 0;
        obj?.address = address;
        obj?.latitude = lat;
        obj?.longitude = lng;

        DbHelper.saveUserBody(obj);

        Commontoast.showToast(apiData.message ?? '', isError: false);
        return apiData;
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast(apiData.message ?? 'An error occurred');
        return null;
      }
    } catch (e) {
      print('❌ Error in signupApi: $e');
      Commontoast.showToast('Signup failed: $e');
      return null;
    }
  }

  static Future<CommonModel?> logoutApi() async {
    try {
      await deleteTokenFromServer();

      var userType = DbHelper.getUserType();

      var response = await ApiService.apiRequest(
        endPoint: (userType == true) ? '$logout' : '$logoutUser',
        type: RequestType.post,
      );

      final statusCode = response.statusCode ?? 0;

      var apiData = CommonModel.fromJson(response.data);

      if (statusCode == 200) {

        Commontoast.showToast(apiData.message ?? '', isError: false);
        return apiData;
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast(apiData.message ?? 'An error occurred');
        return null;
      }
    } catch (e) {
      print('❌ Error in signupApi: $e');
      Commontoast.showToast('Signup failed: $e');
      return null;
    }
  }


  static Future<CommonModel?> deleteTokenFromServer() async {
    try {
      String? fcmToken = await getFirebaseToken();

      var response = await ApiService.apiRequest(
        endPoint: "$deleteToken/$fcmToken",
        type: RequestType.delete,
      );
      print('fcn token delete status');
      print(response.statusCode);

    } catch (e) {
      print('❌ Error in signupApi: $e');
      Commontoast.showToast('Signup failed: $e');
      return null;
    }
  }
  static Future<List<RescuesModelBody>?> getCancelledRescue() async {
    try {
      var response = await ApiService.apiRequest(
        endPoint: (DbHelper.getUserType() == true)
            ? '$cancelledrescues'
            : '$cancelUser',
        type: RequestType.get,
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        // Make sure response.data is a Map
        if (response.data is Map<String, dynamic>) {
          var apiData = RescuesModel.fromJson(response.data);
          return apiData.rescues ?? [];
        } else {
          Commontoast.showToast("Invalid response format");
          return null;
        }
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Failed with status $statusCode");
        return null;
      }
    } catch (e) {
      print('❌ Error in getCancelledRescue: $e');
      Commontoast.showToast('Fetch failed: $e');
      return null;
    }
  }

  static Future<List<RescuesModelBody>?> getCompletedResue() async {
    try {
      var response = await ApiService.apiRequest(
        endPoint: (DbHelper.getUserType() == true)
            ? '$completedrescues'
            : '$completeUser',
        type: RequestType.get,
      );

      final statusCode = response.statusCode ?? 0;
      print(statusCode);
      if (statusCode == 200) {
        // Make sure response.data is a Map
        if (response.data is Map<String, dynamic>) {
          var apiData = RescuesModel.fromJson(response.data);
          return apiData.rescues ?? [];
        } else {
          Commontoast.showToast("Invalid response format");
          return null;
        }
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Failed with status $statusCode");
        return null;
      }
    } catch (e) {
      print('❌ Error in getCancelledRescue: $e');
      Commontoast.showToast('Fetch failed: $e');
      return null;
    }
  }

  static Future<List<RescuesModelBody>?> getAllResue() async {
    try {
      print('allevacuees value: $allevacuees');
      print('Final URL: $baseUrl$allevacuees');
      var response = await ApiService.apiRequest(
        endPoint: 'rescuer/all-evacuees',
        type: RequestType.get,
      );

      final statusCode = response.statusCode ?? 0;
      print(response.data);
      if (statusCode == 200) {
        // Make sure response.data is a Map
        if (response.data is Map<String, dynamic>) {
          var apiData = RescuesModel.fromJson(response.data);
          return apiData.rescues ?? [];
        } else {
          Commontoast.showToast("Invalid response format");
          return null;
        }
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Failed with status $statusCode");
        return null;
      }
    } catch (e) {
      print('❌ Error in getCancelledRescue: $e');
      Commontoast.showToast('Fetch failed: $e');
      return null;
    }
  }

  static Future<List<RescuesModelBody>?> getAssignedResue() async {
    try {
      var userType = DbHelper.getUserType();

      print('object');
      var response = await ApiService.apiRequest(
        endPoint: userType == true ? '$assignedrescues' : '$assignedUserSide',
        type: RequestType.get,
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        // Make sure response.data is a Map
        if (response.data is Map<String, dynamic>) {
          var apiData = RescuesModel.fromJson(response.data);
          return apiData.rescues ?? [];
        } else {
          Commontoast.showToast("Invalid response format");
          return null;
        }
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Failed with status $statusCode");
        return null;
      }
    } catch (e) {
      print('❌ Error in getCancelledRescue: $e');
      Commontoast.showToast('Fetch failed: $e');
      return null;
    }
  }

  static Future<List<RescuesModelBody>?> getPending() async {
    try {
      var userType = DbHelper.getUserType();

      print('object');
      var response = await ApiService.apiRequest(
        endPoint: userType == true ? '$pendingResues' : '$pendingResues',
        type: RequestType.get,
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        // Make sure response.data is a Map
        if (response.data is Map<String, dynamic>) {
          var apiData = RescuesModel.fromJson(response.data);
          return apiData.rescues ?? [];
        } else {
          Commontoast.showToast("Invalid response format");
          return null;
        }
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Failed with status $statusCode");
        return null;
      }
    } catch (e) {
      print('❌ Error in getCancelledRescue: $e');
      Commontoast.showToast('Fetch failed: $e');
      return null;
    }
  }

  static Future<List<RescuesModelBody>?> getAvailableResue() async {
    try {
      var userType = DbHelper.getUserType();

      var response = await ApiService.apiRequest(
        endPoint: (userType == true)
            ? '$availablerescues?page=1&per_page=100'
            : '$myRequest',
        type: RequestType.get,
      );
      print(response.data);
      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        // Make sure response.data is a Map
        if (response.data is Map<String, dynamic>) {
          var apiData = RescuesModel.fromJson(response.data);
          return apiData.rescues ?? [];
        } else {
          Commontoast.showToast("Invalid response format");
          return null;
        }
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Failed with status $statusCode");
        return null;
      }
    } catch (e) {
      print('❌ Error in getCancelledRescue: $e');
      Commontoast.showToast('Fetch failed: $e');
      return null;
    }
  }

  static Future<CommonModel?> assignRescue({required String id}) async {
    try {
      final response = await ApiService.apiRequest(
        endPoint: '$assign/$id',
        type: RequestType.post,
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        final apiData = CommonModel.fromJson(response.data);
        return apiData;
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Request failed with status $statusCode");
        return null;
      }
    } catch (e, stackTrace) {
      print('❌ Error in assignRescue: $e');
      print('🔍 Stacktrace: $stackTrace');
      Commontoast.showToast('Assign failed: ${e.toString()}');
      return null;
    }
  }

  static Future<CommonModel?> completeRescue({required String id}) async {
    try {
      final response = await ApiService.apiRequest(
        endPoint: '$complete/$id',
        type: RequestType.post,
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        final apiData = CommonModel.fromJson(response.data);
        return apiData;
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Request failed with status $statusCode");
        return null;
      }
    } catch (e, stackTrace) {
      print('❌ Error in assignRescue: $e');
      print('🔍 Stacktrace: $stackTrace');
      Commontoast.showToast('Assign failed: ${e.toString()}');
      return null;
    }
  }

  static Future<CommonModel?> cancelRescue({required String id}) async {
    try {
      final response = await ApiService.apiRequest(
        endPoint: '$cancel/$id',
        type: RequestType.post,
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        final apiData = CommonModel.fromJson(response.data);
        return apiData;
      } else if (statusCode == 401) {
        DbHelper.saveUserToken('');
        Get.offAllNamed(AppRoutes.initformScreen);
      } else {
        Commontoast.showToast("Request failed with status $statusCode");
        return null;
      }
    } catch (e, stackTrace) {
      print('❌ Error in assignRescue: $e');
      print('🔍 Stacktrace: $stackTrace');
      Commontoast.showToast('Assign failed: ${e.toString()}');
      return null;
    }
  }

  static Future<UserModel?> forgetPasswordApiCall({
    required String email,
    required bool isRescuer,
  }) async {
    final body = {'email': email ?? ''};

    print(body);
    var response = await ApiService.apiRequest(
      endPoint: (isRescuer == true) ? '$forgetPassword' : '$forgetPasswordUser',
      type: RequestType.post,
      body: body,
    );

    final statusCode = response.statusCode ?? 0;
    var apiData = UserModel.fromJson(response.data);

    switch (statusCode) {
      case 200:
        Commontoast.showToast(apiData.message ?? '', isError: false);
        return apiData;
      default:
        print(apiData.message);

        Commontoast.showToast(apiData.message ?? 'An error occured');
        return null;
    }
  }


  static Future<UserModel?> saveFireBaseTokenToServer() async {
    String? fcmToken = await getFirebaseToken();

    final body = {'token': fcmToken ?? ''};

    print(body);
    var response = await ApiService.apiRequest(
      endPoint: saveToken,
      type: RequestType.post,
      body: body,
    );

    final statusCode = response.statusCode ?? 0;
    var apiData = UserModel.fromJson(response.data);
print('fcn token status');
print(statusCode);
    switch (statusCode) {
      case 200:
        return apiData;
      default:
        print(apiData.message);
    return null;
    }
  }

  static Future<String?> getFirebaseToken() async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      print('✅ FCM Token: $token');
      return token;
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }

  static Future<RescuesDashBoardModel?> getDashBoardDetail() async {
    var response = await ApiService.apiRequest(
      endPoint: dashBoardState,
      type: RequestType.get,
    );

    final statusCode = response.statusCode ?? 0;
    print("Dashboard API Status: $statusCode");
    print("Dashboard API Data: ${response.data}");

    if (statusCode == 200 && response.data is Map<String, dynamic>) {
      return RescuesDashBoardModel.fromJson(response.data);
    }

    return null;
  }
}
