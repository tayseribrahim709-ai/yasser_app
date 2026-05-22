class ExternalLink {
  final int? id;
  final int artistId;
  final String platformName; // 'youtube', 'spotify', 'apple_music', 'soundcloud'
  final String url;
  final String? title;
  final String? thumbnailUrl;
  final String linkType; // 'channel', 'playlist', 'song', 'video', 'album'
  final DateTime createdAt;

  ExternalLink({
    this.id,
    required this.artistId,
    required this.platformName,
    required this.url,
    this.title,
    this.thumbnailUrl,
    this.linkType = 'channel',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'artistId': artistId,
        'platformName': platformName,
        'url': url,
        'title': title,
        'thumbnailUrl': thumbnailUrl,
        'linkType': linkType,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ExternalLink.fromMap(Map<String, dynamic> map) => ExternalLink(
        id: map['id'] as int?,
        artistId: map['artistId'] as int,
        platformName: map['platformName'] as String,
        url: map['url'] as String,
        title: map['title'] as String?,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        linkType: map['linkType'] as String? ?? 'channel',
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
