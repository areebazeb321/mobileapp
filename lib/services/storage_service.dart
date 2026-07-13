import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Upload image from File (for mobile)
  Future<String> uploadImage(File imageFile, String folder) async {
    try {
      String userId = _auth.currentUser!.uid;
      String fileName = path.basename(imageFile.path);
      String uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      String storagePath = '$folder/$userId/$uniqueName';

      Reference ref = _storage.ref().child(storagePath);
      TaskSnapshot uploadTask = await ref.putFile(imageFile);
      String downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Upload image from bytes (works on web and mobile)
  Future<String> uploadImageBytes(
    Uint8List bytes,
    String fileName,
    String folder,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      String userId = user.uid;
      String uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      String storagePath = '$folder/$userId/$uniqueName';

      print('📤 Uploading to: $storagePath');
      print('📤 File size: ${bytes.length} bytes');

      Reference ref = _storage.ref().child(storagePath);

      // Try with timeout
      try {
        final uploadTask = ref.putData(bytes);
        final TaskSnapshot snapshot = await uploadTask.timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Upload timeout after 30 seconds');
          },
        );

        print('✅ Upload completed!');
        String downloadUrl = await snapshot.ref.getDownloadURL();
        print('✅ Download URL: $downloadUrl');
        return downloadUrl;
      } catch (e) {
        print('❌ Upload error: $e');
        throw Exception('Upload failed: $e');
      }
    } catch (e) {
      print('❌ Upload failed: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Delete image from storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }
}
