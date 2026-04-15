import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/sdg_goals?select=*');
  final response = await http.get(
    url, 
    headers: {
      'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
      'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ'
    }
  );
  
  print('HTTP Response Status: ${response.statusCode}');
  print('HTTP Response Body: ${response.body}');
  
  // Try to update the first row
  if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      if (data.isNotEmpty) {
          final firstId = data.first['id'];
          final updateUrl = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/sdg_goals?id=eq.\$firstId');
          final updateResp = await http.patch(
              updateUrl,
              headers: {
                'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
                'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
                'Content-Type': 'application/json',
                'Prefer': 'return=representation'
              },
              body: jsonEncode({'image_url': 'test_update_from_script'})
          );
          print('Update Response: \${updateResp.statusCode}');
          print('Update Body: \${updateResp.body}');
      }
  }
}
