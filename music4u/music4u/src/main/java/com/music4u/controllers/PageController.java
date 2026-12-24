package com.music4u.controllers;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.sql.DataSource;


import com.music4u.dao.AlbumDAO;
import com.music4u.dao.ArtistDAO;
import com.music4u.dao.SocialDAO;
import com.music4u.dao.SongDAO;
import com.music4u.dao.UserDAO;
import com.music4u.models.Album;
import com.music4u.models.Artist;
import com.music4u.models.ListenerProfile;
import com.music4u.models.Song;
import com.music4u.models.User;

import jakarta.annotation.Resource;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/home")
public class PageController  extends HttpServlet{

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	@Resource(name="jdbc/music4u_site")
	private DataSource dataSource;
	
	private UserDAO userDAO;
	private SongDAO songDAO;
	private ArtistDAO artistDAO;
	private AlbumDAO albumDAO;
	private SocialDAO socialDAO;
	@Override
	public void init() throws ServletException {
		// TODO Auto-generated method stub
		userDAO = new UserDAO(dataSource);
		songDAO = new SongDAO(dataSource);
		artistDAO = new ArtistDAO(dataSource);
		albumDAO = new AlbumDAO(dataSource);
		socialDAO = new SocialDAO(dataSource);
	}


	public PageController() {
		
	}
	
	

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		String mode = req.getParameter("mode");
		
		if(mode == null)
		{
			mode = "HOME";
		}
		
