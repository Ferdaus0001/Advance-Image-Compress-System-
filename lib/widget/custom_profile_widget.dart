
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import '../controller/image_picker_contrler.dart';

class ImagePickerWidget extends StatelessWidget {
  final double radius;
  final Color backgroundColor;

  /// Optional callback when image is picked
  final Function(File file)? onImagePicked;

  ImagePickerWidget({
    super.key,
    this.radius = 60,
    this.backgroundColor = Colors.greenAccent,
    this.onImagePicked,
  });

  final ImagePickerController controller = Get.put(ImagePickerController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  if (controller.imagePath.isEmpty) {
                    _showPickerOptions(context);
                  } else {
                    _showFullScreenImage(context);
                  }
                },
                child: CircleAvatar(
                  radius: radius,
                  backgroundColor: backgroundColor,
                  backgroundImage: controller.imagePath.isNotEmpty
                      ? FileImage(File(controller.imagePath.value))
                      : null,
                  child: controller.imagePath.isEmpty
                      ?   Icon(Icons.camera_alt, size: 40.h)
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: () => _showPickerOptions(context),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding:   EdgeInsets.all(6.sp),
                    child:   Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 24.h,
                    ),
                  ),
                ),
              ),
            ],
          ),
            SizedBox(height: 12.h),
          if (controller.imagePath.isNotEmpty) ...[
            Text('Original: ${controller.originalSize.value} KB'),
            Text('Compressed: ${controller.compressedSize.value} KB'),
            Text(
              'Reduced: ${((controller.originalSize.value - controller.compressedSize.value) / controller.originalSize.value * 100).toStringAsFixed(2)}%',
              style: const TextStyle(color: Colors.green),
            ),
          ],
        ],
      );
    });
  }

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () async {
                await controller.getImageFromGallery();
                if (controller.imagePath.isNotEmpty && onImagePicked != null) {
                  onImagePicked!(File(controller.imagePath.value));
                }
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () async {
                await controller.getImageFromCamera();
                if (controller.imagePath.isNotEmpty && onImagePicked != null) {
                  onImagePicked!(File(controller.imagePath.value));
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,

          body: Center(
            child: PhotoView(
              imageProvider: FileImage(File(controller.imagePath.value)),
              backgroundDecoration: const BoxDecoration(color: Colors.black),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2.0.h,
            ),
          ),
        ),
      ),
    );
  }
}
