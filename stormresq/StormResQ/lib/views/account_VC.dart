import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/network/user_preference.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stormresq/location_service.dart';

class AccountVc extends StatefulWidget {
  const AccountVc({super.key});

  @override
  State<AccountVc> createState() => _AccountVcState();


}

class _AccountVcState extends State<AccountVc> {

  Widget buildMenuButton({
    required String title,
    required String asset,
    required VoidCallback onTap,
    Color color = AppColors.buttonColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 0),
      // spacing between buttons
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Row(
            children: [
              Image.asset(
                asset,
                width: 22,
                height: 22,
                color: Colors.white,
              ),
              const SizedBox(width: 10), // <-- 20px gap
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;
    final controller = Get.find<AuthController>();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: "Account",
        textColor: Colors.white,
        showBackButton: false,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,

        constraints: BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5A788A), Color(0xFF435971)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                top: topPadding + 10,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      // gradient: LinearGradient(
                      //   colors: [Color(0xFF5A788A), Color(0xFF435971)],
                      //   begin: Alignment.topLeft,
                      //   end: Alignment.bottomRight,
                      // ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,


                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1), // semi-transparent background
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.white24,
                                child: Icon(Icons.person, size: 30, color: Colors.white),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ((DbHelper.getUser()?.name ?? '') != null && (DbHelper.getUser()?.name ?? '').isNotEmpty)
                                          ? DbHelper.getUser()?.name ?? ''
                                          : (DbHelper.getUser()?.first_name ?? ''), // Replace with actual
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                       DbHelper.getUser()?.email ?? '', // Replace with actual
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        buildMenuButton(
                          title: "Edit Profile",
                          asset: Assets.ic_edit,
                          onTap: () => Get.toNamed(AppRoutes.editProfileScreen),
                        ),

                        const SizedBox(height: 15),
                        buildMenuButton(
                          title: "Terms & Condition",
                          asset: Assets.ic_term,
                          onTap: () async {
                            final Uri url = Uri.parse('https://www.stormresq.com/terms-and-conditions');

                            // Optional: Launch in external browser
                            if (!await launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            )) {
                              throw Exception('Could not launch $url');
                            }
                          },
                        ),

                        const SizedBox(height: 15),
                        buildMenuButton(
                          title: "Privacy Policy",
                          asset: Assets.ic_privacy,
                          onTap: () async {

                            final Uri url = Uri.parse('https://www.stormresq.com/privacy-policy');

                            // Optional: Launch in external browser
                            if (!await launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            )) {
                              throw Exception('Could not launch $url');
                            }

                          },
                        ),

                        const SizedBox(height: 15),
                        buildMenuButton(
                          title: "Logout",
                          asset: Assets.logout,
                          onTap: () async { // <-- add async here
                            final shouldLogout = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text('Logout'),
                                content: Text('Are you sure you want to Logout?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: Text(
                                      'Logout',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (shouldLogout == true) {
                              bool success = await controller.logoutApi();
                              if (success == true) {
                                if (DbHelper.getUserType() == true) {
                                  LocationService.instance.stopLocationUpdates();
                                }
                                Get.offAllNamed(AppRoutes.initformScreen);
                              }
                            }
                          },
                        ),


                        const SizedBox(height: 15),
                        CustomButton(
                          title: "Delete Account",
                          btnColor: Colors.red,
                          fontSize: 17,

                          fontWeight: FontWeight.bold,
                          onTap: () async { // <-- add async here
                            final shouldLogout = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text('Delete Account'),
                                content: Text('You can permanently delete your account from here. If you were sure about this and you choose to move ahead, all the data connected to this account will be deleted permanently.\n\nYou will not be able to retrieve it in the future.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: Text(
                                      'Delete Account',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (shouldLogout == true) {
                              bool success = await controller.logoutApi();
                              if (success == true) {
                                if (DbHelper.getUserType() == true) {
                                  LocationService.instance.stopLocationUpdates();
                             //     _locationService.stopLocationUpdates();
                                }
                                Get.offAllNamed(AppRoutes.initformScreen);
                              }
                              // Perform logout or delete account logic here
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
