import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UserAvatar extends StatelessWidget {
  final String fotoProfil;
  final Uint8List? previewBytes;
  final double radius;

  const UserAvatar({
    super.key,
    required this.fotoProfil,
    this.previewBytes,
    this.radius = 46,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final bgColor = primaryColor.withValues(alpha: 0.12);

    if (previewBytes != null && previewBytes!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bgColor,
        backgroundImage: MemoryImage(previewBytes!),
      );
    }

    if (fotoProfil.isNotEmpty) {
      final imageUrl = fotoProfil.startsWith('http')
          ? fotoProfil
          : '${ApiService.baseUrl}$fotoProfil';

      return CircleAvatar(
        radius: radius,
        backgroundColor: bgColor,
        child: ClipOval(
          child: Image.network(
            imageUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
              Icons.person,
              size: radius * 1.1,
              color: primaryColor,
            ),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: Icon(
        Icons.person,
        size: radius * 1.1,
        color: primaryColor,
      ),
    );
  }
}
