import 'package:flutter/material.dart';

class PlatformCard extends StatelessWidget {
  final String platformName;
  final String? title;
  final String? subtitle;
  final String? imageUrl;
  final VoidCallback? onTap;
  final IconData icon;

  const PlatformCard({
    super.key,
    required this.platformName,
    this.title,
    this.subtitle,
    this.imageUrl,
    this.onTap,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getPlatformColor(),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title ?? platformName),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Color _getPlatformColor() {
    switch (platformName.toLowerCase()) {
      case 'youtube':
        return Colors.red;
      case 'spotify':
        return Colors.green;
      case 'apple_music':
        return Colors.pink;
      case 'soundcloud':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
