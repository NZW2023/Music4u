package com.music4u.controllers;

import java.io.IOException;

import com.music4u.models.User;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Role checks are performed in AdminController and music controllers.
// This filter is intentionally no longer registered to avoid redirect/session conflicts.
public class AdminRoleFilter implements Filter {

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest httpRequest = (HttpServletRequest) request;
		HttpServletResponse httpResponse = (HttpServletResponse) response;
		HttpSession session = httpRequest.getSession(false);
		Object sessionUser = session == null ? null : session.getAttribute("user");

		if (!(sessionUser instanceof User user)) {
			httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
			return;
		}
		String role = user.getRole() == null ? "" : user.getRole().toLowerCase();
		String path = httpRequest.getServletPath();
		String mode = httpRequest.getParameter("mode");

		// Artists have full music CRUD access, but cannot manage listener accounts.
		boolean artistAllowed = "artist".equals(role)
				&& ("/artist".equals(path)
					|| "/album".equals(path)
					|| "/song".equals(path)
					|| ("/admin".equals(path) && mode != null
						&& (mode.equals("STUDIO") || mode.equals("ARTIST") || mode.equals("ALBUM") || mode.equals("SONG")
							|| mode.equals("DELARTIST") || mode.equals("DELALBUM") || mode.equals("DELSONG")
							|| mode.equals("SEARCHARTIST") || mode.equals("SEARCHALBUM") || mode.equals("SEARCHSONG"))));

		if (!"admin".equals(role) && !artistAllowed) {
			httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN, "Music management role required");
			return;
		}

		chain.doFilter(request, response);
	}
}
