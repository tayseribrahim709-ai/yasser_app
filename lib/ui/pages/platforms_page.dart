import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/platform_card.dart';

class PlatformsPage extends StatelessWidget {
  const PlatformsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المنصات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'روابط الفنان ياسر',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'تابع أعمال الفنان عبر المنصات المختلفة',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          PlatformCard(
            platformName: 'youtube',
            title: 'قناة YouTube',
            subtitle: 'شاهد أحدث الفيديوهات والحفلات',
            icon: Icons.play_circle_fill,
            onTap: () => _launchUrl(context, 'https://youtube.com'),
          ),
          PlatformCard(
            platformName: 'spotify',
            title: 'Spotify',
            subtitle: 'استمع للأغاني على Spotify',
            icon: Icons.music_note,
            onTap: () => _launchUrl(context, 'https://open.spotify.com'),
          ),
          PlatformCard(
            platformName: 'apple_music',
            title: 'Apple Music',
            subtitle: 'استمع للألبومات على Apple Music',
            icon: Icons.apple,
            onTap: () => _launchUrl(context, 'https://music.apple.com'),
          ),
          PlatformCard(
            platformName: 'soundcloud',
            title: 'SoundCloud',
            subtitle: 'استمع للمقطوعات على SoundCloud',
            icon: Icons.cloud,
            onTap: () => _launchUrl(context, 'https://soundcloud.com'),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تشغيل الروابط داخل التطبيق', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _buildFeatureItem(context, Icons.play_circle, 'YouTube Player API', 'تشغيل فيديوهات YouTube داخل التطبيق'),
                  _buildFeatureItem(context, Icons.web, 'WebView', 'تشغيل الروابط غير المدعومة عبر WebView'),
                  _buildFeatureItem(context, Icons.music_video, 'مشغل داخلي', 'تشغيل روابط MP3 / MP4 المباشرة'),
                  _buildFeatureItem(context, Icons.open_in_new, 'فتح خارجي', 'فتح التطبيق الخارجي عند الحاجة'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يمكن فتح الرابط')),
        );
      }
    }
  }
}
