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
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stormresq/views/tabbar.dart';

import 'package:stormresq/viewmodel/auth_controller.dart';

class LoginVc extends StatefulWidget {
  const LoginVc({Key? key}) : super(key: key);

  @override
  State<LoginVc> createState() => _LoginVcState();
}

class _LoginVcState extends State<LoginVc> {
  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // User & Rescuer
      child: Scaffold(
        appBar: CustomAppBar(
          title: "Login",
          showBackButton: false,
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
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                constraints: const BoxConstraints(
                  maxWidth: 400, // popup width
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // card height adapts to content
                  children: [
                    const TabBar(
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

                    // Fixed height popup content
                    SizedBox(
                      height: 340, // adjust for your form content
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildLoginForm(isRescuer: false),
                          _buildLoginForm(isRescuer: true),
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

  Widget _buildLoginForm({required bool isRescuer}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            hintText: "Email",
            backgroundColor: Colors.transparent,
            keyboardType: TextInputType.emailAddress,
            textCapitalization: TextCapitalization.none,
            controller: controller.phoneLogin,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            hintText: "Password",
            backgroundColor: Colors.transparent,
            isFromPassword: true,
            obscureText: true,
            controller: controller.passwordLogin,
          ),
          const SizedBox(height: 30),
          CustomButton(
            title: "Login",
            btnColor: AppColors.buttonColor,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            onTap: () {
              controller.validateLogin(isRescuer);
            },
          ),
          const SizedBox(height: 10),
          CustomButton(
            title: "Forgot Password",
            btnColor: Colors.transparent,
            btnTextColor: AppColors.buttonColor,
            underline: true,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            onTap: () {
              Get.toNamed(AppRoutes.forgetPasswordScreen);
            },
          ),
          const SizedBox(height: 15),
          Center(
            child: GestureDetector(
              onTap: () {
                Get.toNamed(AppRoutes.signupScreen);
              },
              child: Text.rich(
                TextSpan(
                  text: "Don't have an account ",
                  style: const TextStyle(fontSize: 14),
                  children: [
                    TextSpan(
                      text: "Signup",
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
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

