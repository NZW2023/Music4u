CREATE TABLE IF NOT EXISTS `song_lyrics` (
  `song_id` bigint NOT NULL,
  `line_number` int NOT NULL,
  `start_time_ms` bigint NOT NULL,
  `lyric_text` text NOT NULL,
  PRIMARY KEY (`song_id`, `line_number`),
  KEY `idx_song_lyrics_timestamp` (`song_id`, `start_time_ms`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
