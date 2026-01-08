import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:stormresq/network/user_preference.dart';
import 'dart:io';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';

class HistoryVc extends StatefulWidget {
  const HistoryVc({super.key});

  @override
  State<HistoryVc> createState() => _HistoryVcState();
}

class _HistoryVcState extends State<HistoryVc> {
  @override
  void initState() {
    super.initState();
    controller.rescues.value = [];
    // Load assigned rescues when the screen loads
    Future.delayed(Duration.zero, () async {
      await controller.loadRescues("Assigned");
    });
  }

  String selectedTab = "Assigned"; // default selection
  final RescueController controller = Get.find<RescueController>();
  @override
  Widget build(BuildContext context) {
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: "Rescues",
        textColor: Colors.white,
        showBackButton: false,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5A788A), Color(0xFF435971)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              top: topPadding,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        title: (DbHelper.getUserType() == true) ?  "Assigned" : "Assigned",
                        btnColor: selectedTab == "Assigned"
                            ? AppColors.buttonColor
                            : Colors.white,
                        btnTextColor: selectedTab == "Assigned"
                            ? Colors.white
                            : AppColors.buttonColor,
                        fontSize: 14,
                        horizontalPadding: 0,
                        fontWeight: FontWeight.bold,
                        onTap: () async {
                          bool success =  await controller.loadRescues('Assigned');
                          if (success) {
                            setState(() {
                              selectedTab = "Assigned";
                            });
                          }
                        },

                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        title: "Completed",
                        btnColor: selectedTab == "Completed"
                            ? AppColors.buttonColor
                            : Colors.white,
                        btnTextColor: selectedTab == "Completed"
                            ? Colors.white
                            : AppColors.buttonColor,
                        fontSize: 14,
                        horizontalPadding: 0,
                        fontWeight: FontWeight.bold,
                        onTap: () async {
                          bool success =  await controller.loadRescues('Completed');
                          if (success) {
                            setState(() {
                              selectedTab = "Completed";
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        title: "Cancelled",
                        btnColor: selectedTab == "Cancelled"
                            ? AppColors.buttonColor
                            : Colors.white,
                        btnTextColor: selectedTab == "Cancelled"
                            ? Colors.white
                            : AppColors.buttonColor,
                        fontSize: 14,
                        horizontalPadding: 0,
                        fontWeight: FontWeight.bold,
                        onTap: () async {
                          bool success = await controller.loadRescues('Cancelled');
                          if (success) {
                            setState(() {
                              selectedTab = "Cancelled";
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Expanded(
                  child: Obx(() {
                    final rescues = controller.rescues; // Add support for other tabs later

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      itemCount: rescues.length,
                      itemBuilder: (context, index) {
                        final rescue = rescues[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //"22/7/2025, 8:48:38 AM"
                              AppTexts(
                                textValue: controller.formatDate(rescue.created_at ?? ''),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              Text.rich(
                                TextSpan(
                                  text: "Address:- ",
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Poppins',
                                  ),
                                  children: [
                                    TextSpan(
                                      text:
                                      rescue.address ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: Color(0xFF3B83F7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text.rich(
                                TextSpan(
                                  text: "People:- ",
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Poppins',
                                  ),
                                  children: [
                                    TextSpan(
                                      text: rescue.people_count.toString(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text.rich(
                                TextSpan(
                                  text: "Situation:- ",
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Poppins',
                                  ),
                                  children: [
                                    TextSpan(
                                      text: rescue.situation ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  CustomButton(
                                    height: 30,
                                    title: rescue.phone ?? '',
                                    btnTextColor: const Color(0xFF3B83F7),
                                    btnColor: Colors.transparent,
                                    horizontalPadding: 0,
                                    leading: Image.asset(
                                      Assets.ic_phone,
                                      width: 15,
                                      height: 15,
                                    ),
                                    onTap: () async {
                                      final phone = rescue.phone ?? '';
                                      if (phone.isNotEmpty) {
                                        final Uri phoneUri = Uri(scheme: 'tel', path: phone);

                                        if (await canLaunchUrl(phoneUri)) {
                                          await launchUrl(phoneUri);
                                        } else {
                                          print('❌ Could not launch dialer');
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              if (rescue.needs_disabled == 1 || rescue.needs_pet == 1) ... [
                                Row(
                                  children: [
                                    if (rescue.needs_pet == 1) ... [
                                      CustomButton(
                                        title: "Pet",
                                        btnColor: AppColors.buttonColor.withOpacity(0.3),
                                        btnTextColor: Colors.black,
                                        borderWidth: 1,
                                        borderColor: AppColors.buttonColor,
                                        height: 30,
                                        leading: Image.asset(
                                          Assets.icPet,
                                          width: 20,
                                          height: 20,
                                        ),
                                        onTap: () {

                                        },
                                      ),
                                      SizedBox(width: 15),
                                    ],

                                    if (rescue.needs_disabled == 1) ... [
                                      CustomButton(
                                        title: "Disabled",
                                        btnColor: AppColors.buttonColor.withOpacity(0.3),
                                        btnTextColor: Colors.black,
                                        borderWidth: 1,
                                        borderColor: AppColors.buttonColor,
                                        height: 30,
                                        leading: Image.asset(
                                          Assets.icDisabled,
                                          width: 20,
                                          height: 20,
                                        ),
                                        onTap: () {

                                        },
                                      ),
                                    ],

                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],

                              // ✅ FIXED CONDITIONAL BLOCK
                              if (selectedTab == "Assigned" && DbHelper.getUserType() == true)
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomButton(
                                        title: "Cancel",
                                        btnColor: const Color(0xFFFCEED8),
                                        height: 40,
                                        btnTextColor: const Color(0xFF8E3B1F),
                                        fontSize: 14,
                                        horizontalPadding: 0,
                                        fontWeight: FontWeight.bold,
                                        onTap: () async {
                                          bool success =  await controller.rescueAction('Cancel', rescue.id.toString());
                                          if (success) {
                                            setState(() {
                                              controller.rescues.removeAt(index);
                                            });
                                          }
                                        },

                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: CustomButton(
                                        title: "Complete",
                                        btnColor: const Color(0xFFFCEED8),
                                        height: 40,
                                        btnTextColor: const Color(0xFF8E3B1F),
                                        fontSize: 12,
                                        horizontalPadding: 0,
                                        fontWeight: FontWeight.bold,
                                        onTap: () async {
                                          bool success =  await controller.rescueAction('Complete', rescue.id.toString());
                                          if (success) {
                                            setState(() {
                                              controller.rescues.removeAt(index);
                                            });
                                          }
                                        },

                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: CustomButton(
                                        title: "Get Direction",
                                        btnColor: const Color(0xFF3B83F7),
                                        height: 40,
                                        btnTextColor: Colors.white,
                                        fontSize: 12,
                                        horizontalPadding: 0,
                                        fontWeight: FontWeight.bold,
                                        onTap: () async {

                                          // Get.toNamed(
                                          //   AppRoutes.directionScreen,
                                          //   arguments: {
                                          //     'lat': double.tryParse(rescue?.latitude ?? '28.6139') ?? 28.6139,
                                          //     'lng': double.tryParse(rescue?.longitude ?? '77.2090') ?? 77.2090,
                                          //     'name': rescue?.address ?? 'Store',
                                          //   },
                                          // );

                                          final lat = rescue?.latitude ?? '28.6139';
                                          final lng = rescue?.longitude ?? "77.2090";
                                          final name = Uri.encodeComponent(rescue?.address ?? 'Store');

                                          String url = '';

                                          if (Platform.isIOS) {

                                            final googleUrl = 'comgooglemaps://?q=$lat,$lng($name)';
                                            final appleUrl = 'http://maps.apple.com/?ll=$lat,$lng&q=$name';

                                            if (await canLaunchUrl(Uri.parse(googleUrl))) {
                                              url = googleUrl;
                                            } else {
                                              url = appleUrl;
                                            }

                                            //url = 'http://maps.apple.com/?ll=$lat,$lng&q=$name';
                                          } else if (Platform.isAndroid) {
                                            url = 'geo:$lat,$lng?q=$lat,$lng($name)';
                                          }
                                          final uri = Uri.parse(url);
                                          if (await canLaunchUrl(Uri.parse(url))) {
                                            await launchUrl(
                                              uri,
                                              mode: LaunchMode.externalApplication, // <--- important!
                                            );
                                          } else {
                                            // Handle the error (optional)
                                            print("Could not launch map.");
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                              // if (selectedTab == "Assigned" && DbHelper.getUserType() == false)
                              //   Row(
                              //     children: [
                              //
                              //       Expanded(
                              //         child: CustomButton(
                              //           title: "Get Direction",
                              //           btnColor: const Color(0xFF3B83F7),
                              //           height: 40,
                              //           btnTextColor: Colors.white,
                              //           fontSize: 12,
                              //           horizontalPadding: 0,
                              //           fontWeight: FontWeight.bold,
                              //           onTap: () async {
                              //
                              //             final driverId = rescue?.rescuer_id?.toString();
                              //             print(driverId);
                              //             if (driverId == null || driverId.isEmpty) {
                              //               // Show error if driverId is missing
                              //               ScaffoldMessenger.of(context).showSnackBar(
                              //                 const SnackBar(content: Text("Driver ID is missing!")),
                              //               );
                              //               return;
                              //             }
                              //
                              //
                              //             Get.toNamed(
                              //               AppRoutes.directionUserSideScreen,
                              //               arguments: {
                              //                 'lat': double.tryParse(rescue?.latitude ?? '28.6139') ?? 28.6139,
                              //                 'lng': double.tryParse(rescue?.longitude ?? '77.2090') ?? 77.2090,
                              //                 'name': rescue?.address ?? 'Store',
                              //                 'driverId': driverId,
                              //               },
                              //             );
                              //           },
                              //         ),
                              //       ),
                              //     ],
                              //   ),
                            ],


                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


