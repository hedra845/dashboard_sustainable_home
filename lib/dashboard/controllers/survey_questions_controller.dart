
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/survey_question.dart';

class SurveyQuestionsController extends GetxController {
  final _supabase = Supabase.instance.client;
  var questions = <SurveyQuestion>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchQuestions();
  }

  Future<void> fetchQuestions() async {
    isLoading.value = true;
    try {
      final response = await _supabase
          .from('survey_questions')
          .select()
          .order('sort_order', ascending: true);
      
      final List<dynamic> data = response;
      questions.value = data.map((json) => SurveyQuestion.fromJson(json)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch survey questions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addQuestion(SurveyQuestion question) async {
    try {
      final data = question.toJson();
      data.remove('id');
      await _supabase.from('survey_questions').insert(data);
      fetchQuestions();
      Get.snackbar('Success', 'Question added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add question: $e');
    }
  }

  Future<void> updateQuestion(SurveyQuestion question) async {
    try {
      await _supabase
          .from('survey_questions')
          .update(question.toJson())
          .eq('id', question.id);
      
      int index = questions.indexWhere((q) => q.id == question.id);
      if (index != -1) {
        questions[index] = question;
      }
      Get.snackbar('Success', 'Question updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update question: $e');
    }
  }

  Future<void> deleteQuestion(String id) async {
    try {
      await _supabase.from('survey_questions').delete().eq('id', id);
      questions.removeWhere((q) => q.id == id);
      Get.snackbar('Success', 'Question deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete question: $e');
    }
  }

  Future<void> reorderQuestions(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = questions.removeAt(oldIndex);
    questions.insert(newIndex, item);

    try {
      final futures = <Future>[];
      for (int i = 0; i < questions.length; i++) {
        if (questions[i].sortOrder != i) {
          questions[i] = questions[i].copyWith(sortOrder: i);
          futures.add(
            _supabase
                .from('survey_questions')
                .update({'sort_order': i})
                .eq('id', questions[i].id)
          );
        }
      }
      
      await Future.wait(futures);
    } catch (e) {
      fetchQuestions();
      Get.snackbar('Error', 'Failed to update order: $e');
    }
  }
}
