package com.music4u.models;

public class ListenerProfile {
	private final long id;
	private final String name;
	private final String profileImage;
	private final boolean following;

	public ListenerProfile(long id, String name, String profileImage, boolean following) {
		this.id = id;
		this.name = name;
		this.profileImage = profileImage;
		this.following = following;
	}

	public long getId() {
		return id;
	}

	public String getName() {
		return name;
	}

	public String getProfileImage() {
		return profileImage;
	}

	public boolean isFollowing() {
		return following;
	}
}
