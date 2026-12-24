package com.music4u.dao;


import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.models.Album;
import com.music4u.models.Artist;
import com.music4u.models.Song;




public class AlbumDAO {
	
	private final DataSource dataSource;
    private Connection connection;
    private PreparedStatement pStmt;
	private Statement stmt;
    private ResultSet rs;

    public AlbumDAO(DataSource dataSource) {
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
    public boolean createAlbum(Album album) {
    	boolean ok = false;
        String sql = "INSERT INTO albums(name,image,artist_id) VALUES (?,?,?)";
        try {
        	
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setString(1,album.getName());
            pStmt.setString(2,album.getImage());
            pStmt.setLong(3,album.getArtistId());

            
           
            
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
    
   
    public boolean deleteAlbum(long Id) {
        boolean deleted = false;
        String sql = "UPDATE albums SET delete_at = CURRENT_TIMESTAMP WHERE id = ?";
        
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
    
    public boolean deleteAlbumByArtistId(long Id) {
        boolean deleted = false;
        String sql = "UPDATE albums SET delete_at = CURRENT_TIMESTAMP WHERE artist_id = ?";
        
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
    
    public Album getAlbumById(long albumId) {
        String sql = "SELECT id, name, image, artist_id FROM albums WHERE id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, albumId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return new Album(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("image"),
                        resultSet.getLong("artist_id")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateAlbum(long albumId, String name, String image, long artistId) {
        String sql = "UPDATE albums SET name = ?, image = ?, artist_id = ? WHERE id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, name);
            statement.setString(2, image);
            statement.setLong(3, artistId);
            statement.setLong(4, albumId);
            return statement.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    
    public List<Album> getAllDeletedAlbum() {
        List<Album> albums = new ArrayList<>();
        String sql = "SELECT * FROM albums WHERE delete_at is NOT NULL";
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            rs = pStmt.executeQuery();
            while (rs.next()) {
               albums.add(new Album(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("image"),
                    rs.getLong("artist_id")
                    
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, rs);
        }
        return albums;
    }
   
   	
    
    
    // Return only albums belonging to one owned artist for the Artist Studio.
    public List<Album> getAllAlbumByArtistId(long artistId) {
        List<Album> albums = new ArrayList<>();
        String sql = "SELECT * FROM albums WHERE artist_id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, artistId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    albums.add(new Album(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("image"),
                        resultSet.getLong("artist_id")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return albums;
    }

 // Get all users
    public List<Album> getAllAlbum() {
        List<Album> albums = new ArrayList<>();
        String sql = "SELECT * FROM albums WHERE delete_at is NULL";
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            rs = pStmt.executeQuery();
            while (rs.next()) {
               albums.add(new Album(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("image"),
                    rs.getLong("artist_id")
                    
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, rs);
        }
        return albums;
    }
    
    
    
    public List<Album> getAlbumByArtistId(Long id) {
        List<Album> albums = new ArrayList<>();
        String sql = "SELECT * FROM albums WHERE artist_id = ? AND delete_at IS NULL"; // Add album_id condition
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setLong(1, id);  // Set the album_id in the prepared statement
            rs = pStmt.executeQuery();
            while (rs.next()) {
                albums.add(new Album(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("image"),
                    rs.getLong("artist_id")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, rs);  // Ensure resources are properly closed
        }
        return albums;
    }

	


}
