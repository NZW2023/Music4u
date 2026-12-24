package com.music4u.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.models.ListenerProfile;
import com.music4u.models.SongShareMessage;

public class MessageDAO {
	private final DataSource dataSource;

	public MessageDAO(DataSource dataSource) {
		this.dataSource = dataSource;
	}

	public List<ListenerProfile> getMutualListeners(long userId) throws SQLException {
		List<ListenerProfile> listeners = new ArrayList<>();
		String sql = "SELECT u.id, u.name, u.profile_image FROM users u " +
				"WHERE u.role = 'user' AND u.enable = 1 AND u.delete_date IS NULL AND u.id <> ? " +
				"AND EXISTS (SELECT 1 FROM user_follows f WHERE f.follower_id = ? AND f.followed_id = u.id) " +
				"AND EXISTS (SELECT 1 FROM user_follows f WHERE f.follower_id = u.id AND f.followed_id = ?) " +
				"ORDER BY u.name LIMIT 100";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, userId);
			statement.setLong(2, userId);
			statement.setLong(3, userId);
			try (ResultSet results = statement.executeQuery()) {
				while (results.next()) {
					listeners.add(new ListenerProfile(
							results.getLong("id"),
							results.getString("name"),
							results.getString("profile_image"),
							true));
				}
			}
		}
		return listeners;
	}

	public boolean sendSongShare(long senderId, long recipientId, long songId) throws SQLException {
		String sql = "INSERT INTO song_shares (sender_id, recipient_id, song_id) " +
				"SELECT sender.id, recipient.id, song.id " +
				"FROM users sender " +
				"JOIN users recipient ON recipient.id = ? AND recipient.role = 'user' " +
				"AND recipient.enable = 1 AND recipient.delete_date IS NULL " +
				"JOIN songs song ON song.id = ? AND song.delete_at IS NULL " +
				"WHERE sender.id = ? AND sender.role = 'user' AND sender.enable = 1 " +
				"AND sender.delete_date IS NULL " +
				"AND EXISTS (SELECT 1 FROM user_follows f " +
				"WHERE f.follower_id = sender.id AND f.followed_id = recipient.id) " +
				"AND EXISTS (SELECT 1 FROM user_follows f " +
				"WHERE f.follower_id = recipient.id AND f.followed_id = sender.id)";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, recipientId);
			statement.setLong(2, songId);
			statement.setLong(3, senderId);
			return statement.executeUpdate() > 0;
		}
	}

	public List<SongShareMessage> getInbox(long recipientId) throws SQLException {
		List<SongShareMessage> messages = new ArrayList<>();
		String sql = "SELECT share.id, share.created_at, sender.name AS sender_name, " +
				"song.id AS song_id, song.name AS song_name, artist.name AS artist_name " +
				"FROM song_shares share " +
				"JOIN users sender ON sender.id = share.sender_id " +
				"JOIN songs song ON song.id = share.song_id AND song.delete_at IS NULL " +
				"JOIN albums album ON album.id = song.album_id AND album.delete_at IS NULL " +
				"JOIN artists artist ON artist.id = album.artist_id AND artist.delete_at IS NULL " +
				"WHERE share.recipient_id = ? ORDER BY share.created_at DESC LIMIT 100";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, recipientId);
			try (ResultSet results = statement.executeQuery()) {
				while (results.next()) {
					messages.add(new SongShareMessage(
							results.getLong("id"),
							results.getString("sender_name"),
							results.getLong("song_id"),
							results.getString("song_name"),
							results.getString("artist_name"),
							results.getTimestamp("created_at").toLocalDateTime().toString()));
				}
			}
		}
		return messages;
	}
}
