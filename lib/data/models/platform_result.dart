class PlatformResult {
  final String platformName;
  final String title;
  final String? url;
  final String? thumbnailUrl;
  final String? duration;
  final String? viewCount;
  final String? platformId;
  final String contentType; // 'song' or 'video'

  PlatformResult({
    required this.platformName,
    required this.title,
    this.url,
    this.thumbnailUrl,
    this.duration,
    this.viewCount,
    this.platformId,
    this.contentType = 'song',
  });

  Map<String, dynamic> toMap() => {
        'platformName': platformName,
        'title': title,
        'url': url,
        'thumbnailUrl': thumbnailUrl,
        'duration': duration,
        'viewCount': viewCount,
        'platformId': platformId,
        'contentType': contentType,
      };

  factory PlatformResult.fromMap(Map<String, dynamic> map) => PlatformResult(
        platformName: map['platformName'] as String,
        title: map['title'] as String,
        url: map['url'] as String?,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        duration: map['duration'] as String?,
        viewCount: map['viewCount'] as String?,
        platformId: map['platformId'] as String?,
        contentType: map['contentType'] as String? ?? 'song',
      );
}
