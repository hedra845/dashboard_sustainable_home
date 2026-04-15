import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OverviewController extends GetxController {
  final _supabase = Supabase.instance.client;

  var totalUsers = 0.obs;
  var totalChallenges = 0.obs;
  var totalStories = 0.obs;
  var totalCo2Saved = 0.0.obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStats();
  }

  Future<void> fetchStats() async {
    isLoading.value = true;
    try {
      // Fetch users count from profiles table
      final usersResponse = await _supabase.from('profiles').select('id');
      totalUsers.value = usersResponse.length;

      // Fetch challenges count
      final challengesResponse = await _supabase
          .from('challenges')
          .select('id');
      totalChallenges.value = challengesResponse.length;

      // Fetch stories count
      final storiesResponse = await _supabase.from('stories').select('id');
      totalStories.value = storiesResponse.length;

      // Fetch sum of co2_saved_kg from profiles
      final co2Response = await _supabase
          .from('profiles')
          .select('co2_saved_kg');
      double sum = 0;
      for (var item in co2Response) {
        sum += (item['co2_saved_kg'] as num).toDouble();
      }
      totalCo2Saved.value = sum;
    } catch (e) {
      debugPrint('Error fetching stats: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
