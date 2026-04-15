import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/storage/v1/object/videos/test_upload.txt');
  final response = await http.post(
    url, 
    headers: {
      'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
      'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
      'Content-Type': 'text/plain'
    },
    body: 'Hello World'
  );
  
  print('HTTP Response Status: ${response.statusCode}');
  print('HTTP Response Body: ${response.body}');
}
