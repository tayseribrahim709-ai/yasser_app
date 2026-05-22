class Playlist {
  final int? id;
  final String name;
  final String? description;
  final String? imagePath;
  final int songCount;
  final DateTime createdAt;

  Playlist({
    this.id,
    required this.name,
    this.description,
    this.imagePath,
    this.songCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'description': description,
        'imagePath': imagePath,
        'songCount': songCount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Playlist.fromMap(Map<String, dynamic> map) => Playlist(
        id: map['id'] as int?,
        name: map['name'] as String,
        description: map['description'] as String?,
        imagePath: map['imagePath'] as String?,
        songCount: map['songCount'] as int? ?? 0,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
