import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../provider/app_provider.dart';
import '../../core/file_scanner.dart';
import '../../data/models/video.dart';
import '../widgets/video_tile.dart';

class VideoPage extends StatefulWidget {
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final TextEditingController _searchController = TextEditingController();
  final FileScanner _scanner = FileScanner();
  List<Video> _searchResults = [];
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
                  hintText: 'بحث عن فيديو...',
                  border: InputBorder.none,
                  hintTextDirection: TextDirection.rtl,
                ),
                onChanged: _performSearch,
                textDirection: TextDirection.rtl,
              )
            : const Text('الفيديوهات'),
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
          final videos = _isSearching && _searchResults.isNotEmpty
              ? _searchResults
              : provider.videos;

          if (videos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    _isSearching ? 'لا توجد نتائج بحث' : 'لا توجد فيديوهات',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (!_isSearching) ...[
                    const SizedBox(height: 8),
                    Text(
                      'قم بفحص الجهاز أو أضف روابط فيديو',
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
              itemCount: videos.length,
              itemBuilder: (_, i) => VideoTile(
                video: videos[i],
                isPlaying: provider.currentVideo?.id == videos[i].id,
                onPlay: () => provider.playVideo(videos[i]),
                onTap: () => _openVideoPlayer(context, provider, videos[i]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOptions(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    final provider = context.read<AppProvider>();
    final results = await provider.searchVideos(query);
    if (mounted) setState(() => _searchResults = results);
  }

  void _openVideoPlayer(BuildContext context, AppProvider provider, Video video) {
    final controller = provider.videoEngine.controller;
    if (controller != null && controller.value.isInitialized) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _VideoPlayerScreen(
            controller: controller,
            title: video.title,
          ),
        ),
      );
    }
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('فحص الجهاز'),
              onTap: () {
                Navigator.pop(context);
                _scanVideos(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('إضافة رابط فيديو'),
              onTap: () {
                Navigator.pop(context);
                _showAddUrlDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _scanVideos(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final result = await _scanner.scanVideoFiles();

    for (final file in result) {
      final path = file.path;
      final name = path.split('\\').last.split('/').last;
      final title = name.contains('.') ? name.substring(0, name.lastIndexOf('.')) : name;

      final existing = await provider.videoRepo.search(title);
      if (existing.any((v) => v.localPath == path || v.title == title)) continue;

      final video = Video(
        title: title,
        artistName: 'ياسر',
        localPath: path,
        platform: 'local',
      );
      await provider.addVideo(video);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إضافة ${result.length} ملف فيديو')),
      );
    }
  }

  void _showAddUrlDialog(BuildContext context) {
    final urlController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة رابط فيديو'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            hintText: 'أدخل رابط YouTube أو رابط مباشر',
            hintTextDirection: TextDirection.rtl,
          ),
          textDirection: TextDirection.ltr,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (urlController.text.isNotEmpty) {
                final provider = context.read<AppProvider>();
                final video = Video(
                  title: 'فيديو من رابط',
                  artistName: 'ياسر',
                  externalUrl: urlController.text,
                  platform: urlController.text.contains('youtube') ? 'youtube' : null,
                );
                provider.addVideo(video);
                Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _VideoPlayerScreen extends StatefulWidget {
  final VideoPlayerController controller;
  final String title;

  const _VideoPlayerScreen({
    required this.controller,
    required this.title,
  });

  @override
  State<_VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<_VideoPlayerScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller;
    _controller.addListener(_onUpdated);
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          if (_controller.value.isInitialized)
            AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
          else
            const Center(child: CircularProgressIndicator()),
          Slider(
            value: _controller.value.isInitialized && _controller.value.duration.inMilliseconds > 0
                ? _controller.value.position.inMilliseconds / _controller.value.duration.inMilliseconds
                : 0,
            onChanged: (v) {
              if (_controller.value.isInitialized) {
                _controller.seekTo(
                  Duration(milliseconds: (v * _controller.value.duration.inMilliseconds).round()),
                );
              }
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.replay_10),
                onPressed: () {
                  final pos = _controller.value.position - const Duration(seconds: 10);
                  _controller.seekTo(pos);
                },
              ),
              IconButton(
                icon: Icon(
                  _controller.value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  size: 48,
                ),
                onPressed: () {
                  if (_controller.value.isPlaying) {
                    _controller.pause();
                  } else {
                    _controller.play();
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.forward_10),
                onPressed: () {
                  final pos = _controller.value.position + const Duration(seconds: 10);
                  _controller.seekTo(pos);
                },
              ),
              IconButton(
                icon: const Icon(Icons.fullscreen),
                onPressed: () {
                  // Fullscreen handled by VideoEngine
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
