class PlaylistItem {
  final int? id;
  final int playlistId;
  final int? songId;
  final int? videoId;
  final String contentType; // 'song' or 'video'
  final int sortOrder;
  final DateTime addedAt;

  PlaylistItem({
    this.id,
    required this.playlistId,
    this.songId,
    this.videoId,
    required this.contentType,
    this.sortOrder = 0,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'playlistId': playlistId,
        'songId': songId,
        'videoId': videoId,
        'contentType': contentType,
        'sortOrder': sortOrder,
        'addedAt': addedAt.toIso8601String(),
      };

  factory PlaylistItem.fromMap(Map<String, dynamic> map) => PlaylistItem(
        id: map['id'] as int?,
        playlistId: map['playlistId'] as int,
        songId: map['songId'] as int?,
        videoId: map['videoId'] as int?,
        contentType: map['contentType'] as String,
        sortOrder: map['sortOrder'] as int? ?? 0,
        addedAt: DateTime.parse(map['addedAt'] as String),
      );
}
