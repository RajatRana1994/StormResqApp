import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/customTextField.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/routes/app_pages.dart';
import 'package:stormresq/routes/app_routes.dart';
import 'package:flutter/gestures.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';


class ForgetPasswordVc extends StatefulWidget {
  const ForgetPasswordVc({super.key});

  @override
  State<ForgetPasswordVc> createState() => _ForgetPasswordVcState();
}

class _ForgetPasswordVcState extends State<ForgetPasswordVc> {
  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // User & Rescuer
      child: Scaffold(
        appBar: CustomAppBar(
          title: "Forgot Password",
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
                margin: const EdgeInsets.symmetric(horizontal: 16),
                constraints: const BoxConstraints(
                  maxWidth: 400,   // popup width
                  maxHeight: 300, // popup height
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tabs
                      Container(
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

                      // Tab contents
                      Expanded(
                        child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildForgotForm(isRescuer: false),
                            _buildForgotForm(isRescuer: true),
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
      ),
    );
  }

  Widget _buildForgotForm({required bool isRescuer}) {
    return Builder(
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomTextField(
                hintText: "Email",
                textCapitalization: TextCapitalization.none,
                backgroundColor: Colors.transparent,
                keyboardType: TextInputType.emailAddress,
                controller: controller.forgotPasswordEmail,
              ),
              const SizedBox(height: 30),
              CustomButton(
                title: "Submit",
                btnColor: AppColors.buttonColor,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                onTap: () {
                  final tabIndex = DefaultTabController.of(context)?.index ?? 0;
                  if (tabIndex == 0) {
                    // User tab
                    print('keshav');
                    controller.validateForgetPassword(false);
                  } else {
                    print('kumar');
                    // Rescuer tab
                    controller.validateForgetPassword(true);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

}
