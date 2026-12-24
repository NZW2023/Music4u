package com.music4u.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.models.ListenerProfile;

public class SocialDAO {
	private final DataSource dataSource;

	public SocialDAO(DataSource dataSource) {
		this.dataSource = dataSource;
	}

	public List<ListenerProfile> searchListeners(long currentUserId, String query) throws SQLException {
		List<ListenerProfile> listeners = new ArrayList<>();
		String sql = "SELECT u.id, u.name, u.profile_image, " +
				"EXISTS (SELECT 1 FROM user_follows f " +
				"WHERE f.follower_id = ? AND f.followed_id = u.id) AS following " +
				"FROM users u WHERE u.role = 'user' AND u.enable = 1 " +
				"AND u.delete_date IS NULL AND u.id <> ? AND LOWER(u.name) LIKE ? " +
				"ORDER BY u.name LIMIT 50";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, currentUserId);
			statement.setLong(2, currentUserId);
			statement.setString(3, "%" + query.toLowerCase(java.util.Locale.ROOT) + "%");
			try (ResultSet results = statement.executeQuery()) {
				while (results.next()) {
					listeners.add(new ListenerProfile(
							results.getLong("id"),
							results.getString("name"),
							results.getString("profile_image"),
							results.getBoolean("following")));
				}
			}
		}
		return listeners;
	}

	public boolean followListener(long currentUserId, long followedUserId) throws SQLException {
		String sql = "INSERT IGNORE INTO user_follows (follower_id, followed_id) " +
				"SELECT ?, u.id FROM users u WHERE u.id = ? AND u.id <> ? " +
				"AND u.role = 'user' AND u.enable = 1 AND u.delete_date IS NULL";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, currentUserId);
			statement.setLong(2, followedUserId);
			statement.setLong(3, currentUserId);
			return statement.executeUpdate() > 0;
		}
	}

	public boolean unfollowListener(long currentUserId, long followedUserId) throws SQLException {
		String sql = "DELETE FROM user_follows WHERE follower_id = ? AND followed_id = ?";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, currentUserId);
			statement.setLong(2, followedUserId);
			return statement.executeUpdate() > 0;
		}
	}
}
