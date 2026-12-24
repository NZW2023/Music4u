package com.music4u.dao;


import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.models.Artist;




public class ArtistDAO {
	
	private final DataSource dataSource;
    private Connection connection;
    private PreparedStatement pStmt;
	private Statement stmt;
    private ResultSet rs;

    public ArtistDAO(DataSource dataSource) {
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
    public boolean createArtist(Artist artist) {
    	boolean ok = false;
        String sql = "INSERT INTO artists(name,image) VALUES (?,?)";
        try {
        	
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setString(1,artist.getName());
            pStmt.setString(2,artist.getImage());
           
            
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

	// Create the artist profile owned by a newly registered artist account.
	// This links role-based signup to the existing artist/album/song hierarchy.
	public boolean createOwnedArtist(String name, long ownerUserId) {
		String sql = "INSERT INTO artists(name, image, owner_user_id) VALUES (?, '', ?)";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setString(1, name);
			statement.setLong(2, ownerUserId);
			return statement.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public Artist getArtistByOwnerUserId(long ownerUserId) {
		String sql = "SELECT id, name, image FROM artists WHERE owner_user_id = ? AND delete_at IS NULL";
		try (Connection connection = dataSource.getConnection();
				PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setLong(1, ownerUserId);
			try (ResultSet resultSet = statement.executeQuery()) {
				if (resultSet.next()) {
					return new Artist(
						resultSet.getLong("id"),
						resultSet.getString("name"),
						resultSet.getString("image"));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}
    
    
    public boolean deleteArtist(long artistId) {
        boolean deleted = false;
        String sql = "UPDATE artists SET delete_at = CURRENT_TIMESTAMP WHERE id = ?";
        
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            pStmt.setLong(1, artistId);
            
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

    public Artist getArtistById(long artistId) {
        String sql = "SELECT id, name, image FROM artists WHERE id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, artistId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return new Artist(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("image")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateArtist(long artistId, String name, String image) {
        String sql = "UPDATE artists SET name = ?, image = ? WHERE id = ? AND delete_at IS NULL";
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, name);
            statement.setString(2, image);
            statement.setLong(3, artistId);
            return statement.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    
    
   
    
   
   	
    
    
 // Get all users
    public List<Artist> getAllArtist() {
        List<Artist> artists = new ArrayList<>();
        String sql = "SELECT * FROM artists WHERE delete_at is NULL";
        try {
            connection = dataSource.getConnection();
            pStmt = connection.prepareStatement(sql);
            rs = pStmt.executeQuery();
            while (rs.next()) {
               artists.add(new Artist(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("image")
                    
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(connection, pStmt, rs);
        }
        return artists;
    }



}
