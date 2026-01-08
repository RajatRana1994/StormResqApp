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
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stormresq/helpler_classes/placePicker.dart';

class EditprofileVc extends StatefulWidget {
  const EditprofileVc({super.key});

  @override
  State<EditprofileVc> createState() => _EditprofileVcState();
}

class _EditprofileVcState extends State<EditprofileVc> {
  final AuthController controller = Get.find<AuthController>();
  var userType = DbHelper.getUserType();
  @override
  void initState() {
    super.initState();

    controller.setUpEditProflile();
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;


    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: "Edit Profile",
        showBackButton: true,
        textColor: Colors.white,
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTexts(
                          textValue: "Phone Number",
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 5),
                        CustomTextField(
                          hintText: "Enter",
                          keyboardType: TextInputType.phone,
                          backgroundColor: Colors.transparent,
                          controller: controller.phoneEditProfile,
                          isReadOnly: true,
                        ),
                        const SizedBox(height: 16),

                        if (userType == true) ... [
                          AppTexts(
                            textValue: "First Name",
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                          const SizedBox(height: 5),
                          CustomTextField(
                            hintText: "Enter",
                            backgroundColor: Colors.transparent,
                            controller: controller.firstNameEdit,
                          ),
                          const SizedBox(height: 16),

                          AppTexts(
                            textValue: "Last Name",
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                          const SizedBox(height: 5),
                          CustomTextField(
                            hintText: "Enter",
                            backgroundColor: Colors.transparent,
                            controller: controller.lastNameEdit,
                          ),
                          const SizedBox(height: 16),
                        ] else ... [

                          AppTexts(
                            textValue: "Username",
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                          const SizedBox(height: 5),
                          CustomTextField(
                            hintText: "Enter",
                            backgroundColor: Colors.transparent,
                            controller: controller.usernameEdit,
                          ),
                          const SizedBox(height: 16),

                          AppTexts(
                            textValue: "People Count*",
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                          SizedBox(height: 5),
                          CustomTextField(
                            hintText: "4",
                            backgroundColor: Colors.transparent,
                            keyboardType: TextInputType.number,
                            controller: controller.peopleCountEditProfile,
                          ),
                          SizedBox(height: 16),

                          AppTexts(
                            textValue: "Address",
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                          SizedBox(height: 5),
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

                                controller.addressEditProfile.text = '$state';
                                controller.addressEditProfileString.value = '$state';
                                controller.currentLocationEditProfile = LatLng(result['lat'], result['lng']);
                              }
                            },
                            child: AbsorbPointer(
                              child: CustomTextField(
                                hintText: "Search address manually",
                                backgroundColor: Colors.transparent,
                                controller: controller.addressEditProfile,
                              ),
                            ),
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
                                btnColor: controller.isPetEditProfile  == "1" ? AppColors.buttonColor.withOpacity(0.3) : Colors.transparent,
                                btnTextColor: Colors.black,
                                borderWidth: 1,
                                borderColor: controller.isPetEditProfile  == "1" ? AppColors.buttonColor : AppColors.borderColor,
                                height: 44,
                                leading: Image.asset(
                                  Assets.icPet,
                                  width: 20,
                                  height: 20,
                                ),
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                  setState(() {
                                    controller.isPetEditProfile.value = controller.isPetEditProfile.value == '0' ? '1' : '0';
                                  });
                                },
                              ),
                              SizedBox(width: 15),
                              CustomButton(
                                title: "Disabled",
                                btnColor: controller.isDisableProfile  == "1" ? AppColors.buttonColor.withOpacity(0.3) : Colors.transparent,
                                btnTextColor: Colors.black,
                                borderWidth: 1,
                                borderColor: controller.isDisableProfile  == "1" ? AppColors.buttonColor : AppColors.borderColor,
                                height: 44,
                                leading: Image.asset(
                                  Assets.icDisabled,
                                  width: 20,
                                  height: 20,
                                ),
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                  setState(() {
                                    controller.isDisableProfile.value = controller.isDisableProfile.value == '0' ? '1' : '0';
                                  });
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                        ],




                        AppTexts(
                          textValue: "Password (leave blank to keep unchanged)",
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 5),
                        CustomTextField(
                          hintText: "Enter",
                          backgroundColor: Colors.transparent,
                          controller: controller.passwordEdit,
                        ),
                        const SizedBox(height: 16),

                        CustomButton(
                          title: "Edit Profile",
                          btnColor: AppColors.buttonColor,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          onTap: () {
                            controller.validateEditProfile();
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
