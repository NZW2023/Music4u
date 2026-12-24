package com.music4u.controllers;

import java.util.UUID;

import jakarta.servlet.http.HttpSession;

final class SessionToken {
	private static final String ATTRIBUTE = "music4uCsrfToken";

	private SessionToken() {
	}

	static String getOrCreate(HttpSession session) {
		String token = (String) session.getAttribute(ATTRIBUTE);
		if (token == null) {
			token = UUID.randomUUID().toString();
			session.setAttribute(ATTRIBUTE, token);
		}
		return token;
	}

	static boolean matches(HttpSession session, String token) {
		return token != null && token.equals(session.getAttribute(ATTRIBUTE));
	}
}
