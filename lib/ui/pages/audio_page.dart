import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/app_provider.dart';
import '../../core/file_scanner.dart';
import '../../data/models/song.dart';
import '../../data/models/playlist_item.dart';
import '../widgets/song_tile.dart';

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  final TextEditingController _searchController = TextEditingController();
  final FileScanner _scanner = FileScanner();
  List<Song> _searchResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'بحث عن أغنية...',
                  border: InputBorder.none,
                  hintTextDirection: TextDirection.rtl,
                ),
                onChanged: _performSearch,
                textDirection: TextDirection.rtl,
              )
            : const Text('الصوتيات'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchResults = [];
                }
              });
            },
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final songs = _isSearching && _searchResults.isNotEmpty
              ? _searchResults
              : provider.songs;

          if (songs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.music_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    _isSearching ? 'لا توجد نتائج بحث' : 'لا توجد أغاني',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (!_isSearching) ...[
                    const SizedBox(height: 8),
                    Text(
                      'قم بفحص الجهاز لإضافة الأغاني',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: songs.length,
              itemBuilder: (_, i) => SongTile(
                song: songs[i],
                isPlaying: provider.currentSong?.id == songs[i].id,
                onPlay: () => provider.playSong(songs[i]),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) => _handleMenuAction(context, provider, songs[i], value),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'favorite', child: Text('المفضلة')),
                    const PopupMenuItem(value: 'playlist', child: Text('إضافة إلى قائمة تشغيل')),
                    const PopupMenuItem(value: 'delete', child: Text('حذف')),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showScanDialog(context),
        child: const Icon(Icons.refresh),
      ),
    );
  }

  void _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    final provider = context.read<AppProvider>();
    final results = await provider.searchSongs(query);
    if (mounted) setState(() => _searchResults = results);
  }

  void _handleMenuAction(BuildContext context, AppProvider provider, Song song, String action) {
    switch (action) {
      case 'favorite':
        final updated = song.copyWith(isFavorite: !song.isFavorite);
        provider.songRepo.update(updated);
        provider.refresh();
        break;
      case 'playlist':
        _showAddToPlaylistDialog(context, provider, song);
        break;
      case 'delete':
        provider.deleteSong(song.id!);
        break;
    }
  }

  void _showAddToPlaylistDialog(BuildContext context, AppProvider provider, Song song) {
    final playlists = provider.playlists;
    if (playlists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد قوائم تشغيل. قم بإنشاء واحدة أولاً')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة إلى قائمة تشغيل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: playlists.map((pl) => ListTile(
            title: Text(pl.name),
            onTap: () async {
              await provider.playlistRepo.addItem(
                PlaylistItem(
                  playlistId: pl.id!,
                  songId: song.id,
                  contentType: 'song',
                ),
              );
              await provider.playlistRepo.updateSongCount(pl.id!);
              if (context.mounted) Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تمت الإضافة إلى ${pl.name}')),
              );
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showScanDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('فحص الجهاز'),
        content: const Text('سيتم فحص الجهاز للبحث عن ملفات الصوت.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _scanAndAdd(context);
            },
            child: const Text('بدء الفحص'),
          ),
        ],
      ),
    );
  }

  Future<void> _scanAndAdd(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final result = await _scanner.scanAudioFiles();

    for (final file in result) {
      final path = file.path;
      final name = path.split('\\').last.split('/').last;
      final title = name.contains('.') ? name.substring(0, name.lastIndexOf('.')) : name;

      final existing = await provider.songRepo.search(title);
      if (existing.any((s) => s.localPath == path || s.title == title)) continue;

      final song = Song(
        title: title,
        artistName: 'ياسر',
        localPath: path,
        platform: 'local',
      );
      await provider.addSong(song);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إضافة ${result.length} ملف صوتي')),
      );
    }
  }
}
