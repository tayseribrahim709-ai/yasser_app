class TableNames {
  static const String artists = 'artists';
  static const String songs = 'songs';
  static const String videos = 'videos';
  static const String playlists = 'playlists';
  static const String playlistItems = 'playlist_items';
  static const String externalLinks = 'external_links';
  static const String platformResults = 'platform_results';
}

class TableQueries {
  static const String createArtists = '''
    CREATE TABLE IF NOT EXISTS artists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      bio TEXT,
      imagePath TEXT,
      youtubeChannelUrl TEXT,
      spotifyUrl TEXT,
      appleMusicUrl TEXT,
      soundcloudUrl TEXT,
      createdAt TEXT NOT NULL
    )
  ''';

  static const String createSongs = '''
    CREATE TABLE IF NOT EXISTS songs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      artistName TEXT NOT NULL,
      artistId INTEGER,
      localPath TEXT,
      externalUrl TEXT,
      albumArt TEXT,
      albumName TEXT,
      durationMs INTEGER DEFAULT 0,
      genre TEXT,
      platform TEXT,
      platformId TEXT,
      playCount INTEGER DEFAULT 0,
      isFavorite INTEGER DEFAULT 0,
      createdAt TEXT NOT NULL,
      FOREIGN KEY (artistId) REFERENCES artists(id) ON DELETE CASCADE
    )
  ''';

  static const String createVideos = '''
    CREATE TABLE IF NOT EXISTS videos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      artistName TEXT NOT NULL,
      artistId INTEGER,
      localPath TEXT,
      externalUrl TEXT,
      thumbnailUrl TEXT,
      durationMs INTEGER DEFAULT 0,
      platform TEXT,
      platformId TEXT,
      playCount INTEGER DEFAULT 0,
      isFavorite INTEGER DEFAULT 0,
      createdAt TEXT NOT NULL,
      FOREIGN KEY (artistId) REFERENCES artists(id) ON DELETE CASCADE
    )
  ''';

  static const String createPlaylists = '''
    CREATE TABLE IF NOT EXISTS playlists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      imagePath TEXT,
      songCount INTEGER DEFAULT 0,
      createdAt TEXT NOT NULL
    )
  ''';

  static const String createPlaylistItems = '''
    CREATE TABLE IF NOT EXISTS playlist_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      playlistId INTEGER NOT NULL,
      songId INTEGER,
      videoId INTEGER,
      contentType TEXT NOT NULL,
      sortOrder INTEGER DEFAULT 0,
      addedAt TEXT NOT NULL,
      FOREIGN KEY (playlistId) REFERENCES playlists(id) ON DELETE CASCADE,
      FOREIGN KEY (songId) REFERENCES songs(id) ON DELETE CASCADE,
      FOREIGN KEY (videoId) REFERENCES videos(id) ON DELETE CASCADE
    )
  ''';

  static const String createExternalLinks = '''
    CREATE TABLE IF NOT EXISTS external_links (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      artistId INTEGER NOT NULL,
      platformName TEXT NOT NULL,
      url TEXT NOT NULL,
      title TEXT,
      thumbnailUrl TEXT,
      linkType TEXT DEFAULT 'channel',
      createdAt TEXT NOT NULL,
      FOREIGN KEY (artistId) REFERENCES artists(id) ON DELETE CASCADE
    )
  ''';

  static const String createPlatformResults = '''
    CREATE TABLE IF NOT EXISTS platform_results (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      artistId INTEGER NOT NULL,
      platformName TEXT NOT NULL,
      title TEXT NOT NULL,
      url TEXT,
      thumbnailUrl TEXT,
      duration TEXT,
      viewCount TEXT,
      platformId TEXT,
      contentType TEXT DEFAULT 'song',
      FOREIGN KEY (artistId) REFERENCES artists(id) ON DELETE CASCADE
    )
  ''';
}
