import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../provider/app_provider.dart';
import '../../data/models/artist.dart';
import '../../data/models/song.dart';
import '../widgets/song_tile.dart';
import '../widgets/platform_card.dart';

class ArtistPage extends StatefulWidget {
  final int? artistId;
  const ArtistPage({super.key, this.artistId});

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  Artist? _artist;
  List<Song> _artistSongs = [];

  @override
  void initState() {
    super.initState();
    if (widget.artistId != null) {
      _loadArtist();
    }
  }

  Future<void> _loadArtist() async {
    final provider = context.read<AppProvider>();
    final artist = await provider.artistRepo.getById(widget.artistId!);
    if (artist != null && mounted) {
      setState(() {
        _artist = artist;
      });
      _loadArtistSongs(provider);
    }
  }

  Future<void> _loadArtistSongs(AppProvider provider) async {
    if (_artist?.id == null) return;
    final songs = await provider.songRepo.getByArtistId(_artist!.id!);
    if (mounted) {
      setState(() => _artistSongs = songs);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_artist?.name ?? 'الفنان'),
        actions: [
          if (_artist == null)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddArtistDialog(context),
            ),
        ],
      ),
      body: _artist == null ? _buildNoArtist(context) : _buildArtistContent(context),
    );
  }

  Widget _buildNoArtist(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('لم يتم إضافة فنان بعد', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showAddArtistDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('إضافة فنان'),
          ),
        ],
      ),
    );
  }

  Widget _buildArtistContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                  child: Text(
                    _artist!.name.isNotEmpty ? _artist!.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: 40,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(_artist!.name, style: Theme.of(context).textTheme.headlineMedium),
                if (_artist!.bio != null) ...[
                  const SizedBox(height: 8),
                  Text(_artist!.bio!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (_artistSongs.isNotEmpty) ...[
            Text('الأعمال المحلية', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ..._artistSongs.map((song) => SongTile(
                  song: song,
                  isPlaying: context.watch<AppProvider>().currentSong?.id == song.id,
                  onPlay: () => context.read<AppProvider>().playSong(song),
                )),
          ],
          const SizedBox(height: 24),
          Text('المنصات الخارجية', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_artist!.youtubeChannelUrl != null)
            PlatformCard(
              platformName: 'youtube',
              title: 'YouTube',
              icon: Icons.play_circle_fill,
              onTap: () => _openPlatformUrl(_artist!.youtubeChannelUrl!),
            ),
          if (_artist!.spotifyUrl != null)
            PlatformCard(
              platformName: 'spotify',
              title: 'Spotify',
              icon: Icons.music_note,
              onTap: () => _openPlatformUrl(_artist!.spotifyUrl!),
            ),
          if (_artist!.appleMusicUrl != null)
            PlatformCard(
              platformName: 'apple_music',
              title: 'Apple Music',
              icon: Icons.apple,
              onTap: () => _openPlatformUrl(_artist!.appleMusicUrl!),
            ),
          if (_artist!.soundcloudUrl != null)
            PlatformCard(
              platformName: 'soundcloud',
              title: 'SoundCloud',
              icon: Icons.cloud,
              onTap: () => _openPlatformUrl(_artist!.soundcloudUrl!),
            ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              onPressed: () => _showEditArtistDialog(context),
              icon: const Icon(Icons.edit),
              label: const Text('تعديل المعلومات'),
            ),
          ),
        ],
      ),
    );
  }

  void _openPlatformUrl(String url) {
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  void _showAddArtistDialog(BuildContext context) {
    final nameController = TextEditingController();
    final bioController = TextEditingController();
    final ytController = TextEditingController();
    final spController = TextEditingController();
    final amController = TextEditingController();
    final scController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة فنان جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'اسم الفنان *'), textDirection: TextDirection.rtl),
              TextField(controller: bioController, decoration: const InputDecoration(labelText: 'نبذة'), textDirection: TextDirection.rtl, maxLines: 3),
              TextField(controller: ytController, decoration: const InputDecoration(labelText: 'رابط YouTube'), textDirection: TextDirection.ltr),
              TextField(controller: spController, decoration: const InputDecoration(labelText: 'رابط Spotify'), textDirection: TextDirection.ltr),
              TextField(controller: amController, decoration: const InputDecoration(labelText: 'رابط Apple Music'), textDirection: TextDirection.ltr),
              TextField(controller: scController, decoration: const InputDecoration(labelText: 'رابط SoundCloud'), textDirection: TextDirection.ltr),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final artist = Artist(
                  name: nameController.text,
                  bio: bioController.text.isNotEmpty ? bioController.text : null,
                  youtubeChannelUrl: ytController.text.isNotEmpty ? ytController.text : null,
                  spotifyUrl: spController.text.isNotEmpty ? spController.text : null,
                  appleMusicUrl: amController.text.isNotEmpty ? amController.text : null,
                  soundcloudUrl: scController.text.isNotEmpty ? scController.text : null,
                );
                context.read<AppProvider>().addArtist(artist);
                Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showEditArtistDialog(BuildContext context) {
    final nameController = TextEditingController(text: _artist!.name);
    final bioController = TextEditingController(text: _artist!.bio);
    final ytController = TextEditingController(text: _artist!.youtubeChannelUrl);
    final spController = TextEditingController(text: _artist!.spotifyUrl);
    final amController = TextEditingController(text: _artist!.appleMusicUrl);
    final scController = TextEditingController(text: _artist!.soundcloudUrl);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تعديل الفنان'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'اسم الفنان'), textDirection: TextDirection.rtl),
              TextField(controller: bioController, decoration: const InputDecoration(labelText: 'نبذة'), textDirection: TextDirection.rtl, maxLines: 3),
              TextField(controller: ytController, decoration: const InputDecoration(labelText: 'رابط YouTube'), textDirection: TextDirection.ltr),
              TextField(controller: spController, decoration: const InputDecoration(labelText: 'رابط Spotify'), textDirection: TextDirection.ltr),
              TextField(controller: amController, decoration: const InputDecoration(labelText: 'رابط Apple Music'), textDirection: TextDirection.ltr),
              TextField(controller: scController, decoration: const InputDecoration(labelText: 'رابط SoundCloud'), textDirection: TextDirection.ltr),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final updated = Artist(
                  id: _artist!.id,
                  name: nameController.text,
                  bio: bioController.text.isNotEmpty ? bioController.text : null,
                  imagePath: _artist!.imagePath,
                  youtubeChannelUrl: ytController.text.isNotEmpty ? ytController.text : null,
                  spotifyUrl: spController.text.isNotEmpty ? spController.text : null,
                  appleMusicUrl: amController.text.isNotEmpty ? amController.text : null,
                  soundcloudUrl: scController.text.isNotEmpty ? scController.text : null,
                );
                context.read<AppProvider>().updateArtist(updated).then((_) => _loadArtist());
                Navigator.pop(context);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
