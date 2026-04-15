
import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Checking quiz_questions join...');
    final response = await supabase.from('quiz_answers').select('*, quiz_questions(*)').limit(1);
    print('Response: $response');
  } catch (e) {
    print('Error: $e');
  }
}
