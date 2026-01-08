import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/helpler_classes/placePicker.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/gestures.dart';
class SignupVc extends StatefulWidget {
  const SignupVc({super.key});

  @override
  State<SignupVc> createState() => _SignupVcState();
}

class _SignupVcState extends State<SignupVc> {
  final AuthController controller = Get.find<AuthController>();

  final Color purpleColor = const Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Two tabs
      child: Scaffold(
        appBar: CustomAppBar(
          title: "Signup",
          showBackButton: true,
          textColor: Colors.white,
          backgroundColor: const Color(0xFF5A788A),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5A788A), Color(0xFF435971)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.center,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    // Tabs
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: const TabBar(
                        labelColor: Colors.black,
                        indicatorColor: Color(0xFF5A788A),
                        indicatorWeight: 3,
                        labelStyle: TextStyle(        // ✅ selected tab style
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        unselectedLabelStyle: TextStyle( // ✅ unselected tab style
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        tabs: [
                          Tab(text: "Evacuee"),
                          Tab(text: "Rescuer"),
                        ],
                      ),
                    ),

                    // Form for each tab
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildSignupForm(context, isRescuer: false),
                          _buildSignupForm(context, isRescuer: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm(BuildContext context, {required bool isRescuer}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address Picker
          GestureDetector(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PlacePickerPage(),
                ),
              );

              if (result is Map) {
                final state = result['address'] ?? '';
                final country = result['country'] ?? '';

                controller.address.text = '$state';
                controller.addressString.value = '$state';
                controller.currentLocation = LatLng(result['lat'], result['lng']);
              }
            },
            child: AbsorbPointer(
              child: CustomTextField(
                hintText: "Search address manually",
                backgroundColor: Colors.transparent,
                controller: controller.address,
              ),
            ),
          ),

          const SizedBox(height: 16),
          CustomTextField(
            hintText: "Phone Number",
            backgroundColor: Colors.transparent,
            keyboardType: TextInputType.number,
            controller: controller.phoneSignup,
          ),



          if (isRescuer) ...[
            const SizedBox(height: 16),
            CustomTextField(
              hintText: "First Name",
              backgroundColor: Colors.transparent,
              controller: controller.firstNameSignup,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              hintText: "Last Name",
              backgroundColor: Colors.transparent,
              controller: controller.lastNameSignup,
            ),
          ],

          if (isRescuer == false) ...[
            const SizedBox(height: 16),
            CustomTextField(
              hintText: "Username",
              backgroundColor: Colors.transparent,
              controller: controller.firstNameSignup,
            ),

          ],

          const SizedBox(height: 16),
          CustomTextField(
            hintText: "Email Address",
            backgroundColor: Colors.transparent,
            keyboardType: TextInputType.emailAddress,
            controller: controller.emailSignup,
            textCapitalization: TextCapitalization.none,
          ),

          const SizedBox(height: 16),
          CustomTextField(
            hintText: "Password",
            backgroundColor: Colors.transparent,
            isFromPassword: true,
            obscureText: true,
            controller: controller.passwordSignup,
          ),

            if (isRescuer == false) ...[

              SizedBox(height: 16),
              CustomTextField(
                hintText: "People Count",
                backgroundColor: Colors.transparent,
                keyboardType: TextInputType.number,
                controller: controller.peopleCountSignup,
              ),

              SizedBox(height: 16),
              AppTexts(
                textValue: "Additional Needs",
                fontSize: 17,
                fontWeight: FontWeight.bold,

              ),
              SizedBox(height: 5),
              Row(
                children: [
                  CustomButton(
                    title: "Pet",
                    btnColor: controller.isPet  == "1" ? AppColors.buttonColor.withOpacity(0.3) : Colors.transparent,
                    btnTextColor: Colors.black,
                    borderWidth: 1,
                    borderColor: controller.isPet  == "1" ? AppColors.buttonColor : AppColors.borderColor,
                    height: 44,
                    leading: Image.asset(
                      Assets.icPet,
                      width: 20,
                      height: 20,
                    ),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        controller.isPet.value = controller.isPet.value == '0' ? '1' : '0';
                      });
                    },
                  ),
                  SizedBox(width: 15),
                  CustomButton(
                    title: "Disabled",
                    btnColor: controller.isDisable  == "1" ? AppColors.buttonColor.withOpacity(0.3) : Colors.transparent,
                    btnTextColor: Colors.black,
                    borderWidth: 1,
                    borderColor: controller.isDisable  == "1" ? AppColors.buttonColor : AppColors.borderColor,
                    height: 44,
                    leading: Image.asset(
                      Assets.icDisabled,
                      width: 20,
                      height: 20,
                    ),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        controller.isDisable.value = controller.isDisable.value == '0' ? '1' : '0';
                      });
                    },
                  ),
                ],
              ),
            ],
          const SizedBox(height: 30),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    controller.isTermSelected = controller.isTermSelected == Selection.someoneElse
                        ? null
                        : Selection.someoneElse;
                  });
                },
                child: Image.asset(
                  controller.isTermSelected == Selection.someoneElse
                      ? Assets.ic_check_selected
                      : Assets.ic_check,
                  width: 20,
                  height: 20,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text:
                    "StormResQ is volunteer-run. By continuing, you accept our ",
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                    ),
                    children: [
                      TextSpan(
                        text: "Terms & Conditions",
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.blue,
                          color:
                          Colors.blue, // Optional for link look
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            final Uri url = Uri.parse(
                              'https://www.stormresq.com/terms-and-conditions',
                            );

                            // Optional: Launch in external browser
                            if (!await launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            )) {
                              throw Exception(
                                'Could not launch $url',
                              );
                            }
                          },
                      ),
                      const TextSpan(text: "."),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CustomButton(
            title: "Signup",
            btnColor: AppColors.buttonColor,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            onTap: () {
              controller.validateSignup(isRescuer);
            },
          ),

          const SizedBox(height: 15),
          Center(
            child: GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Text.rich(
                TextSpan(
                  text: "You already have an account? ",
                  style: const TextStyle(fontSize: 14),
                  children: [
                    TextSpan(
                      text: "Login",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.buttonColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
