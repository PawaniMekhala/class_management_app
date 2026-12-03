import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/student_photo_service.dart';

class ProfileAvatar extends StatefulWidget {
  final String? photoUrl;
  final String? photoPath;
  final Uint8List? photoBytes;
  final String? studentName;
  final double radius;
  final VoidCallback? onTap;
  final bool showCameraIcon;
  final bool showInitials;

  const ProfileAvatar({
    super.key,
    this.photoUrl,
    this.photoPath,
    this.photoBytes,
    this.studentName,
    this.radius = 38,
    this.onTap,
    this.showCameraIcon = false,
    this.showInitials = false,
  });

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  final StudentPhotoService _photoService = StudentPhotoService();

  Uint8List? _downloadedPhotoBytes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStudentPhoto();
  }

  @override
  void didUpdateWidget(covariant ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.photoPath != widget.photoPath) {
      _loadStudentPhoto();
    }
  }

  Future<void> _loadStudentPhoto() async {
    final path = widget.photoPath?.trim();

    setState(() {
      _downloadedPhotoBytes = null;
      _isLoading = path != null && path.isNotEmpty;
    });

    if (path == null || path.isEmpty) return;

    try {
      final bytes = await _photoService.getStudentPhoto(path);

      if (!mounted || widget.photoPath?.trim() != path) return;

      setState(() {
        _downloadedPhotoBytes = bytes;
      });
    } catch (error) {
      debugPrint('Unable to load student profile photo: $error');
    } finally {
      if (mounted && widget.photoPath?.trim() == path) {
        setState(() => _isLoading = false);
      }
    }
  }

  String get _initials {
    final name = widget.studentName?.trim() ?? '';

    if (name.isEmpty) return '?';

    final parts = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;

    if (widget.photoBytes != null && widget.photoBytes!.isNotEmpty) {
      image = MemoryImage(widget.photoBytes!);
    } else if (_downloadedPhotoBytes != null) {
      image = MemoryImage(_downloadedPhotoBytes!);
    } else if (widget.photoUrl != null && widget.photoUrl!.startsWith('http')) {
      image = NetworkImage(widget.photoUrl!);
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: widget.radius,
            backgroundColor: AppColors.profileIconBackground,
            backgroundImage: image,
            child: image != null
                ? null
                : _isLoading
                ? SizedBox(
                    width: widget.radius * 0.6,
                    height: widget.radius * 0.6,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : widget.showInitials
                ? Text(
                    _initials,
                    style: TextStyle(
                      fontSize: widget.radius * 0.63,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  )
                : Icon(
                    Icons.person,
                    size: widget.radius,
                    color: AppColors.authHeading,
                  ),
          ),

          if (widget.showCameraIcon)
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                radius: 11,
                backgroundColor: AppColors.primary,
                child: const Icon(
                  Icons.camera_alt,
                  size: 12,
                  color: AppColors.surface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
