package com.music4u.controllers;

import java.io.IOException;
import java.util.HashSet;
import java.util.Set;

import javax.sql.DataSource;

import com.music4u.dao.AlbumDAO;
import com.music4u.dao.ArtistDAO;
import com.music4u.dao.SongDAO;
import com.music4u.dao.UserDAO;
import com.music4u.models.Artist;
import com.music4u.models.Album;
import com.music4u.models.Song;
import com.music4u.models.User;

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
@WebServlet("/artist")
public class ArtistController extends HttpServlet {

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	private static final Set<String> ALLOWED_MIME_TYPES = new HashSet<>();

	// Initialize allowed media types (image and video)
	static {
		ALLOWED_MIME_TYPES.add("image/jpeg");
		ALLOWED_MIME_TYPES.add("image/png");
		ALLOWED_MIME_TYPES.add("image/jpg");
	}

	
	@Resource(name="jdbc/music4u_site")
	private DataSource dataSource;
	
	private ArtistDAO artistDAO;
	private AlbumDAO albumDAO;
	private SongDAO songDAO;
	
	@Override
	public void init() throws ServletException {
		artistDAO = new ArtistDAO(dataSource);
		albumDAO = new AlbumDAO(dataSource);
		songDAO = new SongDAO(dataSource);
	}

	
	
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		Object sessionUser = req.getSession(false) == null
			? null : req.getSession(false).getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "user".equalsIgnoreCase(user.getRole())) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Music management role required");
			return;
		}
      String mode = req.getParameter("mode");
		
		if(mode == null)
		{
			mode = sessionUser instanceof User user && "artist".equalsIgnoreCase(user.getRole())
				? "STUDIO" : "FORM";
		}
		if (sessionUser instanceof User user && "artist".equalsIgnoreCase(user.getRole())
				&& !mode.equals("STUDIO") && !mode.equals("DELALBUM") && !mode.equals("DELSONG")) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Artist profile management is admin-only");
			return;
		}
		
		switch(mode) {
		
		case "FORM":
			showRegisterForm(req, resp);
			break;
		case "STUDIO":
			showArtistStudio(req, resp);
			break;
		case "DELALBUM":
			deleteOwnedAlbum(req, resp);
			break;
		case "DELSONG":
			deleteOwnedSong(req, resp);
			break;
		case "REGISTER":
			register(req, resp);
			break;
			
		case "DEL":
			register(req, resp);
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

	private void showArtistStudio(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User user = requireArtistUser(req, resp);
		if (user == null) {
			return;
		}

		Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
		if (ownedArtist == null) {
			artistDAO.createOwnedArtist(user.getName(), user.getId());
			ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
		}
		if (ownedArtist == null) {
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
				"Could not create the owned artist profile");
			return;
		}

		req.setAttribute("ownedArtist", ownedArtist);
		req.setAttribute("ownedAlbums", albumDAO.getAllAlbumByArtistId(ownedArtist.getId()));
		req.setAttribute("ownedSongs", songDAO.getAllSongsByArtistIdWithDetails(ownedArtist.getId()));
		req.getRequestDispatcher("template/artist/studio.jsp").forward(req, resp);
	}

	private void deleteOwnedAlbum(HttpServletRequest req, HttpServletResponse resp)
			throws IOException {
		User user = requireArtistUser(req, resp);
		if (user == null) {
			return;
		}
		long albumId = Long.parseLong(req.getParameter("id"));
		Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
		Album album = albumDAO.getAlbumById(albumId);
		if (album == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Album not found");
			return;
		}
		if (ownedArtist == null || album.getArtistId() != ownedArtist.getId()) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Artists can delete only their owned albums");
			return;
		}
		if (!albumDAO.deleteAlbum(albumId)) {
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Could not delete album");
			return;
		}
		if (!songDAO.getSongByAlbumId(albumId).isEmpty() && !songDAO.deleteSongByAlbumId(albumId)) {
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Could not delete album songs");
			return;
		}
		resp.sendRedirect(req.getContextPath() + "/artist?mode=STUDIO");
	}

	private void deleteOwnedSong(HttpServletRequest req, HttpServletResponse resp)
			throws IOException {
		User user = requireArtistUser(req, resp);
		if (user == null) {
			return;
		}
		long songId = Long.parseLong(req.getParameter("id"));
		Song song = songDAO.getSongById(songId);
		if (song == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found");
			return;
		}
		Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
		Album album = albumDAO.getAlbumById(song.getAlbumId());
		if (ownedArtist == null || album == null || album.getArtistId() != ownedArtist.getId()) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Artists can delete only their owned songs");
			return;
		}
		if (!songDAO.deleteSong(songId)) {
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Could not delete song");
			return;
		}
		resp.sendRedirect(req.getContextPath() + "/artist?mode=STUDIO");
	}

	private User requireArtistUser(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		Object sessionUser = req.getSession(false) == null
			? null : req.getSession(false).getAttribute("user");
		if (!(sessionUser instanceof User user) || !"artist".equalsIgnoreCase(user.getRole())) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Artist role required");
			return null;
		}
		return user;
	}
	
	private void edit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		long artistId = Long.parseLong(req.getParameter("id"));
		Artist artist = artistDAO.getArtistById(artistId);
		if (artist == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Artist not found");
			return;
		}

		req.setAttribute("artist", artist);
		req.setAttribute("editing", true);
		showRegisterForm(req, resp);
	}

	private void update(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		long artistId = Long.parseLong(req.getParameter("id"));
		Artist artist = artistDAO.getArtistById(artistId);
		if (artist == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Artist not found");
			return;
		}

		String name = req.getParameter("name");
		Part imagePart = req.getPart("image");
		String imageName = artist.getImage();
		if (imagePart != null && imagePart.getSize() > 0) {
			if (!ALLOWED_MIME_TYPES.contains(imagePart.getContentType())) {
				req.setAttribute("artist", artist);
				req.setAttribute("editing", true);
				req.setAttribute("name", name);
				req.setAttribute("ok", false);
				req.setAttribute("message", "Unsupported image file type.");
				showRegisterForm(req, resp);
				return;
			}

			imageName = UploadStorage.save(imagePart, getServletContext(), "/template/artist/artistImg");
		}

		if (!artistDAO.updateArtist(artistId, name, imageName)) {
			artist.setName(name);
			req.setAttribute("artist", artist);
			req.setAttribute("editing", true);
			req.setAttribute("name", name);
			req.setAttribute("ok", false);
			req.setAttribute("message", "Could not update artist.");
			showRegisterForm(req, resp);
			return;
		}

		resp.sendRedirect("admin?mode=ARTIST");
	}

	
	private void register(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		String name = req.getParameter("name");
		String message;
		System.out.println("HHHHHHHHHH " + name);
		try {
			Part part = req.getPart("image");
			String mimeType = part.getContentType();
			System.out.println(mimeType);
			if (!ALLOWED_MIME_TYPES.contains(mimeType)) {
				req.setAttribute("ok",false);
				req.setAttribute("name",name);
				req.setAttribute("message", "Unsupported file type:  or no File Upload !!");
				req.getRequestDispatcher("artist?mode=FORM").forward(req, resp);
				return;
			}

			String uniqueFileName = UploadStorage.save(part, getServletContext(), "/template/artist/artistImg");

			Artist newArtist = new Artist(name,uniqueFileName);

			Boolean ok = artistDAO.createArtist(newArtist);
			if (ok) {
				req.setAttribute("ok", ok);
				req.setAttribute("message", "Artist is successfully created !!");
				req.getRequestDispatcher("artist?mode=FORM").forward(req, resp);
			} else {
				req.setAttribute("ok", ok);
				message = "Create Fail";
				req.setAttribute("name",name);
				req.setAttribute("message", message);
				req.getRequestDispatcher("artist?mode=FORM").forward(req, resp);

			}

		} catch (Exception ex) {
			
			message = "Unsupported File or Error uploading file :" ;
			req.setAttribute("ok",false);
			req.setAttribute("name", name);
			req.setAttribute("message", message);
			req.getRequestDispatcher("artist?mode=FORM").forward(req, resp);
		}

		
			
	}
	
	protected void showRegisterForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		RequestDispatcher dispatcher = req.getRequestDispatcher("template/artist/create_artist.jsp");
		dispatcher.forward(req,resp);
	}
	
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Object sessionUser = req.getSession(false) == null
			? null : req.getSession(false).getAttribute("user");
		if (!(sessionUser instanceof User user) || !"admin".equalsIgnoreCase(user.getRole())) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin role required");
			return;
		}
		if ("UPDATE".equals(req.getParameter("mode"))) {
			update(req, resp);
		} else {
			doGet(req, resp);
		}
	}

}
