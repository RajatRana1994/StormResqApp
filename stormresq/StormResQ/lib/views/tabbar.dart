import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';

import 'package:stormresq/views/map_VC.dart';
import 'package:stormresq/views/dashBoard_VC.dart';
import 'package:stormresq/views/history_VC.dart';
import 'package:stormresq/views/account_VC.dart';
import 'package:stormresq/views/add_request.dart';
import 'package:stormresq/views/profile_vc.dart';
import 'package:stormresq/network/user_preference.dart';
import 'package:stormresq/location_service.dart';

class Tabbar extends StatefulWidget {
  const Tabbar({super.key});

  @override
  State<Tabbar> createState() => _TabbarState();
}

class _TabbarState extends State<Tabbar> {
  int _selectedIndex = 0;
  bool isUserType = false;
  final List<Widget?> _screens = List.filled(5, null);
  final giftCardItem = Get.arguments;
  @override
  void initState() {
    super.initState();
    print('Only one');
    isUserType = DbHelper.getUserType() == true;
    if (DbHelper.getUserType() == true) {
      String userId = DbHelper.getUser()?.id.toString() ?? '';
      //_locationService.startLocationUpdates(userId);
      //LocationService.instance.startLocationUpdates(userId);
    }

    // Register AuthController if not already registered
    if (!Get.isRegistered<AuthController>()) {
      Get.put(AuthController(), permanent: true);
    }

    if (!Get.isRegistered<RescueController>()) {
      Get.put(RescueController(), permanent: true);
    }

    // Access Get.arguments inside post frame to ensure it's available
    if (giftCardItem is Map && giftCardItem['tabIndex'] is int) {
      int index = giftCardItem['tabIndex'];
      if (index >= 0 && index < _screens.length) {
        setState(() {
          _selectedIndex = index;
        });
      }
    }
  }

  Widget _getScreen(int index) {
    if (isUserType) {
      if (_screens[index] == null) {
        switch (index) {
          case 0:
            _screens[0] = DashboardVc();
            break;
          case 1:
            _screens[1] = MapVc();
            break;
          case 2:
            _screens[2] = HistoryVc();
            break;
          case 3:
            _screens[3] = AccountVc();
        }
      }
    } else {
      if (_screens[index] == null) {
        switch (index) {
          case 0:
            _screens[0] = AddRequest();
            break;
          case 1:
            _screens[1] = DashboardVc();
            break;
          case 2:
            _screens[2] = AccountVc();
        }
      }
    }

    return _screens[index]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getScreen(_selectedIndex), // Only builds current screen
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: AppColors.buttonColor,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.black.withOpacity(0.5),
        items: [
          if (isUserType) ...[
            BottomNavigationBarItem(
              icon: _navIcon(Assets.ic_home, 0),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Assets.icMap, 1),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Assets.ic_rescues, 2),
              label: 'Rescues',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Assets.ic_profile, 3),
              label: 'Account',
            ),
          ] else ...[
            BottomNavigationBarItem(
              icon: _navIcon(Assets.ic_home, 0),
              label: 'Home',
            ),

            BottomNavigationBarItem(
              icon: _navIcon(Assets.ic_rescues, 1),
              label: 'Request Rescues',
            ),
            BottomNavigationBarItem(
              icon: _navIcon(Assets.ic_profile, 2),
              label: 'Account',
            ),
          ],
        ],
      ),
    );
  }

  Widget _navIcon(String asset, int index) {
    return Image.asset(
      asset,
      width: 20,
      height: 20,
      color: _selectedIndex == index
          ? Colors.white
          : Colors.black.withOpacity(0.5),
    );
  }
}
