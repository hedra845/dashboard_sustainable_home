import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/support_messages');
  final body = {
      'user_id': '6d899a81-9bee-4c8b-b1d6-7af2a1111111',
      'content': 'Test insert from Dart HTTP',
      'is_admin': true
  };
  
  final response = await http.post(
      url, 
      headers: {
        'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
        'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation'
      },
      body: jsonEncode(body)
  );
  
  print(response.statusCode);
  print(response.body);
}
