import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class ImagePickerController extends GetxController {
  RxString imagePath = ''.obs;
  RxInt originalSize = 0.obs;
  RxInt compressedSize = 0.obs;

  final ImagePicker _picker = ImagePicker();

  // Gallery picker
  Future<void> getImageFromGallery() async {
    final XFile? pickedImage = await _picker.pickImage(source: ImageSource.gallery);
    await _handlePickedImage(pickedImage);
  }

  // Camera picker
  Future<void> getImageFromCamera() async {
    final XFile? pickedImage = await _picker.pickImage(source: ImageSource.camera);
    await _handlePickedImage(pickedImage);
  }

  // Common handler
  Future<void> _handlePickedImage(XFile? pickedImage) async {
    if (pickedImage == null) {
      print('No image selected');
      return;
    }

    final File imageFile = File(pickedImage.path);
    originalSize.value = (imageFile.lengthSync() / 1024).round(); // KB

    // Compress and convert XFile → File
    final File? compressedFile = await _compressImage(imageFile);
    if (compressedFile != null) {
      imagePath.value = compressedFile.path;
      compressedSize.value = (compressedFile.lengthSync() / 1024).round();
      print('Original Size: ${originalSize.value} KB');
      print('Compressed Size: ${compressedSize.value} KB');
    } else {
      print('Compression failed');
    }
  }

  Future<File?> _compressImage(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Compress & XFile → File
      final XFile? xResult = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        quality: 70,
      );

      if (xResult == null) return null;
      return File(xResult.path); // Convert XFile → File
    } catch (e) {
      print('Error compressing image: $e');
      return null;
    }
  }
}
