import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const defaultAvatarPath = 'assets/default_avatar.jpg';

class AvatarImage extends StatelessWidget {
  const AvatarImage({
    super.key,
    this.avatar,
    this.radius = 24,
  });

  final String? avatar;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatarString = avatar?.trim() ?? '';

    Widget imageWidget;
    if (avatarString.isEmpty || avatarString == defaultAvatarPath) {
      imageWidget = Image.asset(
        defaultAvatarPath,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
      );
    } else if (avatarString.startsWith('http://') || avatarString.startsWith('https://') || avatarString.startsWith('blob:')) {
      imageWidget = Image.network(
        avatarString,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
      );
    } else if (!kIsWeb && avatarString.isNotEmpty && !avatarString.startsWith('assets/')) {
      imageWidget = Image.file(
        File(avatarString),
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
      );
    } else {
      imageWidget = Image.asset(
        avatarString,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
      );
    }

    return CircleAvatar(
      radius: radius,
      child: ClipOval(child: imageWidget),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    // Không tải network/asset tuỳ ý trong widget test; avatar string vẫn lưu trong model.
    return Container(
      width: radius * 2,
      height: radius * 2,
      color: Theme.of(context).colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: radius,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
