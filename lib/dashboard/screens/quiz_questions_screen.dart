
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/quiz_questions_controller.dart';
import '../models/quiz_question.dart';

class QuizQuestionsScreen extends StatelessWidget {
  const QuizQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QuizQuestionsController());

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
                  'Quiz Questions',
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
                return ListView.builder(
                  itemCount: controller.questions.length,
                  itemBuilder: (context, index) {
                    final question = controller.questions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        title: Text(question.questionEn),
                        subtitle: Text('${question.optionsEn.length} options - Correct: ${question.correctIndex}'),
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

  void _showQuestionDialog(BuildContext context, QuizQuestionsController controller, {QuizQuestion? question}) {
    final questionEn = TextEditingController(text: question?.questionEn);
    final questionAr = TextEditingController(text: question?.questionAr);
    final optionsEn = TextEditingController(text: question?.optionsEn.join(', '));
    final optionsAr = TextEditingController(text: question?.optionsAr.join(', '));
    final correctIndex = TextEditingController(text: question?.correctIndex.toString() ?? '0');
    final sortOrder = TextEditingController(text: question?.sortOrder.toString() ?? '0');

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
              TextField(controller: optionsEn, decoration: const InputDecoration(labelText: 'Options (EN, separated by comma)')),
              TextField(controller: optionsAr, decoration: const InputDecoration(labelText: 'Options (AR, separated by comma)')),
              TextField(controller: correctIndex, decoration: const InputDecoration(labelText: 'Correct Index (0-based)')),
              TextField(controller: sortOrder, decoration: const InputDecoration(labelText: 'Sort Order')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newQuestion = QuizQuestion(
                id: question?.id ?? '',
                questionEn: questionEn.text,
                questionAr: questionAr.text,
                optionsEn: optionsEn.text.split(',').map((e) => e.trim()).toList(),
                optionsAr: optionsAr.text.split(',').map((e) => e.trim()).toList(),
                correctIndex: int.tryParse(correctIndex.text) ?? 0,
                sortOrder: int.tryParse(sortOrder.text) ?? 0,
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
