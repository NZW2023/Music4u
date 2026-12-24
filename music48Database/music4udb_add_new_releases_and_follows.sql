-- Apply this migration to music4udb before deploying New Releases and listener follows.
-- Existing songs keep release metadata NULL and will not be shown as new releases.

SET @music4u_ddl = IF(
    (SELECT COUNT(*) FROM information_schema.columns
     WHERE table_schema = DATABASE() AND table_name = 'artists'
       AND column_name = 'owner_user_id') = 0,
    'ALTER TABLE artists ADD COLUMN owner_user_id BIGINT NULL',
    'SELECT 1'
);
PREPARE music4u_stmt FROM @music4u_ddl;
EXECUTE music4u_stmt;
DEALLOCATE PREPARE music4u_stmt;

SET @music4u_ddl = IF(
    (SELECT COUNT(*) FROM information_schema.columns
     WHERE table_schema = DATABASE() AND table_name = 'songs'
       AND column_name = 'uploaded_by_user_id') = 0,
    'ALTER TABLE songs ADD COLUMN uploaded_by_user_id BIGINT NULL',
    'SELECT 1'
);
PREPARE music4u_stmt FROM @music4u_ddl;
EXECUTE music4u_stmt;
DEALLOCATE PREPARE music4u_stmt;

SET @music4u_ddl = IF(
    (SELECT COUNT(*) FROM information_schema.columns
     WHERE table_schema = DATABASE() AND table_name = 'songs'
       AND column_name = 'uploaded_at') = 0,
    'ALTER TABLE songs ADD COLUMN uploaded_at DATETIME NULL DEFAULT NULL',
    'SELECT 1'
);
PREPARE music4u_stmt FROM @music4u_ddl;
EXECUTE music4u_stmt;
DEALLOCATE PREPARE music4u_stmt;

SET @music4u_ddl = IF(
    (SELECT COUNT(*) FROM information_schema.statistics
     WHERE table_schema = DATABASE() AND table_name = 'songs'
       AND index_name = 'idx_songs_uploaded_at') = 0,
    'CREATE INDEX idx_songs_uploaded_at ON songs (uploaded_at)',
    'SELECT 1'
);
PREPARE music4u_stmt FROM @music4u_ddl;
EXECUTE music4u_stmt;
DEALLOCATE PREPARE music4u_stmt;

SET @music4u_ddl = IF(
    (SELECT COUNT(*) FROM information_schema.statistics
     WHERE table_schema = DATABASE() AND table_name = 'songs'
       AND index_name = 'idx_songs_uploaded_by_user_id') = 0,
    'CREATE INDEX idx_songs_uploaded_by_user_id ON songs (uploaded_by_user_id)',
    'SELECT 1'
);
PREPARE music4u_stmt FROM @music4u_ddl;
EXECUTE music4u_stmt;
DEALLOCATE PREPARE music4u_stmt;

SET @music4u_ddl = IF(
    (SELECT COUNT(*) FROM information_schema.statistics
     WHERE table_schema = DATABASE() AND table_name = 'artists'
       AND index_name = 'idx_artists_owner_user_id') = 0,
    'CREATE INDEX idx_artists_owner_user_id ON artists (owner_user_id)',
    'SELECT 1'
);
PREPARE music4u_stmt FROM @music4u_ddl;
EXECUTE music4u_stmt;
DEALLOCATE PREPARE music4u_stmt;

CREATE TABLE IF NOT EXISTS user_follows (
    follower_id BIGINT NOT NULL,
    followed_id BIGINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (follower_id, followed_id),
    CONSTRAINT fk_user_follows_follower
        FOREIGN KEY (follower_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_user_follows_followed
        FOREIGN KEY (followed_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS song_shares (
    id BIGINT NOT NULL AUTO_INCREMENT,
    sender_id BIGINT NOT NULL,
    recipient_id BIGINT NOT NULL,
    song_id BIGINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_song_shares_recipient_created (recipient_id, created_at),
    CONSTRAINT fk_song_shares_sender
        FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_song_shares_recipient
        FOREIGN KEY (recipient_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_song_shares_song
        FOREIGN KEY (song_id) REFERENCES songs (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
