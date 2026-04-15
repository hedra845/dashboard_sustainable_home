import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/challenge.dart';

class ChallengesController extends GetxController {
  final _supabase = Supabase.instance.client;
  var challenges = <Challenge>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchChallenges();
  }

  Future<void> fetchChallenges() async {
    isLoading.value = true;
    try {
      final response = await _supabase
          .from('challenges')
          .select()
          .order('sort_order', ascending: true);

      final List<dynamic> data = response;
      challenges.value = data.map((json) => Challenge.fromJson(json)).toList();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch challenges: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addChallenge(Challenge challenge) async {
    try {
      final data = challenge.toJson();
      // Remove ID for auto-generation if it's a new challenge
      data.remove('id');

      await _supabase.from('challenges').insert(data);
      fetchChallenges(); // Refresh list
      Get.snackbar('Success', 'Challenge added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add challenge: $e');
    }
  }

  Future<void> updateChallenge(Challenge challenge) async {
    try {
      await _supabase
          .from('challenges')
          .update(challenge.toJson())
          .eq('id', challenge.id);

      int index = challenges.indexWhere((c) => c.id == challenge.id);
      if (index != -1) {
        challenges[index] = challenge;
      }
      Get.snackbar('Success', 'Challenge updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update challenge: $e');
    }
  }

  Future<void> deleteChallenge(String id) async {
    try {
      await _supabase.from('challenges').delete().eq('id', id);
      challenges.removeWhere((c) => c.id == id);
      Get.snackbar('Success', 'Challenge deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete challenge: $e');
    }
  }
}
