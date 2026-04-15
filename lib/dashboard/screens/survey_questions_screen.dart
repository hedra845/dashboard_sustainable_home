
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/survey_questions_controller.dart';
import '../models/survey_question.dart';

class SurveyQuestionsScreen extends StatelessWidget {
  const SurveyQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SurveyQuestionsController());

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
                  'Survey Questions',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showQuestionDialog(context, controller),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Question'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ReorderableListView.builder(
                  itemCount: controller.questions.length,
                  onReorder: (oldIndex, newIndex) {
                    controller.reorderQuestions(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final question = controller.questions[index];
                    return Card(
                      key: ValueKey(question.id),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        title: Text(question.questionEn),
                        subtitle: Text('Type: ${question.type} - Options: ${question.optionsEn.length} - Order: ${question.sortOrder}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showQuestionDialog(context, controller, question: question),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => controller.deleteQuestion(question.id),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.drag_handle, color: Colors.grey),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuestionDialog(BuildContext context, SurveyQuestionsController controller, {SurveyQuestion? question}) {
    final questionEn = TextEditingController(text: question?.questionEn);
    final questionAr = TextEditingController(text: question?.questionAr);
    final optionsEn = TextEditingController(text: question?.optionsEn.join(', '));
    final optionsAr = TextEditingController(text: question?.optionsAr.join(', '));
    final type = TextEditingController(text: question?.type ?? 'radio');
    final sortOrder = TextEditingController(text: question?.sortOrder.toString() ?? '0');
    final required = (question?.required ?? true).obs;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(question == null ? 'Add Question' : 'Edit Question'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: questionEn, decoration: const InputDecoration(labelText: 'Question (EN)')),
              TextField(controller: questionAr, decoration: const InputDecoration(labelText: 'Question (AR)')),
              TextField(controller: optionsEn, decoration: const InputDecoration(labelText: 'Options (EN, comma separated)')),
              TextField(controller: optionsAr, decoration: const InputDecoration(labelText: 'Options (AR, comma separated)')),
              TextField(controller: type, decoration: const InputDecoration(labelText: 'Type (radio, checkbox, text)')),
              TextField(
                controller: sortOrder, 
                decoration: const InputDecoration(labelText: 'Sort Order'),
                keyboardType: TextInputType.number,
              ),
              Obx(() => CheckboxListTile(
                title: const Text('Required'),
                value: required.value,
                onChanged: (v) => required.value = v ?? true,
              )),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newQuestion = SurveyQuestion(
                id: question?.id ?? '',
                questionEn: questionEn.text,
                questionAr: questionAr.text,
                optionsEn: optionsEn.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                optionsAr: optionsAr.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                type: type.text,
                required: required.value,
                sortOrder: int.tryParse(sortOrder.text) ?? (question?.sortOrder ?? 0),
                createdAt: question?.createdAt ?? DateTime.now(),
              );
              if (question == null) {
                controller.addQuestion(newQuestion);
              } else {
                controller.updateQuestion(newQuestion);
              }
              Get.back();
            },
            child: Text(question == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }
}
