
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/challenges_controller.dart';
import '../models/challenge.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChallengesController());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Manage Challenges',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showChallengeDialog(context, controller),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Challenge'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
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
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.challenges.isEmpty) {
                    return const Center(child: Text('No challenges found.'));
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        columnSpacing: 40,
                        headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                        columns: const [
                          DataColumn(label: Text('ID')),
                          DataColumn(label: Text('Title (EN)')),
                          DataColumn(label: Text('Title (AR)')),
                          DataColumn(label: Text('CO2 Delta')),
                          DataColumn(label: Text('Waste Delta')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: controller.challenges.map<DataRow>((challenge) {
                          return DataRow(
                            cells: [
                              DataCell(Text(challenge.id)),
                              DataCell(Text(challenge.titleEn)),
                              DataCell(Text(challenge.titleAr)),
                              DataCell(
                                Text(challenge.impactCo2Delta.toString()),
                              ),
                              DataCell(
                                Text(challenge.impactWasteDelta.toString()),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        challenge.active
                                            ? Colors.green[100]
                                            : Colors.red[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    challenge.active ? 'Active' : 'Inactive',
                                    style: TextStyle(
                                      color:
                                          challenge.active
                                              ? Colors.green[800]
                                              : Colors.red[800],
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      onPressed:
                                          () => _showChallengeDialog(
                                            context,
                                            controller,
                                            challenge: challenge,
                                          ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed:
                                          () => controller.deleteChallenge(
                                            challenge.id,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChallengeDialog(BuildContext context, ChallengesController controller, {Challenge? challenge}) {
    final titleEnController = TextEditingController(text: challenge?.titleEn);
    final titleArController = TextEditingController(text: challenge?.titleAr);
    final co2Controller = TextEditingController(text: challenge?.impactCo2Delta.toString() ?? '0.0');
    final wasteController = TextEditingController(text: challenge?.impactWasteDelta.toString() ?? '0.0');
    final active = (challenge?.active ?? true).obs;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(challenge == null ? 'Add Challenge' : 'Edit Challenge'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleEnController, decoration: const InputDecoration(labelText: 'Title (EN)')),
              TextField(controller: titleArController, decoration: const InputDecoration(labelText: 'Title (AR)')),
              TextField(controller: co2Controller, decoration: const InputDecoration(labelText: 'CO2 Impact Delta')),
              TextField(controller: wasteController, decoration: const InputDecoration(labelText: 'Waste Impact Delta')),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Active:'),
                  Obx(() => Switch(
                    value: active.value,
                    onChanged: (v) => active.value = v,
                  )),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newChallenge = Challenge(
                id: challenge?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                titleEn: titleEnController.text,
                titleAr: titleArController.text,
                impactCo2Delta: double.tryParse(co2Controller.text) ?? 0.0,
                impactWasteDelta: double.tryParse(wasteController.text) ?? 0.0,
                active: active.value,
                sortOrder: challenge?.sortOrder ?? 0,
                createdAt: challenge?.createdAt ?? DateTime.now(),
              );
              if (challenge == null) {
                controller.addChallenge(newChallenge);
              } else {
                controller.updateChallenge(newChallenge);
              }
              Navigator.pop(context);
            },
            child: Text(challenge == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }
}
