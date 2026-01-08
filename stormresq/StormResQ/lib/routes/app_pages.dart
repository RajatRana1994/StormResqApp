import 'package:get/get.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:stormresq/binding/add_binding.dart';
import 'package:stormresq/views/direction_VC.dart';
import 'package:stormresq/views/directionUserSide_VC.dart';

import 'package:stormresq/views/login_VC.dart';
import 'package:stormresq/views/forget_password_VC.dart';
import 'package:stormresq/views/signup_VC.dart';
import 'package:stormresq/views/map_VC.dart';
import 'package:stormresq/views/history_VC.dart';
import 'package:stormresq/views/account_VC.dart';
import 'package:stormresq/views/editprofile_VC.dart';
import 'package:stormresq/views/initform_VC.dart';
import 'package:stormresq/views/tabbar.dart';
import 'package:stormresq/views/add_request.dart';
import 'package:stormresq/views/profile_vc.dart';
import 'package:stormresq/views/dashBoard_VC.dart';


class AppPage {
  static String initialRoute = AppRoutes.loginScreen;


  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.loginScreen,
      page: () => const LoginVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.signupScreen,
      page: () => const SignupVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.forgetPasswordScreen,
      page: () => const ForgetPasswordVc(),
      binding: AuthBinding(),
    ),


    GetPage(
      name: AppRoutes.addRequestScreen,
      page: () => const AddRequest(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.initformScreen,
      page: () => const LoginVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.mapScreen,
      page: () => const MapVc(),
      binding: HistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.historyScreen,
      page: () => const HistoryVc(),
      binding: HistoryBinding(),
    ),

    GetPage(
      name: AppRoutes.accountScreen,
      page: () => const AccountVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.editProfileScreen,
      page: () => const EditprofileVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.profileScreen,
      page: () => const ProfileVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.dashBoardScreen,
      page: () => const DashboardVc(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.tabScreen,
      page: () => const Tabbar(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.directionScreen,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return DirectionsScreen(
          destLat: args['lat'],
          destLng: args['lng'],
          destName: args['name'],
        );
      },
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.directionUserSideScreen,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return DirectionusersideVc(
          destLat: args['lat'],
          destLng: args['lng'],
          destName: args['name'],
          driverId: args['driverId'],
        );
      },
      binding: AuthBinding(),
    ),
  ];
}
