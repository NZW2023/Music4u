package com.music4u.controllers;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import javax.sql.DataSource;

import com.music4u.dao.MessageDAO;
import com.music4u.dao.SongDAO;
import com.music4u.models.ListenerProfile;
import com.music4u.models.User;

import jakarta.annotation.Resource;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/messages")
public class MessageController extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Resource(name = "jdbc/music4u_site")
	private DataSource dataSource;

	private MessageDAO messageDAO;
	private SongDAO songDAO;

	@Override
	public void init() {
		messageDAO = new MessageDAO(dataSource);
		songDAO = new SongDAO(dataSource);
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User user = requireListener(req, resp);
		if (user == null) {
			return;
		}

		if ("RECIPIENTS".equals(req.getParameter("mode"))) {
			writeRecipients(req, resp, user);
			return;
		}

		try {
			req.setAttribute("messages", messageDAO.getInbox(user.getId()));
			req.getRequestDispatcher("/template/user/messages.jsp").forward(req, resp);
		} catch (SQLException e) {
			throw new ServletException("Could not load the message inbox.", e);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User user = requireListener(req, resp);
		if (user == null) {
			return;
		}
		if (!SessionToken.matches(req.getSession(), req.getHeader("X-CSRF-Token"))) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid form submission.");
			return;
		}

		Long songId = parseId(req.getParameter("song_id"));
		Long recipientId = parseId(req.getParameter("recipient_id"));
		if (songId == null || recipientId == null) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid song and recipient are required.");
			return;
		}

		try {
			if (!messageDAO.sendSongShare(user.getId(), recipientId, songId)) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
						"Share songs only with active listeners who mutually follow you.");
				return;
			}
			resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
		} catch (SQLException e) {
			throw new ServletException("Could not send the song share.", e);
		}
	}

	private void writeRecipients(HttpServletRequest req, HttpServletResponse resp, User user)
			throws IOException, ServletException {
		Long songId = parseId(req.getParameter("song_id"));
		if (songId == null) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid song_id is required.");
			return;
		}
		if (songDAO.getSongById(songId) == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found.");
			return;
		}

		try {
			List<ListenerProfile> recipients = messageDAO.getMutualListeners(user.getId());
			resp.setCharacterEncoding("UTF-8");
			resp.setContentType("application/json");
			resp.setHeader("Cache-Control", "no-store");
			resp.getWriter().write(toJson(recipients));
		} catch (SQLException e) {
			throw new ServletException("Could not load mutual followers.", e);
		}
	}

	private String toJson(List<ListenerProfile> recipients) {
		StringBuilder json = new StringBuilder("[");
		for (int index = 0; index < recipients.size(); index++) {
			ListenerProfile recipient = recipients.get(index);
			if (index > 0) {
				json.append(',');
			}
			json.append("{\"id\":").append(recipient.getId())
					.append(",\"name\":\"").append(escapeJson(recipient.getName())).append("\"}");
		}
		return json.append(']').toString();
	}

	private String escapeJson(String value) {
		return value.replace("\\", "\\\\")
				.replace("\"", "\\\"")
				.replace("\r", "\\r")
				.replace("\n", "\\n")
				.replace("\t", "\\t");
	}

	private Long parseId(String value) {
		try {
			long id = Long.parseLong(value);
			return id > 0 ? id : null;
		} catch (NumberFormatException e) {
			return null;
		}
	}

	private User requireListener(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		Object sessionUser = req.getSession(false) == null
				? null : req.getSession(false).getAttribute("user");
		if (sessionUser instanceof User user && "user".equalsIgnoreCase(user.getRole())) {
			return user;
		}
		resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Listener account required.");
		return null;
	}
}
