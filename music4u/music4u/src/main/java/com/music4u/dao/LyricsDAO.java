package com.music4u.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.models.SongLyric;

public class LyricsDAO {
	private final DataSource dataSource;

	public LyricsDAO(DataSource dataSource) {
		this.dataSource = dataSource;
	}

	public List<SongLyric> getLyrics(long songId) throws SQLException {
		List<SongLyric> lines = new ArrayList<>();
		String sql = "SELECT line_number, start_time_ms, lyric_text " +
				"FROM song_lyrics WHERE song_id = ? ORDER BY start_time_ms, line_number";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, songId);
			try (ResultSet resultSet = statement.executeQuery()) {
				while (resultSet.next()) {
					lines.add(new SongLyric(
							resultSet.getInt("line_number"),
							resultSet.getLong("start_time_ms"),
							resultSet.getString("lyric_text")));
				}
			}
		}
		return lines;
	}

	public String getPlainLyrics(long songId) throws SQLException {
		String sql = "SELECT lyrics_text FROM song_lyrics_text WHERE song_id = ?";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, songId);
			try (ResultSet resultSet = statement.executeQuery()) {
				return resultSet.next() ? resultSet.getString("lyrics_text") : null;
			}
		}
	}

	public void replaceLyrics(long songId, List<SongLyric> lines, String plainLyrics) throws SQLException {
		String deleteSql = "DELETE FROM song_lyrics WHERE song_id = ?";
		String insertSql = "INSERT INTO song_lyrics (song_id, line_number, start_time_ms, lyric_text) " +
				"VALUES (?, ?, ?, ?)";
		String deleteLegacySql = "DELETE FROM song_lyrics_text WHERE song_id = ?";
		String saveLegacySql = "INSERT INTO song_lyrics_text (song_id, lyrics_text) VALUES (?, ?) " +
				"ON DUPLICATE KEY UPDATE lyrics_text = VALUES(lyrics_text)";
		try (Connection connection = dataSource.getConnection()) {
			connection.setAutoCommit(false);
			try (PreparedStatement delete = connection.prepareStatement(deleteSql);
					PreparedStatement insert = connection.prepareStatement(insertSql);
					PreparedStatement deleteLegacy = connection.prepareStatement(deleteLegacySql);
					PreparedStatement saveLegacy = connection.prepareStatement(saveLegacySql)) {
				// Step 2: Replace both lyric formats in one transaction so only the selected format remains.
				delete.setLong(1, songId);
				delete.executeUpdate();

				for (SongLyric line : lines) {
					insert.setLong(1, songId);
					insert.setInt(2, line.getLineNumber());
					insert.setLong(3, line.getStartTimeMs());
					insert.setString(4, line.getText());
					insert.addBatch();
				}
				if (!lines.isEmpty()) {
					insert.executeBatch();
				}
				if (plainLyrics == null) {
					deleteLegacy.setLong(1, songId);
					deleteLegacy.executeUpdate();
				} else {
					saveLegacy.setLong(1, songId);
					saveLegacy.setString(2, plainLyrics);
					saveLegacy.executeUpdate();
				}
				connection.commit();
			} catch (SQLException e) {
				connection.rollback();
				throw e;
			}
		}
	}
}
