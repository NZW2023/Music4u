package com.music4u.controllers;

import java.io.IOException;
import java.net.http.HttpRequest;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Authentication is now enforced at protected controllers and AdminRoleFilter.
// This filter is intentionally no longer registered globally so role filters
// can distinguish artist music access from regular user access.
public class LoginFilter implements Filter{

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain filterChain)
			throws IOException, ServletException {
		// TODO Auto-generated method stub
		
		HttpServletRequest httpRequest = (HttpServletRequest) request;
		HttpServletResponse httpResponse = (HttpServletResponse)response;
		
		HttpSession session = httpRequest.getSession(false);
		boolean isAuth = session != null && session.getAttribute("user") != null;
		String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());

		// Public routes allow sign-in/sign-up and static assets without authentication.
		boolean isPublic = path.equals("/login")
				|| path.startsWith("/login?")
				|| path.equals("/user")
				|| path.startsWith("/user?")
				|| path.equals("/home")
				|| path.startsWith("/home?")
				|| path.equals("/profile")
				|| path.startsWith("/profile?")
				|| path.equals("/admin")
				|| path.startsWith("/admin?")
				|| path.equals("/artist")
				|| path.startsWith("/artist?")
				|| path.equals("/album")
				|| path.startsWith("/album?")
				|| path.equals("/song")
				|| path.startsWith("/song?")
				|| path.equals("/lyrics")
				|| path.startsWith("/lyrics?")
				|| path.equals("/")
				|| path.startsWith("/template/")
				|| path.endsWith(".css")
				|| path.endsWith(".js")
				|| path.endsWith(".png")
				|| path.endsWith(".jpg")
				|| path.endsWith(".jpeg")
				|| path.endsWith(".mp3");

		if (isAuth || isPublic) {
			filterChain.doFilter(httpRequest, httpResponse);
		} else {
			// Absolute context redirect avoids wrong relative URLs on nested routes.
			httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
		}
		 
		
	}

}
