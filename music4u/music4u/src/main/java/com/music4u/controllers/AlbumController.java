package com.music4u.controllers;

import java.io.IOException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import javax.sql.DataSource;

import com.music4u.dao.AlbumDAO;
import com.music4u.dao.ArtistDAO;
import com.music4u.models.Album;
import com.music4u.models.Artist;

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
@WebServlet("/album")
public class AlbumController extends HttpServlet {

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
	
	private AlbumDAO albumDAO;
	private ArtistDAO artistDAO;
	
	@Override
	public void init() throws ServletException {
		// TODO Auto-generated method stub
	 albumDAO = new AlbumDAO(dataSource);
	 artistDAO = new ArtistDAO(dataSource);
	}

	
	
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		Object sessionUser = req.getSession(false) == null
			? null : req.getSession(false).getAttribute("user");
		System.out.println("ALBUM route: sessionUser=" + (sessionUser != null)
			+ ", role=" + (sessionUser instanceof com.music4u.models.User u ? u.getRole() : "none"));
		if (sessionUser instanceof com.music4u.models.User user
				&& "user".equalsIgnoreCase(user.getRole())) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Music management role required");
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
		long albumId = Long.parseLong(req.getParameter("id"));
		Album album = albumDAO.getAlbumById(albumId);
		if (album == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Album not found");
			return;
		}
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
			if (ownedArtist == null || album.getArtistId() != ownedArtist.getId()) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
					"Artists can edit only their owned albums");
				return;
			}
		}

		req.setAttribute("selectedAlbum", album);
		req.setAttribute("editing", true);
		showRegisterForm(req, resp);
	}

	private void update(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		long albumId = Long.parseLong(req.getParameter("id"));
		Album album = albumDAO.getAlbumById(albumId);
		if (album == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Album not found");
			return;
		}

		String name = req.getParameter("name");
		long artistId = Long.parseLong(req.getParameter("artist_id"));
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
			if (ownedArtist == null || artistId != ownedArtist.getId()
					|| album.getArtistId() != ownedArtist.getId()) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
					"Artists can update only their owned albums");
				return;
			}
		}
		if (artistDAO.getAllArtist().stream().noneMatch(artist -> artistId == artist.getId())) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Select a valid artist");
			return;
		}

		Part imagePart = req.getPart("image");
		String imageName = album.getImage();
		if (imagePart != null && imagePart.getSize() > 0) {
			if (!ALLOWED_MIME_TYPES.contains(imagePart.getContentType())) {
				req.setAttribute("selectedAlbum", album);
				req.setAttribute("editing", true);
				req.setAttribute("name", name);
				req.setAttribute("ok", false);
				req.setAttribute("message", "Unsupported image file type.");
				showRegisterForm(req, resp);
				return;
			}

			imageName = UploadStorage.save(imagePart, getServletContext(), "/template/album/album_img");
		}

		if (!albumDAO.updateAlbum(albumId, name, imageName, artistId)) {
			album.setName(name);
			album.setArtistId(artistId);
			req.setAttribute("selectedAlbum", album);
			req.setAttribute("editing", true);
			req.setAttribute("ok", false);
			req.setAttribute("message", "Could not update album.");
			showRegisterForm(req, resp);
			return;
		}

		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			resp.sendRedirect(req.getContextPath() + "/artist?mode=STUDIO");
		} else {
			resp.sendRedirect(req.getContextPath() + "/admin?mode=ALBUM");
		}
	}

	
	private void create(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		Long artist_id = Long.parseLong(req.getParameter("artist_id"));
		String name = req.getParameter("name");
		String message;
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
			if (ownedArtist == null || artist_id != ownedArtist.getId()) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
					"Artists can create albums only for their owned artist profile");
				return;
			}
		}
		
		System.out.println(name + artist_id);
	
		try {
			Part part = req.getPart("image");
			String mimeType = part.getContentType();
		
			if (!ALLOWED_MIME_TYPES.contains(mimeType)) {
				req.setAttribute("ok", false);
				req.setAttribute("name", name);
				req.setAttribute("message", "Unsupported file type:  or no File Upload !!");
				req.getRequestDispatcher("album?mode=FORM").forward(req, resp);
				return;
			}

			String uniqueFileName = UploadStorage.save(part, getServletContext(), "/template/album/album_img");

			Album newAlbum = new Album(name,uniqueFileName,artist_id);

			Boolean ok = albumDAO.createAlbum(newAlbum);
			if (ok) {
				req.setAttribute("ok", ok);
				req.setAttribute("message", "Artist is successfully created !!");
				req.getRequestDispatcher("album?mode=FORM").forward(req, resp);
			} else {
				req.setAttribute("ok", ok);
				message = "Create Fail";
				req.setAttribute("name", name);
				req.setAttribute("message", message);
				req.getRequestDispatcher("album?mode=FORM").forward(req, resp);

			}

		} catch (Exception ex) {
			System.out.println(ex);
			message = " Error uploading file :"  ;
			req.setAttribute("ok",false);
			req.setAttribute("name", name);
			req.setAttribute("message", message);
			req.getRequestDispatcher("album?mode=FORM").forward(req, resp);
		}

		
			
	}
	
	protected void showRegisterForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		
		List<Artist> artists;
		Object sessionUser = req.getSession().getAttribute("user");
		if (sessionUser instanceof com.music4u.models.User user
				&& "artist".equalsIgnoreCase(user.getRole())) {
			// Artist accounts can select only their owned artist profile.
			artists = new java.util.ArrayList<>();
			Artist ownedArtist = artistDAO.getArtistByOwnerUserId(user.getId());
			if (ownedArtist != null) {
				artists.add(ownedArtist);
			}
		} else {
			artists = artistDAO.getAllArtist();
		}
		  // Set artists as a request attribute
		req.setAttribute("artists", artists);
		RequestDispatcher dispatcher = req.getRequestDispatcher("template/album/create_album.jsp");
		dispatcher.forward(req,resp);
	}
	
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if ("UPDATE".equals(req.getParameter("mode"))) {
			update(req, resp);
		} else {
			doGet(req, resp);
		}
	}

}
