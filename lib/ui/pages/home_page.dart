import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/app_provider.dart';
import '../widgets/now_playing_bar.dart';
import '../widgets/song_tile.dart';
import 'audio_page.dart';
import 'video_page.dart';
import 'platforms_page.dart';
import 'artist_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    _HomeContent(),
    AudioPage(),
    VideoPage(),
    PlatformsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: _pages[_currentIndex]),
          const NowPlayingBar(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.music_note), label: 'الصوتيات'),
          BottomNavigationBarItem(icon: Icon(Icons.videocam), label: 'الفيديو'),
          BottomNavigationBarItem(icon: Icon(Icons.language), label: 'المنصات'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return RefreshIndicator(
          onRefresh: () => provider.refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'مرحباً بك في تطبيق ياسر',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildStatsRow(context, provider),
              const SizedBox(height: 24),
              if (provider.artists.isNotEmpty) ...[
                _buildSectionHeader(context, 'الفنانين', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ArtistPage()),
                  );
                }),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: provider.artists.length,
                    itemBuilder: (_, i) => _buildArtistCard(context, provider.artists[i]),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              _buildSectionHeader(context, 'أحدث الأغاني', () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AudioPage()));
              }),
              const SizedBox(height: 8),
              ...provider.songs.take(5).map((song) => SongTile(
                    song: song,
                    isPlaying: provider.currentSong?.id == song.id,
                    onPlay: () => provider.playSong(song),
                  )),
              if (provider.songs.isEmpty)
                _buildEmptyState(context, 'لا توجد أغاني محلية', Icons.music_note),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow(BuildContext context, AppProvider provider) {
    return Row(
      children: [
        _buildStatCard(context, '${provider.songs.length}', 'الأغاني', Icons.music_note),
        const SizedBox(width: 12),
        _buildStatCard(context, '${provider.videos.length}', 'الفيديوهات', Icons.videocam),
        const SizedBox(width: 12),
        _buildStatCard(context, '${provider.artists.length}', 'الفنانين', Icons.person),
        const SizedBox(width: 12),
        _buildStatCard(context, '${provider.playlists.length}', 'قوائم التشغيل', Icons.playlist_play),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(onPressed: onSeeAll, child: const Text('عرض الكل')),
      ],
    );
  }

  Widget _buildArtistCard(BuildContext context, dynamic artist) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ArtistPage(artistId: artist.id)),
        );
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              child: Text(
                artist.name.isNotEmpty ? artist.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(artist.name, style: Theme.of(context).textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(message, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
