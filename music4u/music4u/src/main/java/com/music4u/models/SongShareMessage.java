package com.music4u.models;

public class SongShareMessage {
	private final long id;
	private final String senderName;
	private final long songId;
	private final String songName;
	private final String artistName;
	private final String createdAt;

	public SongShareMessage(long id, String senderName, long songId, String songName,
			String artistName, String createdAt) {
		this.id = id;
		this.senderName = senderName;
		this.songId = songId;
		this.songName = songName;
		this.artistName = artistName;
		this.createdAt = createdAt;
	}

	public long getId() {
		return id;
	}

	public String getSenderName() {
		return senderName;
	}

	public long getSongId() {
		return songId;
	}

	public String getSongName() {
		return songName;
	}

	public String getArtistName() {
		return artistName;
	}

	public String getCreatedAt() {
		return createdAt;
	}
}
