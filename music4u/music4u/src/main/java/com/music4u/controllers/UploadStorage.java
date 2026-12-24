package com.music4u.controllers;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.Part;

final class UploadStorage {

	private UploadStorage() {
	}

	static String save(Part part, ServletContext context, String webDirectory)
			throws IOException, ServletException {
		String extension = switch (part.getContentType()) {
			case "image/jpeg", "image/jpg" -> ".jpg";
			case "image/png" -> ".png";
			case "audio/mpeg" -> ".mp3";
			default -> throw new ServletException("Unsupported uploaded file type.");
		};
		String realDirectory = context.getRealPath(webDirectory);
		if (realDirectory == null) {
			throw new ServletException("Upload directory is not available.");
		}

		Path directory = Paths.get(realDirectory).toAbsolutePath().normalize();
		Files.createDirectories(directory);
		String fileName = UUID.randomUUID() + extension;
		Path destination = directory.resolve(fileName);
		try (InputStream input = part.getInputStream()) {
			Files.copy(input, destination);
		}
		return fileName;
	}
}
