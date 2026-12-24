package com.music4u.dao;


import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.models.Song;




public class SongDAO {
	
	private final DataSource dataSource;
    private Connection connection;
    private PreparedStatement pStmt;
	private Statement stmt;
    private ResultSet rs;

    public SongDAO(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    // Close resources
    private void close(Connection connection, PreparedStatement pStmt, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (pStmt != null) pStmt.close();
            if (connection != null) connection.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // Create a new user
    public boolean createSong(Song song, long uploadedByUserId) {
    	boolean ok = false;
        String sql = "INSERT INTO songs(name,path,album_id,uploaded_at,uploaded_by_user_id) " +
                     "VALUES (?,?,?,CURRENT_TIMESTAMP,?)";
        try {
        	
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setString(1,song.getName());
            pStmt.setString(2,song.getPath());
            pStmt.setLong(3,song.getAlbumId());
            pStmt.setLong(4, uploadedByUserId);

            
           
            
            int rowEffected = pStmt.executeUpdate();
    		if(rowEffected > 0 )
    		{
    			ok = true;
    		}
    		
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, null);
        }      
        return ok;
    }
    
   
    
   
   	
    
    
 // Get all users
    public List<Song> getAllSong() {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT * FROM songs WHERE delete_at is NULL";
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            rs = pStmt.executeQuery();
            while (rs.next()) {
            	songs.add(new Song(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("path"),
                    rs.getLong("album_id")
                    
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, rs);
        }
        return songs;
    }

    
    public List<Song> getSongByAlbumId(Long id) {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT * FROM songs WHERE album_id = ? AND delete_at IS NULL"; // Add album_id condition
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setLong(1, id);  // Set the album_id in the prepared statement
            rs = pStmt.executeQuery();
            while (rs.next()) {
                songs.add(new Song(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("path"),
                    rs.getLong("album_id")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, rs);  // Ensure resources are properly closed
        }
        return songs;
    }

    public List<Song> getRecentSongsByArtistId(Long artistId) {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT s.id, s.name, s.path, s.album_id, a.name AS album_name, ar.name AS artist_name " +
                     "FROM songs s " +
                     "JOIN albums a ON s.album_id = a.id " +
                     "JOIN artists ar ON a.artist_id = ar.id " +
                     "WHERE ar.id = ? AND s.delete_at IS NULL " +
                     "AND a.delete_at IS NULL AND ar.delete_at IS NULL " +
                     "ORDER BY s.id DESC LIMIT 10";

        try (Connection connection = dataSource.getConnection();
             PreparedStatement pStmt = connection.prepareStatement(sql)) {
            pStmt.setLong(1, artistId);

            try (ResultSet rs = pStmt.executeQuery()) {
                while (rs.next()) {
                    songs.add(new Song(
                        rs.getLong("id"),
                        rs.getString("name"),
                        rs.getString("path"),
                        rs.getLong("album_id"),
                        rs.getString("album_name"),
                        rs.getString("artist_name")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return songs;
    }
    
    // Return songs under one owned artist for the Artist Studio.
    public List<Song> getAllSongsByArtistIdWithDetails(long artistId) {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT s.id, s.name, s.path, s.album_id, a.name AS album_name, " +
                     "ar.name AS artist_name, a.image AS album_image " +
                     "FROM songs s " +
                     "JOIN albums a ON s.album_id = a.id " +
                     "JOIN artists ar ON a.artist_id = ar.id " +
                     "WHERE ar.id = ? AND s.delete_at IS NULL " +
                     "AND a.delete_at IS NULL AND ar.delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, artistId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    songs.add(new Song(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("path"),
                        resultSet.getLong("album_id"),
                        resultSet.getString("album_name"),
                        resultSet.getString("artist_name"),
                        resultSet.getString("album_image")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return songs;
    }

    public List<Song> getAllSongsWithDetails() {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT s.id, s.name, s.path, s.album_id, a.name AS album_name, " +
                     "ar.name AS artist_name, a.image AS album_image " +
                     "FROM songs s " +
                     "JOIN albums a ON s.album_id = a.id " +
                     "JOIN artists ar ON a.artist_id = ar.id " +
                     "WHERE s.delete_at IS NULL";  // Filter for songs that are not deleted

        try (Connection connection = dataSource.getConnection();
             PreparedStatement pStmt = connection.prepareStatement(sql);
             ResultSet rs = pStmt.executeQuery()) {

            while (rs.next()) {
                
            	songs.add(new Song(
                        rs.getLong("id"),
                        rs.getString("name"),
                        rs.getString("path"),
                        rs.getLong("album_id"),
                        rs.getString("album_name"),
                        rs.getString("artist_name"),
                        rs.getString("album_image")
                    ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return songs;
    }

    public List<Song> getNewReleases(int limit) {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT s.id, s.name, s.path, s.album_id, a.name AS album_name, " +
                     "ar.name AS artist_name, a.image AS album_image " +
                     "FROM songs s " +
                     "JOIN albums a ON s.album_id = a.id " +
                     "JOIN artists ar ON a.artist_id = ar.id " +
                     "JOIN users artist_user ON ar.owner_user_id = artist_user.id " +
                     "JOIN users uploader ON s.uploaded_by_user_id = uploader.id " +
                     "WHERE s.delete_at IS NULL AND a.delete_at IS NULL AND ar.delete_at IS NULL " +
                     "AND artist_user.role = 'artist' AND artist_user.enable = 1 " +
                     "AND artist_user.delete_date IS NULL AND uploader.role = 'artist' " +
                     "AND uploader.id = artist_user.id AND uploader.enable = 1 " +
                     "AND uploader.delete_date IS NULL " +
                     "AND s.uploaded_at >= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL 60 DAY) " +
                     "ORDER BY s.uploaded_at DESC LIMIT ?";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    songs.add(new Song(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("path"),
                        resultSet.getLong("album_id"),
                        resultSet.getString("album_name"),
                        resultSet.getString("artist_name"),
                        resultSet.getString("album_image")
                    ));
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Could not load new releases.", e);
        }
        return songs;
    }

    public List<Song> getRecentlyPlayedSongs(long userId, int limit) throws SQLException {
        List<Song> songs = new ArrayList<>();
        String sql = "SELECT s.id, s.name, s.path, s.album_id, a.name AS album_name, " +
                     "ar.name AS artist_name, a.image AS album_image " +
                     "FROM song_play_history h " +
                     "JOIN songs s ON h.song_id = s.id " +
                     "JOIN albums a ON s.album_id = a.id " +
                     "JOIN artists ar ON a.artist_id = ar.id " +
                     "WHERE h.user_id = ? AND s.delete_at IS NULL " +
                     "AND a.delete_at IS NULL AND ar.delete_at IS NULL " +
                     "ORDER BY h.last_played_at DESC LIMIT ?";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            statement.setInt(2, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    songs.add(new Song(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("path"),
                        resultSet.getLong("album_id"),
                        resultSet.getString("album_name"),
                        resultSet.getString("artist_name"),
                        resultSet.getString("album_image")
                    ));
                }
            }
        }
        return songs;
    }

    public boolean recordSongPlay(long userId, long songId) throws SQLException {
        String sql = "INSERT INTO song_play_history (user_id, song_id, last_played_at, play_count) " +
                     "SELECT ?, s.id, CURRENT_TIMESTAMP, 1 FROM songs s " +
                     "WHERE s.id = ? AND s.delete_at IS NULL " +
                     "ON DUPLICATE KEY UPDATE last_played_at = CURRENT_TIMESTAMP, " +
                     "play_count = play_count + 1";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            statement.setLong(2, songId);
            return statement.executeUpdate() > 0;
        }
    }

    
    public boolean deleteSong(long Id) {
        boolean deleted = false;
        String sql = "UPDATE songs SET delete_at = CURRENT_TIMESTAMP WHERE id = ?";
        
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setLong(1, Id);
            
            int rowsAffected = pStmt.executeUpdate();
            if (rowsAffected > 0) {
                deleted = true; // Artist was successfully soft deleted
            }
            
        } catch (SQLException e) {
            e.printStackTrace(); // Handle exception
        } finally {
            close(connection, pStmt, null); // Clean up resources
        }
        
        return deleted; // Return the result of the soft delete operation
    }

    
    public boolean deleteSongByAlbumId(long Id) {
        boolean deleted = false;
        String sql = "UPDATE songs SET delete_at = CURRENT_TIMESTAMP WHERE album_id = ?";
        
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setLong(1, Id);
            
            int rowsAffected = pStmt.executeUpdate();
            if (rowsAffected > 0) {
                deleted = true; // Artist was successfully soft deleted
            }
            
        } catch (SQLException e) {
            e.printStackTrace(); // Handle exception
        } finally {
            close(connection, pStmt, null); // Clean up resources
        }
        
        return deleted; // Return the result of the soft delete operation
    }

    public Song getSongById(long songId) {
        String sql = "SELECT id, name, path, album_id FROM songs WHERE id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, songId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return new Song(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("path"),
                        resultSet.getLong("album_id")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Song getSongByIdWithDetails(long songId) throws SQLException {
        String sql = "SELECT s.id, s.name, s.path, s.album_id, a.name AS album_name, " +
                     "ar.name AS artist_name, a.image AS album_image " +
                     "FROM songs s " +
                     "JOIN albums a ON s.album_id = a.id " +
                     "JOIN artists ar ON a.artist_id = ar.id " +
                     "WHERE s.id = ? AND s.delete_at IS NULL " +
                     "AND a.delete_at IS NULL AND ar.delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, songId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return new Song(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("path"),
                        resultSet.getLong("album_id"),
                        resultSet.getString("album_name"),
                        resultSet.getString("artist_name"),
                        resultSet.getString("album_image")
                    );
                }
            }
        }
        return null;
    }

    public boolean updateSong(long songId, String name, String path, long albumId) {
        String sql = "UPDATE songs SET name = ?, path = ?, album_id = ? WHERE id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, name);
            statement.setString(2, path);
            statement.setLong(3, albumId);
            statement.setLong(4, songId);
            return statement.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }



}
