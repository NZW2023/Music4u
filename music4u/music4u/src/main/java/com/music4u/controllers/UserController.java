package com.music4u.controllers;

import java.io.IOException;

import javax.sql.DataSource;

import com.music4u.dao.UserDAO;
import com.music4u.dao.ArtistDAO;
import com.music4u.models.User;

import jakarta.annotation.Resource;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/user")
public class UserController extends HttpServlet {

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	@Resource(name="jdbc/music4u_site")
	private DataSource dataSource;
	
	private UserDAO userDAO;
	private ArtistDAO artistDAO;
	
	@Override
	public void init() throws ServletException {
		// TODO Auto-generated method stub
		userDAO = new UserDAO(dataSource);
		artistDAO = new ArtistDAO(dataSource);
	}

	public UserController() {
		super();
	}
	
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
      String mode = req.getParameter("mode");
		
		if(mode == null)
		{
			mode = "FORM";
		}
		
		switch(mode) {
		
		case "FORM":
			showRegisterForm(req, resp);
			break;
		case "REGISTER":
			register(req, resp);
			break;
			
		default:
			showRegisterForm(req, resp);
			break;
		}
	}
	
	
	private void register(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		String name = req.getParameter("name");
		String email = req.getParameter("email");
		String password = req.getParameter("password");
		String role = req.getParameter("role");

		// Public registration is intentionally limited to listener and artist accounts.
		// Keeping admin creation out of public signup prevents privilege escalation.
		if (!"user".equalsIgnoreCase(role) && !"artist".equalsIgnoreCase(role)) {
			role = "user";
		}
		role = role.toLowerCase(java.util.Locale.ROOT);
		
		User existedUser = userDAO.getUserByEmail(email);
		if(existedUser !=null) {
			req.setAttribute("username", name);
			req.setAttribute("email", email);
			req.setAttribute("password", password);
			req.setAttribute("selectedRole", role);
			req.setAttribute("emailAlreadyExists",true);
			showRegisterForm(req,resp);
			return;
		}
		
		
		User user = new User(name, email, password, role, true);
		boolean ok = userDAO.createUser(user);
		if (ok && "artist".equals(role)) {
			User createdUser = userDAO.getUserByEmail(email);
			if (createdUser != null && createdUser.getId() != null) {
				// An artist account gets an owned artist profile automatically.
				// Albums and songs under this profile can be managed from Artist Studio.
				artistDAO.createOwnedArtist(name, createdUser.getId());
			}
		}
		
		req.setAttribute("ok", ok);
		showRegisterForm(req, resp);
		
				
	}
	protected void showRegisterForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		RequestDispatcher dispatcher = req.getRequestDispatcher("template/user/register.jsp");
		dispatcher.forward(req,resp);
	}
	
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		doGet(req, resp);
	}

}
