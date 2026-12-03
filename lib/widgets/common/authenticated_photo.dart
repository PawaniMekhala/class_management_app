import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/services/profile_service.dart';

class AuthenticatedPhoto extends StatelessWidget {
  final String? imagePath;
  final double radius;
  final Widget placeholder;

  const AuthenticatedPhoto({
    super.key,
    required this.imagePath,
    required this.radius,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return CircleAvatar(radius: radius, child: placeholder);
    }

    return FutureBuilder<Uint8List>(
      future: ProfileService().getPhoto(imagePath!),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return CircleAvatar(
            radius: radius,
            backgroundImage: MemoryImage(snapshot.data!),
          );
        }

        return CircleAvatar(radius: radius, child: placeholder);
      },
    );
  }
}
