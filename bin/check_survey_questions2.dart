import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Checking survey_questions2...');
    final response = await supabase.from('survey_questions2').select().limit(1);
    print('survey_questions2 Data: $response');
  } catch (e) {
    print('Error fetching survey_questions2: $e');
  }
}
