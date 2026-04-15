import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/welcome_banner?id=eq.7b36371d-8ebb-4b05-b906-8db5fb28038c');
  final body = {
      'subtitle_en': 'Updated text test'
  };
  
  final response = await http.patch(
      url, 
      headers: {
        'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
        'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation'
      },
      body: jsonEncode(body)
  );
  
  print('HTTP Response Status: ${response.statusCode}');
  print('HTTP Response Body: ${response.body}');
}
