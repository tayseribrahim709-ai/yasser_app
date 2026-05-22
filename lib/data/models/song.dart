class Song {
  final int? id;
  final String title;
  final String artistName;
  final int? artistId;
  final String? localPath;
  final String? externalUrl;
  final String? albumArt;
  final String? albumName;
  final int durationMs;
  final String? genre;
  final String? platform; // 'local', 'youtube', 'spotify', 'apple_music', 'soundcloud'
  final String? platformId;
  final int playCount;
  final bool isFavorite;
  final DateTime createdAt;

  Song({
    this.id,
    required this.title,
    required this.artistName,
    this.artistId,
    this.localPath,
    this.externalUrl,
    this.albumArt,
    this.albumName,
    this.durationMs = 0,
    this.genre,
    this.platform,
    this.platformId,
    this.playCount = 0,
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'artistName': artistName,
        'artistId': artistId,
        'localPath': localPath,
        'externalUrl': externalUrl,
        'albumArt': albumArt,
        'albumName': albumName,
        'durationMs': durationMs,
        'genre': genre,
        'platform': platform,
        'platformId': platformId,
        'playCount': playCount,
        'isFavorite': isFavorite ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Song.fromMap(Map<String, dynamic> map) => Song(
        id: map['id'] as int?,
        title: map['title'] as String,
        artistName: map['artistName'] as String,
        artistId: map['artistId'] as int?,
        localPath: map['localPath'] as String?,
        externalUrl: map['externalUrl'] as String?,
        albumArt: map['albumArt'] as String?,
        albumName: map['albumName'] as String?,
        durationMs: map['durationMs'] as int? ?? 0,
        genre: map['genre'] as String?,
        platform: map['platform'] as String?,
        platformId: map['platformId'] as String?,
        playCount: map['playCount'] as int? ?? 0,
        isFavorite: map['isFavorite'] == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );

  Song copyWith({
    int? id,
    String? title,
    String? artistName,
    int? artistId,
    String? localPath,
    String? externalUrl,
    String? albumArt,
    String? albumName,
    int? durationMs,
    String? genre,
    String? platform,
    String? platformId,
    int? playCount,
    bool? isFavorite,
    DateTime? createdAt,
  }) =>
      Song(
        id: id ?? this.id,
        title: title ?? this.title,
        artistName: artistName ?? this.artistName,
        artistId: artistId ?? this.artistId,
        localPath: localPath ?? this.localPath,
        externalUrl: externalUrl ?? this.externalUrl,
        albumArt: albumArt ?? this.albumArt,
        albumName: albumName ?? this.albumName,
        durationMs: durationMs ?? this.durationMs,
        genre: genre ?? this.genre,
        platform: platform ?? this.platform,
        platformId: platformId ?? this.platformId,
        playCount: playCount ?? this.playCount,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt ?? this.createdAt,
      );
}
