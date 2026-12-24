package com.music4u.controllers;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import javax.sql.DataSource;

import com.music4u.dao.LyricsDAO;
import com.music4u.dao.SongDAO;
import com.music4u.models.Song;
import com.music4u.models.SongLyric;
import com.music4u.models.User;

import jakarta.annotation.Resource;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/lyrics")
public class LyricsController extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private static final Pattern TIMESTAMP_PATTERN = Pattern.compile("^(\\d+):(\\d{2})(?:\\.(\\d{1,3}))?$");
	private static final Pattern TIMESTAMP_ENTRY_PATTERN = Pattern.compile("^\\d+:[^|]*\\|");
	private static final Pattern ASS_TIMESTAMP_PATTERN =
			Pattern.compile("^([0-9]+):([0-9]{2}):([0-9]{2})(?:\\.([0-9]{1,3}))?$");
	private static final Pattern ASS_ENTRY_PATTERN =
			Pattern.compile("^\\d+:\\d{2}:\\d{2}(?:\\.\\d{1,3})?,");
	private static final int MAX_LYRICS_LENGTH = 100_000;
	private static final int MAX_LYRICS_LINES = 1_000;

	@Resource(name = "jdbc/music4u_site")
	private DataSource dataSource;

	private LyricsDAO lyricsDAO;
	private SongDAO songDAO;

	@Override
	public void init() {
		lyricsDAO = new LyricsDAO(dataSource);
		songDAO = new SongDAO(dataSource);
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Long songId = parseSongId(req, resp);
		if (songId == null) {
			return;
		}
		showSong(req, resp, songId, null, null);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (!canManageMusic(req)) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN);
			return;
		}

		Long songId = parseSongId(req, resp);
		if (songId == null) {
			return;
		}

		String lyricsText = req.getParameter("lyrics");
		if (lyricsText == null) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Lyrics text is required.");
			return;
		}
		lyricsText = lyricsText.replace("\r\n", "\n").replace("\r", "\n");
		if (lyricsText.length() > MAX_LYRICS_LENGTH) {
			showSong(req, resp, songId, lyricsText, "Lyrics cannot exceed " + MAX_LYRICS_LENGTH + " characters.");
			return;
		}

		// Step 1: Detect timestamped input and validate it before replacing saved lyrics.
		List<SongLyric> lines;
		String plainLyrics = null;
		try {
			if (containsTimestampEntry(lyricsText)) {
				lines = parseLyrics(lyricsText);
			} else if (containsAssEntry(lyricsText)) {
				lines = parseAssLyrics(lyricsText);
			} else {
				lines = List.of();
				if (countNonBlankLines(lyricsText) > MAX_LYRICS_LINES) {
					throw new IllegalArgumentException(
							"Lyrics cannot contain more than " + MAX_LYRICS_LINES + " lines.");
				}
				if (!lyricsText.isBlank()) {
					plainLyrics = lyricsText;
				}
			}
		} catch (IllegalArgumentException e) {
			showSong(req, resp, songId, lyricsText, e.getMessage());
			return;
		}

		try {
			if (songDAO.getSongByIdWithDetails(songId) == null) {
				resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found.");
				return;
			}
			lyricsDAO.replaceLyrics(songId, lines, plainLyrics);
			resp.sendRedirect(req.getContextPath() + "/lyrics?song_id=" + songId + "&saved=1");
		} catch (SQLException e) {
			log("Could not save lyrics for song " + songId + ".", e);
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
		}
	}

	private void showSong(HttpServletRequest req, HttpServletResponse resp, long songId,
			String lyricsInput, String error) throws ServletException, IOException {
		try {
			Song song = songDAO.getSongByIdWithDetails(songId);
			if (song == null) {
				resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Song not found.");
				return;
			}

			List<SongLyric> timedLines = lyricsDAO.getLyrics(songId);
			String legacyLyrics = timedLines.isEmpty() ? lyricsDAO.getPlainLyrics(songId) : null;
			String editorLyrics = lyricsInput;
			if (editorLyrics == null) {
				editorLyrics = timedLines.isEmpty() ? legacyLyrics : formatLyrics(timedLines);
			}
			req.setAttribute("song", song);
			req.setAttribute("lyricLines", timedLines);
			req.setAttribute("legacyLyricsText", legacyLyrics);
			req.setAttribute("lyricsInput", editorLyrics == null ? "" : editorLyrics);
			req.setAttribute("lyricsError", error);
			req.setAttribute("lyricsSaved", "1".equals(req.getParameter("saved")));
			req.setAttribute("canEditLyrics", canManageMusic(req));
			req.setAttribute("csrfToken", SessionToken.getOrCreate(req.getSession()));

			RequestDispatcher dispatcher = req.getRequestDispatcher("/template/views/lyrics.jsp");
			dispatcher.forward(req, resp);
		} catch (SQLException e) {
			log("Could not load lyrics for song " + songId + ".", e);
			resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
		}
	}

	private Long parseSongId(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		try {
			long songId = Long.parseLong(req.getParameter("song_id"));
			if (songId > 0) {
				return songId;
			}
		} catch (NumberFormatException e) {
			// Return a client error below for missing or invalid IDs.
		}
		resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid song_id is required.");
		return null;
	}

	private boolean canManageMusic(HttpServletRequest req) {
		Object sessionUser = req.getSession().getAttribute("user");
		if (!(sessionUser instanceof User user)) {
			return false;
		}
		// Both admins and artists can edit lyrics; regular listeners remain read-only.
		String role = user.getRole();
		return "admin".equalsIgnoreCase(role) || "artist".equalsIgnoreCase(role);
	}

	private List<SongLyric> parseLyrics(String lyricsText) {
		List<SongLyric> lines = new ArrayList<>();
		String[] inputLines = lyricsText.split("\\R");
		for (int index = 0; index < inputLines.length; index++) {
			String inputLine = inputLines[index].trim();
			if (inputLine.isEmpty()) {
				continue;
			}

			int separator = inputLine.indexOf('|');
			if (separator < 0 || separator == inputLine.length() - 1) {
				throw new IllegalArgumentException(
						"Line " + (index + 1) + " must use MM:SS.mmm|lyrics format.");
			}

			Matcher timestamp = TIMESTAMP_PATTERN.matcher(inputLine.substring(0, separator).trim());
			if (!timestamp.matches()) {
				throw new IllegalArgumentException("Line " + (index + 1) + " has an invalid timestamp.");
			}
			try {
				long minutes = Long.parseLong(timestamp.group(1));
				int seconds = Integer.parseInt(timestamp.group(2));
				if (seconds > 59) {
					throw new IllegalArgumentException(
							"Seconds must be between 00 and 59 on line " + (index + 1) + ".");
				}
				String fraction = timestamp.group(3);
				int milliseconds = fraction == null ? 0
						: Integer.parseInt((fraction + "00").substring(0, 3));
				long totalSeconds = Math.addExact(Math.multiplyExact(minutes, 60L), seconds);
				long startTimeMs = Math.addExact(Math.multiplyExact(totalSeconds, 1_000L), milliseconds);
				String text = inputLine.substring(separator + 1).trim();
				if (text.isEmpty()) {
					throw new IllegalArgumentException("Line " + (index + 1) + " cannot have empty lyrics.");
				}
				if (lines.size() >= MAX_LYRICS_LINES) {
					throw new IllegalArgumentException(
							"Lyrics cannot contain more than " + MAX_LYRICS_LINES + " lines.");
				}
				lines.add(new SongLyric(lines.size() + 1, startTimeMs, text));
			} catch (NumberFormatException | ArithmeticException e) {
				throw new IllegalArgumentException("Line " + (index + 1) + " has an invalid timestamp.", e);
			}
		}
		return lines;
	}

	private List<SongLyric> parseAssLyrics(String lyricsText) {
		List<SongLyric> lines = new ArrayList<>();
		String[] inputLines = lyricsText.split("\\R");

		for (int index = 0; index < inputLines.length; index++) {
			String inputLine = inputLines[index].trim();
			if (inputLine.isEmpty()) {
				continue;
			}

			String[] fields = inputLine.split(",", 9);
			if (fields.length < 9) {
				throw new IllegalArgumentException(
						"Line " + (index + 1) + " is not valid ASS/SSA subtitle format.");
			}

			long startTimeMs = parseAssTimestamp(fields[0].trim(), index + 1);
			long endTimeMs = parseAssTimestamp(fields[1].trim(), index + 1);
			if (endTimeMs < startTimeMs) {
				throw new IllegalArgumentException(
						"Line " + (index + 1) + " has an end time before its start time.");
			}

			String[] lyricLines = fields[8].replace("\\N", "\n").replace("\\n", "\n").split("\\R");
			long eventDuration = endTimeMs - startTimeMs;
			for (int lyricIndex = 0; lyricIndex < lyricLines.length; lyricIndex++) {
				String text = cleanAssText(lyricLines[lyricIndex].trim());
				if (text.isEmpty()) {
					continue;
				}
				if (lines.size() >= MAX_LYRICS_LINES) {
					throw new IllegalArgumentException(
							"Lyrics cannot contain more than " + MAX_LYRICS_LINES + " lines.");
				}

				long lineTimeMs = lyricLines.length == 1
						? startTimeMs
						: startTimeMs + (eventDuration * lyricIndex / lyricLines.length);
				lines.add(new SongLyric(lines.size() + 1, lineTimeMs, text));
			}
		}
		return lines;
	}

	private long parseAssTimestamp(String value, int lineNumber) {
		Matcher timestamp = ASS_TIMESTAMP_PATTERN.matcher(value);
		if (!timestamp.matches()) {
			throw new IllegalArgumentException(
					"Line " + lineNumber + " has an invalid ASS/SSA timestamp.");
		}
		try {
			long hours = Long.parseLong(timestamp.group(1));
			int minutes = Integer.parseInt(timestamp.group(2));
			int seconds = Integer.parseInt(timestamp.group(3));
			if (minutes > 59 || seconds > 59) {
				throw new IllegalArgumentException(
						"Minutes and seconds must be between 00 and 59 on line " + lineNumber + ".");
			}
			String fraction = timestamp.group(4);
			int milliseconds = fraction == null ? 0
					: Integer.parseInt((fraction + "00").substring(0, 3));
			long totalSeconds = Math.addExact(Math.multiplyExact(hours, 3600L),
					Math.addExact(Math.multiplyExact(minutes, 60L), seconds));
			return Math.addExact(Math.multiplyExact(totalSeconds, 1_000L), milliseconds);
		} catch (NumberFormatException | ArithmeticException e) {
			throw new IllegalArgumentException(
					"Line " + lineNumber + " has an invalid ASS/SSA timestamp.", e);
		}
	}

	private String cleanAssText(String text) {
		return text.replaceAll("\\{[^}]*\\}", "").replace("\\h", " ").trim();
	}

	private boolean containsTimestampEntry(String lyricsText) {
		for (String inputLine : lyricsText.split("\\R")) {
			if (TIMESTAMP_ENTRY_PATTERN.matcher(inputLine.trim()).find()) {
				return true;
			}
		}
		return false;
	}

	private boolean containsAssEntry(String lyricsText) {
		for (String inputLine : lyricsText.split("\\R")) {
			if (ASS_ENTRY_PATTERN.matcher(inputLine.trim()).find()) {
				return true;
			}
		}
		return false;
	}

	private int countNonBlankLines(String lyricsText) {
		int count = 0;
		for (String inputLine : lyricsText.split("\\R")) {
			if (!inputLine.isBlank()) {
				count++;
			}
		}
		return count;
	}

	private String formatLyrics(List<SongLyric> lines) {
		StringBuilder output = new StringBuilder();
		for (SongLyric line : lines) {
			long totalSeconds = line.getStartTimeMs() / 1_000;
			output.append(String.format(Locale.ROOT, "%02d:%02d.%03d|%s%n",
					totalSeconds / 60, totalSeconds % 60, line.getStartTimeMs() % 1_000, line.getText()));
		}
		return output.toString();
	}
}
