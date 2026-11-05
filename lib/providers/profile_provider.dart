import 'package:flutter/material.dart';

import '../core/services/profile_service.dart';
import '../models/user_profile_model.dart';

import 'package:image_picker/image_picker.dart';

import 'dart:typed_data';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _service = ProfileService();

  UserProfileModel? profile;
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  Uint8List? profilePhotoBytes;

  // Future<void> loadProfile() async {
  //   // profile = null;
  //   isLoading = true;
  //   errorMessage = null;
  //   notifyListeners();

  //   try {
  //     profile = await _service.getProfile();
  //   } catch (error) {
  //     errorMessage = 'Unable to load profile.';
  //   } finally {
  //     isLoading = false;
  //     notifyListeners();
  //   }
  // }

  Future<void> loadProfile() async {
    isLoading = true;
    errorMessage = null;
    profile = null;
    profilePhotoBytes = null;
    notifyListeners();

    try {
      profile = await _service.getProfile();

      final imagePath = profile?.profileImagePath;

      if (imagePath != null && imagePath.isNotEmpty) {
        try {
          profilePhotoBytes = await _service.getProfilePhoto(imagePath);

          debugPrint('Profile photo loaded successfully');
        } catch (error) {
          // Photo failure should not prevent profile details loading.
          debugPrint('Unable to load profile photo: $error');
        }
      }
    } catch (error) {
      errorMessage = 'Unable to load profile.';
      debugPrint('Profile loading error: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> savePhoto(XFile image) async {
    if (profile == null || isSaving || profile!.isStudent) {
      return false;
    }

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Upload photo and retrieve updated profile.
      final updatedProfile = await _service.updatePhoto(image);

      profile = updatedProfile;

      // Clear the previously displayed image.
      profilePhotoBytes = null;

      final imagePath = updatedProfile.profileImagePath;

      if (imagePath != null && imagePath.isNotEmpty) {
        try {
          profilePhotoBytes = await _service.getProfilePhoto(imagePath);

          debugPrint('Updated profile photo loaded successfully');
        } catch (error) {
          debugPrint('Unable to refresh profile photo: $error');
        }
      }

      debugPrint('Profile photo update completed');
      return true;
    } catch (error) {
      errorMessage = 'Unable to update photo.';
      debugPrint('Photo upload error: $error');
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> removePhoto() async {
    if (profile == null || profile!.isStudent || isSaving) {
      return false;
    }

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Call the real Remove Profile Photo API.
      final updatedProfile = await _service.removePhoto();

      // Update the logged-in user's profile.
      profile = updatedProfile;

      // Remove the old photo from memory.
      profilePhotoBytes = null;

      debugPrint('Profile photo removed successfully');
      debugPrint('Profile image cleared from Provider');

      return true;
    } catch (error) {
      errorMessage = 'Unable to remove photo.';
      debugPrint('Photo removal error: $error');
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> requestPhotoChange(String path) async {
    if (profile == null || !profile!.isStudent || isSaving) {
      return false;
    }

    isSaving = true;
    notifyListeners();

    try {
      await _service.requestStudentPhotoChange(path);

      // Do not update profile.photoUrl.
      // The admin must approve the request first.
      return true;
    } catch (error) {
      errorMessage = 'Unable to send photo request.';
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