		switch(mode) {
		
		case "HOME":
			showHomePage(req, resp);
			break;
		case "ALBUM":
			showAlbum(req, resp);
			break;
			
		case "SONGLIST":
			playSong(req, resp);
			break;
		case "SEARCH":
			search(req, resp);
			break;
		
		default:
			showHomePage(req, resp);
			break;
		}
	}
	
	
	private void search(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String query = req.getParameter("query");
		query = query == null ? "" : query.trim();
		if (query.isEmpty()) {
			showHomePage(req, resp);
			return;
		}

		String normalizedQuery = query.toLowerCase(Locale.ROOT);
		List<Artist> artists = artistDAO.getAllArtist();
		List<Album> albums = albumDAO.getAllAlbum();
		Map<Long, String> artistNames = new HashMap<>();
		for (Artist artist : artists) {
			artistNames.put(artist.getId(), artist.getName());
		}

		Map<Long, Album> albumsById = new HashMap<>();
		for (Album album : albums) {
			album.setArtistName(artistNames.get(album.getArtistId()));
			albumsById.put(album.getId(), album);
		}

		List<Artist> matchingArtists = artists.stream()
				.filter(artist -> containsIgnoreCase(artist.getName(), normalizedQuery))
				.toList();
		List<Album> matchingAlbums = albums.stream()
				.filter(album -> containsIgnoreCase(album.getName(), normalizedQuery)
						|| containsIgnoreCase(album.getArtistName(), normalizedQuery))
				.toList();

		List<Song> matchingSongs = new ArrayList<>();
		for (Song song : songDAO.getAllSongsWithDetails()) {
			Album album = albumsById.get(song.getAlbumId());
			if (album == null || !artistNames.containsKey(album.getArtistId())) {
				continue;
			}

			String artistName = artistNames.get(album.getArtistId());
			song.setAlbumName(album.getName());
			song.setArtistName(artistName);
			song.setAlbumImage(album.getImage());
			if (containsIgnoreCase(song.getName(), normalizedQuery)
					|| containsIgnoreCase(album.getName(), normalizedQuery)
					|| containsIgnoreCase(artistName, normalizedQuery)) {
				matchingSongs.add(song);
			}
		}

		List<ListenerProfile> matchingListeners = List.of();
		Object sessionUser = req.getSession(false) == null
				? null : req.getSession(false).getAttribute("user");
		if (sessionUser instanceof User user && "user".equalsIgnoreCase(user.getRole())) {
			try {
				matchingListeners = socialDAO.searchListeners(user.getId(), query);
			} catch (SQLException e) {
				throw new ServletException("Could not search listener accounts.", e);
			}
			req.setAttribute("csrfToken", SessionToken.getOrCreate(req.getSession()));
		}

		req.setAttribute("query", query);
		req.setAttribute("searchPerformed", true);
		req.setAttribute("searchArtists", matchingArtists);
		req.setAttribute("searchAlbums", matchingAlbums);
		req.setAttribute("searchSongs", matchingSongs);
		req.setAttribute("searchListeners", matchingListeners);
		req.setAttribute("artists", artists);
		req.setAttribute("albums", albums);

		RequestDispatcher dispatcher = req.getRequestDispatcher("template/views/index.jsp");
		dispatcher.forward(req, resp);
	}

	private boolean containsIgnoreCase(String value, String normalizedQuery) {
		return value != null && value.toLowerCase(Locale.ROOT).contains(normalizedQuery);
	}


	
	
	protected void showHomePage(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
	    List<Artist> artists = artistDAO.getAllArtist(); 
	    List<Album> albums = albumDAO.getAllAlbum(); 
	    List<Song> songs = songDAO.getAllSongsWithDetails();

	    // Create a Map for quick lookup of artist names by ID
	    Map<Long, String> artistMap = new HashMap<>();
	    for (Artist artist : artists) {
	        artistMap.put(artist.getId(), artist.getName());
	    }

	    // Add artist names to albums
	    for (Album album : albums) {
	        String artistName = artistMap.get(album.getArtistId()); // Assuming getArtistId() gives the artist ID for the album
	        album.setArtistName(artistName); // Assuming you have a setter for artistName in the Album class
	    }

	    // Set attributes for the request
	    req.setAttribute("artists", artists);
	    req.setAttribute("albums", albums);
	    req.setAttribute("songs", songs);
	    req.setAttribute("newReleases", songDAO.getNewReleases(12));
	    req.setAttribute("recentSongs", getRandomRecentSongs(req));
	    req.setAttribute("csrfToken", SessionToken.getOrCreate(req.getSession()));
	    
	    // Forward the request to the JSP page
	    RequestDispatcher dispatcher = req.getRequestDispatcher("template/views/index.jsp");
	    dispatcher.forward(req, resp);
	}

	private List<Song> getRandomRecentSongs(HttpServletRequest req) throws ServletException {
		Object sessionUser = req.getSession(false) == null
				? null : req.getSession(false).getAttribute("user");
		if (!(sessionUser instanceof User user)) {
			return List.of();
		}

		try {
			List<Song> recentSongs = songDAO.getRecentlyPlayedSongs(user.getId(), 20);
			Collections.shuffle(recentSongs);
			return new ArrayList<>(recentSongs.subList(0, Math.min(7, recentSongs.size())));
		} catch (SQLException e) {
			throw new ServletException("Could not load recently played songs.", e);
		}
	}

	
 protected void showAlbum(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
	
		Long artistId = Long.parseLong(req.getParameter("artist_id"));
		List<Artist> artists = artistDAO.getAllArtist();
		Artist selectedArtist = artists.stream()
				.filter(artist -> artistId.equals(artist.getId()))
				.findFirst()
				.orElse(null);
		if (selectedArtist == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Artist not found");
			return;
		}

		List<Album> albums = albumDAO.getAlbumByArtistId(artistId);
		for (Album album : albums) {
			album.setArtistName(selectedArtist.getName());
		}

		List<Song> recentSongs = songDAO.getRecentSongsByArtistId(artistId);
		req.setAttribute("artists", artists);
		req.setAttribute("albums", albums);
		req.setAttribute("selectedArtist", selectedArtist);
		req.setAttribute("recentArtistSongs", recentSongs);
		req.setAttribute("songs", recentSongs);
		req.setAttribute("artist_id", artistId);
		RequestDispatcher dispatcher = req.getRequestDispatcher("template/views/index.jsp");
		dispatcher.forward(req, resp);
		
	}

 
 	protected void playSong(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
 		
		Long album_id = Long.parseLong(req.getParameter("album_id"));
		List<Artist> artists = artistDAO.getAllArtist(); 
		List<Album> albums = albumDAO.getAllAlbum();
		List<Song>songs = songDAO.getSongByAlbumId(album_id);
		
		
		 // Create a Map for quick lookup of artist names by ID
	    Map<Long, String> artistMap = new HashMap<>();
	    for (Artist artist : artists) {
	        artistMap.put(artist.getId(), artist.getName());
	    }

	    // Add artist names to albums
	    for (Album album : albums) {
	        String artistName = artistMap.get(album.getArtistId()); // Assuming getArtistId() gives the artist ID for the album
	        album.setArtistName(artistName); // Assuming you have a setter for artistName in the Album class
	    }

		
		req.setAttribute("artists", artists);
		req.setAttribute("albums", albums);
		req.setAttribute("songs", songs);
 		RequestDispatcher dispatcher = req.getRequestDispatcher("template/views/musicplayer.jsp");
		dispatcher.forward(req,resp);
 	}
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setCharacterEncoding("UTF-8");
		if ("PLAY".equals(req.getParameter("mode"))) {
			recordSongPlay(req, resp);
			return;
		}
		doGet(req, resp);
	}

	private void recordSongPlay(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User user = (User) req.getSession().getAttribute("user");
		if (user == null || user.getId() == null) {
			resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
			return;
		}

		long songId;
		try {
			songId = Long.parseLong(req.getParameter("song_id"));
		} catch (NumberFormatException e) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid song_id is required.");
			return;
		}
		if (songId <= 0) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid song_id is required.");
			return;
		}

		try {
			if (!songDAO.recordSongPlay(user.getId(), songId)) {
				resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found.");
				return;
			}
			resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
		} catch (SQLException e) {
			log("Could not record recently played song.", e);
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
		}
	}
	
	

}
