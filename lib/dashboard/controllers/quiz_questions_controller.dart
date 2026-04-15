
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quiz_question.dart';

class QuizQuestionsController extends GetxController {
  final _supabase = Supabase.instance.client;
  var questions = <QuizQuestion>[].obs;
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
          .from('quiz_questions')
          .select()
          .order('sort_order', ascending: true);
      
      final List<dynamic> data = response;
      questions.value = data.map((json) => QuizQuestion.fromJson(json)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch quiz questions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addQuestion(QuizQuestion question) async {
    try {
      final data = question.toJson();
      data.remove('id');
      data.remove('created_at');
      // sort_order is GENERATED ALWAYS in the database, so we must remove it
      // to let the database handle its value.
      data.remove('sort_order');
      
      await _supabase.from('quiz_questions').insert(data);
      fetchQuestions();
      Get.snackbar('Success', 'Question added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add question: $e');
    }
  }

  Future<void> updateQuestion(QuizQuestion question) async {
    try {
      await _supabase
          .from('quiz_questions')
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
      await _supabase.from('quiz_questions').delete().eq('id', id);
      questions.removeWhere((q) => q.id == id);
      Get.snackbar('Success', 'Question deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete question: $e');
    }
  }
}
