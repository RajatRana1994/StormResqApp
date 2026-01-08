import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/helpler_classes/placePicker.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/services.dart';

class InitformVc extends StatefulWidget {
  const InitformVc({super.key});

  @override
  State<InitformVc> createState() => _InitformVcState();
}



class _InitformVcState extends State<InitformVc> {
  final AuthController controller = Get.find<AuthController>();

  bool showingCustomAddress = false;

  @override
  void initState() {
    super.initState();

    // Load assigned rescues when the screen loads
    Future.delayed(Duration.zero, () async {
      await controller.getCurrentLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: "Get Evacuation Help",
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
                    Row(
                      children: [
                        CustomButton(
                          title: "Enter address manually",
                          height: 48,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          btnColor: Colors.transparent,
                          btnTextColor: Colors.black,
                          horizontalPadding: 0,
                          leading: Image.asset(
                            showingCustomAddress
                                ? Assets.ic_check_selected
                                : Assets.ic_check,
                            width: 20,
                            height: 20,
                          ),
                          onTap: () {
                            setState(() {
                              showingCustomAddress = !showingCustomAddress;
                            });
                          },
                        ),
                      ],
                    ),
                    if (showingCustomAddress == true) ... [
                      GestureDetector(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PlacePickerPage(),
                            ),
                          );

                          if (result is Map) {
                            final state = result['state'] ?? '';
                            final country = result['country'] ?? '';

                            controller?.address.text = '$state, $country';
                            controller?.addressString.value = '$state, $country';
                            controller.currentLocation = LatLng(result['lat'], result['lng']);
                            // snapshot.c.text =
                            //     result['country'] ?? '';
                            // snapshot.stateController.text =
                            //     result['state'] ?? '';
                            // snapshot.lat = result['lat'];
                            // snapshot.lng = result['lng'];
                          }
                        },



                        child: AbsorbPointer( // Prevents keyboard/input
                          child: CustomTextField(
                            hintText: "Search address manually",
                            backgroundColor: Colors.transparent,
                            controller: controller.address,
                          ),
                        ),
                      ),
                      SizedBox(height: 5),

                    ],
                    Obx(() => AppTexts(
                      textValue: controller.addressString.value,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    )),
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
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        USPhoneNumberFormatter(),
                      ],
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
                      hintText: "We're on out roof.",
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

                    AppTexts(
                      textValue: "Are you requesting help for:",
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        CustomButton(
                          title: "For Myself",
                          height: 48,
                          fontSize: 14,

                          btnColor: Colors.transparent,
                          btnTextColor: Colors.black,
                          horizontalPadding: 0,
                          leading: Image.asset(
                            controller.helpType == Selection.myself
                                ? Assets.ic_check_selected
                                : Assets.ic_check,
                            width: 20,
                            height: 20,
                          ),
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() {
                              controller.helpType = Selection.myself;
                            });
                          },
                        ),
                        SizedBox(width: 20),
                        CustomButton(
                          title: "On Someone’s Behalf",
                          height: 48,
                          btnColor: Colors.transparent,
                          btnTextColor: Colors.black,
                          horizontalPadding: 0,
                          leading: Image.asset(
                            controller.helpType == Selection.someoneElse
                                ? Assets.ic_check_selected
                                : Assets.ic_check,
                            width: 20,
                            height: 20,
                          ),
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() {
                              controller.helpType = Selection.someoneElse;
                            });
                          },
                        ),
                      ],
                    ),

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
                                  "FloridaHelp.Live is volunteer-run. By continuing, you accept our ",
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
                    SizedBox(height: 5),
                    Row(
                      children: [
                        AppTexts(
                          textValue: "Are you a rescuer, then login",
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(width: 4),
                        CustomButton(
                          title: "Here",
                          btnTextColor: AppColors.buttonColor,
                          btnColor: Colors.transparent,
                          fontWeight: FontWeight.bold,
                          horizontalPadding: 0,
                          fontSize: 15,
                          underline: true,
                          onTap: () {
                            Get.toNamed(AppRoutes.loginScreen);
                          },
                        ),
                      ],
                    ),
                    CustomButton(
                      title: "Submit Request",
                      btnColor: AppColors.buttonColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        controller.validateForm();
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



class USPhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Only keep digits, limit to max 11 (1 country code + 10 digits)
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > 11) {
      digitsOnly = digitsOnly.substring(0, 11);
    }

    StringBuffer buffer = StringBuffer();

    for (int i = 0; i < digitsOnly.length; i++) {
      if (i == 0) {
        buffer.write(digitsOnly[i]); // Country code
      } else if (i == 1) {
        buffer.write(' (${digitsOnly[i]}'); // Start area code
      } else if (i > 1 && i < 4) {
        buffer.write(digitsOnly[i]); // Continue area code
      } else if (i == 4) {
        buffer.write(') ${digitsOnly[i]}'); // Close area code + space
      } else if (i > 4 && i < 7) {
        buffer.write(digitsOnly[i]); // Continue middle part
      } else if (i == 7) {
        buffer.write('-${digitsOnly[i]}'); // Add dash
      } else {
        buffer.write(digitsOnly[i]); // Last digits
      }
    }

    String formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

