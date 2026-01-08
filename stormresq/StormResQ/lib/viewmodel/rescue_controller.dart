import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:stormresq/network/model/user_model.dart';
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
import 'package:stormresq/network/model/rescues_model.dart';
import 'package:stormresq/helpler_classes/util.dart';

class RescueController extends GetxController {
  var cancelledRescues = <RescuesModelBody>[].obs;
  RxList<RescuesModelBody> rescues = <RescuesModelBody>[].obs;
  RxList<RescuesModelBody> rescuesAll = <RescuesModelBody>[].obs;

  Future<bool> loadRescues(String tab) async {
    try {
      rescues.value = [];
      List<RescuesModelBody>? response;

      switch (tab) {
        case 'Assigned':
          response = await ApiCalls.getAssignedResue();

          break;
        case 'Pending':
          response = await ApiCalls.getPending();

          break;
        case 'Completed':
          response = await ApiCalls.getCompletedResue();
          break;
        case 'Available':
          response = await ApiCalls.getAvailableResue();
          print(response);
          break;
        case 'Cancelled':
          response = await ApiCalls.getCancelledRescue();
          break;
      }

      if (response != null) {
        rescues.value = response;
        return true;
      }
    } catch (e) {
      Commontoast.showToast('$e');
    }
    return false;
  }


  Future<bool> loadAllRescues(String tab) async {
    try {
      List<RescuesModelBody>? response;

      response = await ApiCalls.getAllResue();

      if (response != null) {
        print('keshav');
        print(response.length);
        rescuesAll.value = response;
        return true;
      }
    } catch (e) {
      Commontoast.showToast('$e');
    }
    return false;
  }


  Future<bool> saveFireBaseToken() async {
    try {
      List<RescuesModelBody>? response;

       await ApiCalls.saveFireBaseTokenToServer();
    } catch (e) {

    }
    return false;
  }


  Future<bool> rescueAction(String tab, String idResue) async {
    try {
     CommonModel? response;

      switch (tab) {
        case 'Cancel':
          response = await ApiCalls.cancelRescue(id: idResue);
          break;
        case 'Complete':
          response = await ApiCalls.completeRescue(id: idResue);
          break;
        case 'Assign':
          response = await ApiCalls.assignRescue(id: idResue);
          break;
      }

      if (response != null) {
        return true;
      }
    } catch (e) {

      Commontoast.showToast('$e');
    }
    return false;
  }

  String formatDate(String input) {
    try {
      final parsedDate = DateTime.parse(
        input,
      ).toLocal(); // Convert to local time
      final formatter = DateFormat('M/d/yyyy, h:mm:ss a');
      return formatter.format(parsedDate);
    } catch (e) {
      return input; // fallback
    }
  }

  var dashBoardData = RescuesDashBoardModel().obs;
  Future<bool> loadDashBoardData() async {
    try {
      RescuesDashBoardModel? response = await ApiCalls.getDashBoardDetail();
      print('object');
      if (response != null) {
        dashBoardData.value = response;
        print(dashBoardData.value.assignedRescues);
        return true;
      }
    } catch (e) {
      Commontoast.showToast('$e');
    }
    return false;
  }
}
