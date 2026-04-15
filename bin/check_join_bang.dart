
import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Trying join with ! syntax...');
    final response = await supabase.from('quiz_answers').select('*, profiles!user_id(full_name)').limit(1);
    print('Response: $response');
  } catch (e) {
    print('Error: $e');
  }
}
