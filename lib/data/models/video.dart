class Video {
  final int? id;
  final String title;
  final String artistName;
  final int? artistId;
  final String? localPath;
  final String? externalUrl;
  final String? thumbnailUrl;
  final int durationMs;
  final String? platform;
  final String? platformId;
  final int playCount;
  final bool isFavorite;
  final DateTime createdAt;

  Video({
    this.id,
    required this.title,
    required this.artistName,
    this.artistId,
    this.localPath,
    this.externalUrl,
    this.thumbnailUrl,
    this.durationMs = 0,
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
        'thumbnailUrl': thumbnailUrl,
        'durationMs': durationMs,
        'platform': platform,
        'platformId': platformId,
        'playCount': playCount,
        'isFavorite': isFavorite ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Video.fromMap(Map<String, dynamic> map) => Video(
        id: map['id'] as int?,
        title: map['title'] as String,
        artistName: map['artistName'] as String,
        artistId: map['artistId'] as int?,
        localPath: map['localPath'] as String?,
        externalUrl: map['externalUrl'] as String?,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        durationMs: map['durationMs'] as int? ?? 0,
        platform: map['platform'] as String?,
        platformId: map['platformId'] as String?,
        playCount: map['playCount'] as int? ?? 0,
        isFavorite: map['isFavorite'] == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );

  Video copyWith({
    int? id,
    String? title,
    String? artistName,
    int? artistId,
    String? localPath,
    String? externalUrl,
    String? thumbnailUrl,
    int? durationMs,
    String? platform,
    String? platformId,
    int? playCount,
    bool? isFavorite,
    DateTime? createdAt,
  }) =>
      Video(
        id: id ?? this.id,
        title: title ?? this.title,
        artistName: artistName ?? this.artistName,
        artistId: artistId ?? this.artistId,
        localPath: localPath ?? this.localPath,
        externalUrl: externalUrl ?? this.externalUrl,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        durationMs: durationMs ?? this.durationMs,
        platform: platform ?? this.platform,
        platformId: platformId ?? this.platformId,
        playCount: playCount ?? this.playCount,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt ?? this.createdAt,
      );
}
