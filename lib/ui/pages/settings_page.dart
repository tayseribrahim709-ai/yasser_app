import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/app_provider.dart';
import '../../data/database/database_helper.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle(context, 'المظهر'),
              Card(
                child: SwitchListTile(
                  title: const Text('الوضع الليلي'),
                  subtitle: const Text('تفعيل الألوان الداكنة'),
                  value: provider.isDarkMode,
                  onChanged: (_) => provider.toggleDarkMode(),
                  secondary: Icon(
                    provider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'قاعدة البيانات'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.album, color: Theme.of(context).colorScheme.primary),
                      title: const Text('عدد الأغاني'),
                      trailing: Text('${provider.songs.length}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.videocam, color: Theme.of(context).colorScheme.primary),
                      title: const Text('عدد الفيديوهات'),
                      trailing: Text('${provider.videos.length}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                      title: const Text('عدد الفنانين'),
                      trailing: Text('${provider.artists.length}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.playlist_play, color: Theme.of(context).colorScheme.primary),
                      title: const Text('قوائم التشغيل'),
                      trailing: Text('${provider.playlists.length}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'الإجراءات'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.refresh, color: Theme.of(context).colorScheme.primary),
                      title: const Text('تحديث البيانات'),
                      subtitle: const Text('إعادة تحميل جميع البيانات'),
                      onTap: () {
                        provider.refresh();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تحديث البيانات')),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.delete_sweep, color: Colors.red),
                      title: const Text('مسح قاعدة البيانات'),
                      subtitle: const Text('حذف جميع البيانات المخزنة'),
                      onTap: () => _showClearDataDialog(context, provider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'حول التطبيق'),
              Card(
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.info),
                      title: Text('الإصدار'),
                      trailing: Text('1.0.0'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.code, color: Theme.of(context).colorScheme.primary),
                      title: const Text('التقنيات المستخدمة'),
                      subtitle: const Text('Flutter • just_audio • video_player • SQLite'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.music_note, color: Theme.of(context).colorScheme.primary),
                      title: const Text('المنصات المدعومة'),
                      subtitle: const Text('YouTube • Spotify • Apple Music • SoundCloud'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'تطبيق الفنان ياسر',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  void _showClearDataDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('مسح قاعدة البيانات'),
        content: const Text('هل أنت متأكد؟ سيتم حذف جميع البيانات المخزنة.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final db = DatabaseHelper();
              await db.clearTable('songs');
              await db.clearTable('videos');
              await db.clearTable('artists');
              await db.clearTable('playlists');
              await db.clearTable('playlist_items');
              await db.clearTable('external_links');
              await db.clearTable('platform_results');
              await provider.refresh();
              if (context.mounted) Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم مسح جميع البيانات')),
              );
            },
            child: const Text('مسح الكل'),
          ),
        ],
      ),
    );
  }
}
