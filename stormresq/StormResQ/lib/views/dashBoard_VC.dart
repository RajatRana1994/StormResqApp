import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/helpler_classes/app_text.dart';
import 'package:stormresq/helpler_classes/custom_Button.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:stormresq/generated/assets.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:stormresq/network/user_preference.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stormresq/helpler_classes/appBar.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stormresq/routes/app_routes.dart';


class DashboardVc extends StatefulWidget {
  const DashboardVc({super.key});

  @override
  State<DashboardVc> createState() => _DashboardVcState();
}

class _DashboardVcState extends State<DashboardVc> {
  final RescueController controller = Get.find<RescueController>();
  bool isUserType = false;
  String selectedStatus = 'All';

  @override
  void initState() {
    super.initState();
    isUserType = DbHelper.getUserType() == true;

    if (isUserType) {

      Future.delayed(Duration.zero, () async {
        await controller.saveFireBaseToken();
      });
      Future.microtask(() async {
        await controller.loadDashBoardData();
      });
    } else {
      Future.delayed(Duration.zero, () async {
        await controller.loadRescues("Available");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: (isUserType == true) ? "Dashboard" : "Request Rescue",
        textColor: Colors.white,
        showBackButton: false,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5A788A), Color(0xFF435971)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          top: true,
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            child: isUserType
                ? DashboardDataView()
                : Column(
              children: [
                // 🔽 Dropdown filter at top
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedStatus,
                        icon: const Icon(Icons.arrow_drop_down,
                            color: Colors.black),
                        items: const [
                          DropdownMenuItem(
                              value: 'All', child: Text('All')),
                          DropdownMenuItem(
                              value: 'Pending', child: Text('Pending')),
                          DropdownMenuItem(
                              value: 'Assigned',
                              child: Text('Assigned')),
                          DropdownMenuItem(
                              value: 'Completed',
                              child: Text('Completed')),
                          DropdownMenuItem(
                              value: 'Cancelled',
                              child: Text('Canceled')),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() => selectedStatus = value);

                          // Call controller to reload based on filter
                          await controller.loadRescues(
                              value == 'All' ? "Available" : value);
                        },
                      ),
                    ),
                  ),
                ),

                // 🔽 List view below dropdown
                Expanded(child: RescueListView()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Dashboard view for user type
// ---------------------------------------------------------------
class DashboardDataView extends StatelessWidget {
  final RescueController controller = Get.find<RescueController>();

  DashboardDataView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final dashboard = controller.dashBoardData.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildDashboardItem(
            title: "Assigned Rescues",
            value: dashboard.assignedRescues?.toString() ?? '0',
          ),
          const SizedBox(height: 20),
          _buildDashboardItem(
            title: "Completed Rescues",
            value: dashboard.completedRescues?.toString() ?? '0',
          ),
          const SizedBox(height: 20),
          _buildDashboardItem(
            title: "Cancelled Rescues",
            value: dashboard.cancelledRescues?.toString() ?? '0',
          ),
        ],
      );
    });
  }

  Widget _buildDashboardItem({required String title, required String value}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// Rescue List View with status color badge
// ---------------------------------------------------------------
class RescueListView extends StatelessWidget {
  final RescueController controller = Get.find<RescueController>();

  RescueListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.0),
      padding: const EdgeInsets.all(0),
      child: Obx(() {
        final rescues = controller.rescues;

        if (rescues.isEmpty) {
          return const Center(
            child: Text(
              "No rescues available.",
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }

        return ListView.builder(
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
                  AppTexts(
                    textValue:
                    controller.formatDate(rescue.created_at ?? ''),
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
                          text: rescue.address ?? '',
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
                  Text.rich(
                    TextSpan(
                      text: "Status:- ",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(rescue.status ?? ''),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              (rescue.status ?? '').capitalizeFirst!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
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
                          final Uri phoneUri = Uri(scheme: 'tel', path: phone);
                          if (await canLaunchUrl(phoneUri)) {
                            await launchUrl(phoneUri);
                          } else {
                            print('Could not launch dialer');
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  if (rescue.needs_disabled == 1 || rescue.needs_pet == 1) ...[
                    Row(
                      children: [
                        if (rescue.needs_pet == 1) ...[
                          CustomButton(
                            title: "Pet",
                            btnColor:
                            AppColors.buttonColor.withOpacity(0.3),
                            btnTextColor: Colors.black,
                            borderWidth: 1,
                            borderColor: AppColors.buttonColor,
                            height: 30,
                            leading: Image.asset(
                              Assets.icPet,
                              width: 20,
                              height: 20,
                            ),
                            onTap: () {},
                          ),
                          const SizedBox(width: 15),
                        ],
                        if (rescue.needs_disabled == 1) ...[
                          CustomButton(
                            title: "Disabled",
                            btnColor:
                            AppColors.buttonColor.withOpacity(0.3),
                            btnTextColor: Colors.black,
                            borderWidth: 1,
                            borderColor: AppColors.buttonColor,
                            height: 30,
                            leading: Image.asset(
                              Assets.icDisabled,
                              width: 20,
                              height: 20,
                            ),
                            onTap: () {},
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            );
          },
        );
      }),
    );
  }
}

// ---------------------------------------------------------------
// Helper: Get status color
// ---------------------------------------------------------------
Color _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return Colors.yellow.shade700;
    case 'assigned':
      return Colors.blue.shade600;
    case 'completed':
      return Colors.green.shade600;
    case 'canceled':
      return Colors.red.shade600;
    default:
      return Colors.grey.shade400;
  }
}
