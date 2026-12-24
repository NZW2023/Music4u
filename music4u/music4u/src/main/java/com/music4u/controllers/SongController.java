package com.music4u.controllers;

import java.io.IOException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import javax.sql.DataSource;

import com.music4u.dao.AlbumDAO;
import com.music4u.dao.ArtistDAO;
import com.music4u.dao.SongDAO;
import com.music4u.models.Album;
import com.music4u.models.Artist;
import com.music4u.models.Song;

import jakarta.annotation.Resource;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@MultipartConfig(
	    fileSizeThreshold = 1024 * 1024, // 1 MB
	    maxFileSize = 1024L * 1024L * 10000L, // 10,000 MB (use 'L' for large values)
	    maxRequestSize = 1024L * 1024L * 10000L // 10,000 MB
	)
@WebServlet("/song")
public class SongController extends HttpServlet {

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	private static final Set<String> ALLOWED_MIME_TYPES = new HashSet<>();

	// Initialize allowed media types (image and video)
	static {
	    ALLOWED_MIME_TYPES.add("audio/mpeg");  // MIME type for MP3 files
	}


	
	@Resource(name="jdbc/music4u_site")
	private DataSource dataSource;
	
	private AlbumDAO albumDAO;
	private SongDAO songDAO;
	
	@Override
	public void init() throws ServletException {
		// TODO Auto-generated method stub
	 albumDAO = new AlbumDAO(dataSource);
	 songDAO = new SongDAO(dataSource);
	}

	
	
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		Object sessionUser = req.getSession(false) == null
			? null : req.getSession(false).getAttribute("user");
		System.out.println("SONG route: sessionUser=" + (sessionUser != null)
			+ ", role=" + (sessionUser instanceof com.music4u.models.User u ? u.getRole() : "none"));
		if (!(sessionUser instanceof com.music4u.models.User user)
				|| (!"admin".equalsIgnoreCase(user.getRole())
					&& !"artist".equalsIgnoreCase(user.getRole()))) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin or artist role required");
			return;
		}
      String mode = req.getParameter("mode");
		
		if(mode == null)
		{
			mode = "FORM";
		}
		
		switch(mode) {
		
		case "FORM":
			showRegisterForm(req, resp);
			break;
		case "CREATE":
			create(req, resp);
			break;
		case "EDIT":
			edit(req, resp);
			break;
		case "UPDATE":
			resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
			break;
			
		default:
			showRegisterForm(req, resp);
			break;
		}
	}
	
	private void edit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		long songId = Long.parseLong(req.getParameter("id"));
		Song song = songDAO.getSongById(songId);
		if (song == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found");
			return;
		}
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			Artist ownedArtist = new com.music4u.dao.ArtistDAO(dataSource)
				.getArtistByOwnerUserId(user.getId());
			Album selectedAlbum = albumDAO.getAlbumById(song.getAlbumId());
			if (ownedArtist == null || selectedAlbum == null
					|| selectedAlbum.getArtistId() != ownedArtist.getId()) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
					"Artists can edit only their owned songs");
				return;
			}
		}

		req.setAttribute("selectedSong", song);
		req.setAttribute("editing", true);
		showRegisterForm(req, resp);
	}

	private void update(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		long songId = Long.parseLong(req.getParameter("id"));
		Song song = songDAO.getSongById(songId);
		if (song == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found");
			return;
		}

		String name = req.getParameter("name");
		long albumId = Long.parseLong(req.getParameter("album_id"));
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			Artist ownedArtist = new com.music4u.dao.ArtistDAO(dataSource)
				.getArtistByOwnerUserId(user.getId());
			Album selectedAlbum = albumDAO.getAlbumById(albumId);
			if (ownedArtist == null || selectedAlbum == null
					|| selectedAlbum.getArtistId() != ownedArtist.getId()) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
					"Artists can update songs only in their owned albums");
				return;
			}
		}
		if (albumDAO.getAllAlbum().stream().noneMatch(album -> albumId == album.getId())) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Select a valid album");
			return;
		}

		Part songPart = req.getPart("path");
		String path = song.getPath();
		if (songPart != null && songPart.getSize() > 0) {
			if (!ALLOWED_MIME_TYPES.contains(songPart.getContentType())) {
				req.setAttribute("selectedSong", song);
				req.setAttribute("editing", true);
				req.setAttribute("name", name);
				req.setAttribute("ok", false);
				req.setAttribute("message", "Unsupported audio file type.");
				showRegisterForm(req, resp);
				return;
			}

			path = UploadStorage.save(songPart, getServletContext(), "/template/song/songFiles");
		}

		if (!songDAO.updateSong(songId, name, path, albumId)) {
			song.setName(name);
			song.setAlbumId(albumId);
			req.setAttribute("selectedSong", song);
			req.setAttribute("editing", true);
			req.setAttribute("ok", false);
			req.setAttribute("message", "Could not update song.");
			showRegisterForm(req, resp);
			return;
		}

		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			resp.sendRedirect(req.getContextPath() + "/artist?mode=STUDIO");
		} else {
			resp.sendRedirect(req.getContextPath() + "/admin?mode=SONG");
		}
	}

	
	private void create(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		Long album_id = Long.parseLong(req.getParameter("album_id"));
		String name = req.getParameter("name");
		String message;
		Object sessionUser = req.getSession().getAttribute("user");
		if (!(sessionUser instanceof com.music4u.models.User user)) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin or artist role required");
			return;
		}
		if ("artist".equalsIgnoreCase(user.getRole())) {
			Artist ownedArtist = new com.music4u.dao.ArtistDAO(dataSource)
				.getArtistByOwnerUserId(user.getId());
			Album selectedAlbum = albumDAO.getAlbumById(album_id);
			if (ownedArtist == null || selectedAlbum == null
					|| selectedAlbum.getArtistId() != ownedArtist.getId()) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
					"Artists can upload songs only to their owned albums");
				return;
			}
		}
	
		try {
			Part part = req.getPart("path");
			String mimeType = part.getContentType();
		
			if (!ALLOWED_MIME_TYPES.contains(mimeType)) {
				req.setAttribute("ok", false);
				req.setAttribute("name", name);
				req.setAttribute("message", "Unsupported file type:  or no File Upload !!");
				req.getRequestDispatcher("song?mode=FORM").forward(req, resp);
				return;
			}

			String uniqueFileName = UploadStorage.save(part, getServletContext(), "/template/song/songFiles");

			Song newSong = new Song(name,uniqueFileName,album_id);

			Boolean ok = songDAO.createSong(newSong, user.getId());
			if (ok) {
				req.setAttribute("ok", ok);
				req.setAttribute("message", "Artist is successfully created !!");
				req.getRequestDispatcher("song?mode=FORM").forward(req, resp);
			} else {
				req.setAttribute("ok", ok);
				message = "Create Fail";
				req.setAttribute("message", message);
				req.getRequestDispatcher("song?mode=FORM").forward(req, resp);

			}

		} catch (Exception ex) {
			
			message = "Unsupported File or Error uploading file :" ;
			req.setAttribute("ok",false);
			req.setAttribute("name", name);
			req.setAttribute("message", message);
			req.getRequestDispatcher("song?mode=FORM").forward(req, resp);
		}

		
			
	}
	
	protected void showRegisterForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		List<Album> albums;
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			// Artist accounts can upload songs only to their owned albums.
			Artist ownedArtist = new com.music4u.dao.ArtistDAO(dataSource)
				.getArtistByOwnerUserId(user.getId());
			albums = ownedArtist == null
				? java.util.List.of()
				: albumDAO.getAllAlbumByArtistId(ownedArtist.getId());
		} else {
			albums = albumDAO.getAllAlbum();
		}
		  // Set artists as a request attribute
		req.setAttribute("albums", albums);
		RequestDispatcher dispatcher = req.getRequestDispatcher("template/song/create_song.jsp");
		dispatcher.forward(req,resp);
	}
	
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Object sessionUser = req.getSession(false) == null
			? null : req.getSession(false).getAttribute("user");
		if (!(sessionUser instanceof com.music4u.models.User user)
				|| (!"admin".equalsIgnoreCase(user.getRole())
					&& !"artist".equalsIgnoreCase(user.getRole()))) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin or artist role required");
			return;
		}
		if ("UPDATE".equals(req.getParameter("mode"))) {
			update(req, resp);
		} else {
			doGet(req, resp);
		}
	}

}
