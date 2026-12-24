package com.music4u.controllers;

import java.io.IOException;
import java.security.NoSuchAlgorithmException;
import java.security.spec.InvalidKeySpecException;
import java.util.Set;

import javax.sql.DataSource;

import com.music4u.crypto.PasswordEncoder;
import com.music4u.crypto.PasswordValidator;
import com.music4u.dao.UserDAO;
import com.music4u.models.User;

import jakarta.annotation.Resource;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/profile")
@MultipartConfig(
	fileSizeThreshold = 1024 * 1024,
	maxFileSize = 5 * 1024 * 1024,
	maxRequestSize = 6 * 1024 * 1024
)
public class ProfileController extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private static final Set<String> ALLOWED_IMAGE_TYPES = Set.of("image/jpeg", "image/jpg", "image/png");

	@Resource(name = "jdbc/music4u_site")
	private DataSource dataSource;

	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		userDAO = new UserDAO(dataSource);
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User user = getSessionUser(req, resp);
		if (user != null) {
			showProfile(req, resp, user, null, null);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User user = getSessionUser(req, resp);
		if (user == null) {
			return;
		}

		String mode = req.getParameter("mode");
		if (mode == null) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Profile action is required.");
			return;
		}

		switch (mode) {
			case "SAVE_PROFILE" -> saveProfile(req, resp, user);
			case "CHANGE_PASSWORD" -> changePassword(req, resp, user);
			default -> resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid profile action.");
		}
	}

	private User getSessionUser(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		HttpSession session = req.getSession(false);
		if (session != null && session.getAttribute("user") instanceof User user) {
			return user;
		}
		resp.sendRedirect(req.getContextPath() + "/login");
		return null;
	}

	private void saveProfile(HttpServletRequest req, HttpServletResponse resp, User user)
			throws ServletException, IOException {
		String name = req.getParameter("name");
		if (name == null || name.trim().isEmpty() || name.trim().length() > 255) {
			showProfile(req, resp, user, "Enter a name of 1 to 255 characters.", "danger");
			return;
		}
		name = name.trim();

		String profileImage = user.getProfileImage();
		Part imagePart = req.getPart("profile_image");
		if (imagePart != null && imagePart.getSize() > 0) {
			if (!ALLOWED_IMAGE_TYPES.contains(imagePart.getContentType())) {
				showProfile(req, resp, user, "Choose a JPG or PNG profile image.", "danger");
				return;
			}
			profileImage = UploadStorage.save(imagePart, getServletContext(), "/template/user/profile-images");
		}

		if (!userDAO.updateProfile(user.getId(), name, profileImage)) {
			req.setAttribute("profileName", name);
			showProfile(req, resp, user, "Could not save your profile. Please try again.", "danger");
			return;
		}

		user.setName(name);
		user.setProfileImage(profileImage);
		req.getSession(false).setAttribute("user", user);
		showProfile(req, resp, user, "Profile updated.", "success");
	}

	private void changePassword(HttpServletRequest req, HttpServletResponse resp, User user)
			throws ServletException, IOException {
		String currentPassword = req.getParameter("current_password");
		String newPassword = req.getParameter("new_password");
		String confirmPassword = req.getParameter("confirm_password");

		if (currentPassword == null || currentPassword.isEmpty()
				|| newPassword == null || newPassword.isEmpty()
				|| confirmPassword == null || confirmPassword.isEmpty()) {
			showProfile(req, resp, user, "Complete all password fields.", "danger");
			return;
		}
		if (newPassword.length() < 8 || newPassword.length() > 128) {
			showProfile(req, resp, user, "The new password must be 8 to 128 characters.", "danger");
			return;
		}
		if (!newPassword.equals(confirmPassword)) {
			showProfile(req, resp, user, "The new passwords do not match.", "danger");
			return;
		}

		try {
			if (!PasswordValidator.validatePassword(currentPassword, user.getPassword())) {
				showProfile(req, resp, user, "The current password is incorrect.", "danger");
				return;
			}
			String encodedPassword = PasswordEncoder.encode(newPassword);
			if (!userDAO.updatePassword(user.getId(), encodedPassword)) {
				showProfile(req, resp, user, "Could not change your password. Please try again.", "danger");
				return;
			}

			user.setPassword(encodedPassword);
			req.getSession(false).setAttribute("user", user);
			showProfile(req, resp, user, "Password changed.", "success");
		} catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
			throw new ServletException("Unable to validate or encode the password.", e);
		}
	}

	private void showProfile(HttpServletRequest req, HttpServletResponse resp, User user, String message,
			String messageType) throws ServletException, IOException {
		req.setAttribute("profileUser", user);
		req.setAttribute("message", message);
		req.setAttribute("messageType", messageType);
		RequestDispatcher dispatcher = req.getRequestDispatcher("/template/user/profile.jsp");
		dispatcher.forward(req, resp);
	}
}
