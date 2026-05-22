class Artist {
  final int? id;
  final String name;
  final String? bio;
  final String? imagePath;
  final String? youtubeChannelUrl;
  final String? spotifyUrl;
  final String? appleMusicUrl;
  final String? soundcloudUrl;
  final DateTime createdAt;

  Artist({
    this.id,
    required this.name,
    this.bio,
    this.imagePath,
    this.youtubeChannelUrl,
    this.spotifyUrl,
    this.appleMusicUrl,
    this.soundcloudUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'bio': bio,
        'imagePath': imagePath,
        'youtubeChannelUrl': youtubeChannelUrl,
        'spotifyUrl': spotifyUrl,
        'appleMusicUrl': appleMusicUrl,
        'soundcloudUrl': soundcloudUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Artist.fromMap(Map<String, dynamic> map) => Artist(
        id: map['id'] as int?,
        name: map['name'] as String,
        bio: map['bio'] as String?,
        imagePath: map['imagePath'] as String?,
        youtubeChannelUrl: map['youtubeChannelUrl'] as String?,
        spotifyUrl: map['spotifyUrl'] as String?,
        appleMusicUrl: map['appleMusicUrl'] as String?,
        soundcloudUrl: map['soundcloudUrl'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
