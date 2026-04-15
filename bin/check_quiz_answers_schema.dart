
import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Checking quiz_answers columns...');
    final response = await supabase.from('quiz_answers').select().limit(1);
    if (response.isNotEmpty) {
      print('Columns: ${response.first.keys.toList()}');
      print('First row: ${response.first}');
    } else {
      print('No data found in quiz_answers');
    }
  } catch (e) {
    print('Error: $e');
  }
}
