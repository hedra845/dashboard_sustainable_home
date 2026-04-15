import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/stats_card.dart';
import '../controllers/overview_controller.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OverviewController());

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overview',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: controller.fetchStats,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Stats',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: 'Total Users',
                    value: controller.totalUsers.value.toString(),
                    icon: Icons.people,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: StatsCard(
                    title: 'Total Challenges',
                    value: controller.totalChallenges.value.toString(),
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: StatsCard(
                    title: 'CO2 Saved (kg)',
                    value: controller.totalCo2Saved.value.toStringAsFixed(1),
                    icon: Icons.eco,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: StatsCard(
                    title: 'Active Stories',
                    value: controller.totalStories.value.toString(),
                    icon: Icons.book,
                    color: Colors.orange,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 40),
          Text(
            'System Status',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView(
                children: [
                  _buildStatusItem(
                    'Database Connection',
                    'Connected',
                    Colors.green,
                  ),
                  const Divider(),
                  _buildStatusItem('Supabase API', 'Online', Colors.green),
                  const Divider(),
                  _buildStatusItem('Storage Service', 'Online', Colors.green),
                  const Divider(),
                  _buildStatusItem(
                    'Authentication Service',
                    'Online',
                    Colors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, String status, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                status,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
