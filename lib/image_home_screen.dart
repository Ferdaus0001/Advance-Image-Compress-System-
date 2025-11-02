import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_compres_hight_to_low_size/widget/custom_profile_widget.dart';


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Screen')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Custom Image Picker Widget
            ImagePickerWidget(
              radius: 50.r, // size of CircleAvatar
              onImagePicked: (File file) {
                // এখানে তুমি API call করতে পারো
                print("Picked Image Path: ${file.path}");
                // উদাহরণ:
                // uploadImageToServer(file);
              },
            ),
              SizedBox(height: 20.h),

          ],
        ),
      ),
    );
  }
}
