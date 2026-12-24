CREATE TABLE IF NOT EXISTS `song_lyrics_text` (
  `song_id` bigint NOT NULL,
  `lyrics_text` longtext NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`song_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
