package com.music4u.controllers;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

import javax.sql.DataSource;

import com.music4u.dao.SocialDAO;
import com.music4u.models.User;

import jakarta.annotation.Resource;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/listeners")
public class ListenerController extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Resource(name = "jdbc/music4u_site")
	private DataSource dataSource;

	private SocialDAO socialDAO;

	@Override
	public void init() {
		socialDAO = new SocialDAO(dataSource);
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User user = requireListener(req, resp);
		if (user == null) {
			return;
		}

		String query = req.getParameter("q");
		query = query == null ? "" : query.trim();
		try {
			req.setAttribute("query", query);
			req.setAttribute("csrfToken", SessionToken.getOrCreate(req.getSession()));
			req.setAttribute("listeners", socialDAO.searchListeners(user.getId(), query));
			req.getRequestDispatcher("/template/user/listeners.jsp").forward(req, resp);
		} catch (SQLException e) {
			throw new ServletException("Could not search listener accounts.", e);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User user = requireListener(req, resp);
		if (user == null) {
			return;
		}
		String requestToken = req.getParameter("csrf_token");
		if (!SessionToken.matches(req.getSession(), requestToken)) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid form submission.");
			return;
		}

		String action = req.getParameter("action");
		if (!"FOLLOW".equals(action) && !"UNFOLLOW".equals(action)) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid follow action.");
			return;
		}
		long followedUserId;
		try {
			followedUserId = Long.parseLong(req.getParameter("user_id"));
		} catch (NumberFormatException e) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid listener is required.");
			return;
		}

		try {
			boolean changed = switch (action) {
				case "FOLLOW" -> socialDAO.followListener(user.getId(), followedUserId);
				case "UNFOLLOW" -> socialDAO.unfollowListener(user.getId(), followedUserId);
				default -> false;
			};
			if (!changed) {
				resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Listener or follow relationship was not found.");
				return;
			}
			String query = req.getParameter("q");
			String encodedQuery = URLEncoder.encode(query == null ? "" : query, StandardCharsets.UTF_8);
			resp.sendRedirect(req.getContextPath() + "/listeners?q=" + encodedQuery);
		} catch (SQLException e) {
			throw new ServletException("Could not update the listener follow.", e);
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
