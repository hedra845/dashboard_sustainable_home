
import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Checking quiz_questions table info...');
    final response = await supabase.from('quiz_questions').select().limit(1);
    if (response.isNotEmpty) {
      print('First row: ${response.first}');
      print('Columns: ${response.first.keys.toList()}');
    } else {
      print('Table is empty');
    }
  } catch (e) {
    print('Error: $e');
  }
}
