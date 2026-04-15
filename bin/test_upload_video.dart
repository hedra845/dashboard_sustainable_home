import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
    url: 'https://aogfmteghpjhyccxrcjm.supabase.co',
    anonKey: 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  final supabase = Supabase.instance.client;
  
  try {
    Uint8List dummyBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
    
    await supabase.storage.from('videos').uploadBinary(
      'educational_videos/test_dummy.mp4',
      dummyBytes,
      fileOptions: const FileOptions(contentType: 'video/mp4'),
    );
    print('Upload successful!');
  } catch (e) {
    print('Upload failed: $e');
  }
}
