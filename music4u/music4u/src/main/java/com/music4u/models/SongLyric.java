package com.music4u.models;

public class SongLyric {
	private final int lineNumber;
	private final long startTimeMs;
	private final String text;

	public SongLyric(int lineNumber, long startTimeMs, String text) {
		this.lineNumber = lineNumber;
		this.startTimeMs = startTimeMs;
		this.text = text;
	}

	public int getLineNumber() {
		return lineNumber;
	}

	public long getStartTimeMs() {
		return startTimeMs;
	}

	public String getText() {
		return text;
	}
}
