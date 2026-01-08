import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/helpler_classes/placePicker.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:stormresq/views/initform_VC.dart';

class AddRequest extends StatefulWidget {
  const AddRequest({super.key});

  @override
  State<AddRequest> createState() => _AddRequestState();
}

class _AddRequestState extends State<AddRequest> {
  final controller = Get.find<AuthController>();


  @override
  void initState() {
    super.initState();
    controller.setUpAddRequestData();
    // Load assigned rescues when the screen loads
    Future.delayed(Duration.zero, () async {
      await controller.getCurrentLocation();
    });

    Future.delayed(Duration.zero, () async {
      await controller.saveFireBaseToken();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: "Request Rescue",
        textColor: Colors.white,
        showBackButton: false,

        backgroundColor: Colors.transparent,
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
          top: false, // you're already adding top padding manually
          child: Padding(
            padding: EdgeInsets.only(
              top: topPadding,
              left: 20,
              right: 20,
              bottom: 20, // extra spacing from bottom edge
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20), // Rounded corners
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20), // Optional inner padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
print(result);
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
                    SizedBox(height: 5),


                    AppTexts(
                      textValue: "Phone Number*",
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: 5),
                    CustomTextField(
                      hintText: "1 (813) 485-1234",
                      backgroundColor: Colors.transparent,
                      keyboardType: TextInputType.number,
                      controller: controller.phone,
                      // inputFormatters: [
                      //   FilteringTextInputFormatter.digitsOnly,
                      //   USPhoneNumberFormatter(),
                      // ],
                    ),
                    SizedBox(height: 16),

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
                      controller: controller.peopleCount,
                    ),
                    SizedBox(height: 16),

                    AppTexts(
                      textValue: "Situation*",
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: 5),
                    CustomTextField(
                      hintText: "We're on our roof.",
                      backgroundColor: Colors.transparent,
                      maxLine: 4,
                      controller: controller.situation,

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
                    SizedBox(height: 16),

                    CustomButton(
                      title: "Submit Request",
                      btnColor: AppColors.buttonColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        controller.validateRequestForm();
                      },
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
}
