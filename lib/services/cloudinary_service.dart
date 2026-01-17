import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';

class CloudinaryService {
  // Replace 'YOUR_CLOUD_NAME' with your actual Cloudinary cloud name from the dashboard
  final String cloudName = "diaz4blcu"; 
  
  // NOTE: For better security, use an 'unsigned upload preset' from Cloudinary Settings > Upload
  final String uploadPreset = "couple_app_preset";

  late CloudinaryPublic _cloudinary;

  CloudinaryService() {
    _cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);
  }

  Future<String?> uploadImage(String filePath) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(filePath, resourceType: CloudinaryResourceType.Image),
      );
      return response.secureUrl;
    } catch (e) {
      debugPrint("Cloudinary Upload Error: $e");
      return null;
    }
  }
}
