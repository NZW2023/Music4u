CREATE TABLE IF NOT EXISTS `song_play_history` (
  `user_id` bigint NOT NULL,
  `song_id` bigint NOT NULL,
  `last_played_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `play_count` int unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`user_id`, `song_id`),
  KEY `idx_song_play_history_recent` (`user_id`, `last_played_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
