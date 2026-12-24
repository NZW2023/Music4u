<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png?v=20261219">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="${pageContext.request.contextPath}/template/views/player.css?v=20261218-19">
<title>Your Profile - MUSIC4U</title>
<style id="page-styles">
	* {
		box-sizing: border-box;
	}

	body {
		margin: 0;
		padding: 24px;
		background: #181818;
		color: #f5f5f5;
		font-family: Arial, sans-serif;
	}

	.profile-page {
		width: min(100%, 760px);
		margin: 0 auto;
	}

	.profile-header,
	.profile-card {
		padding: 24px;
		background: #242424;
		border-radius: 12px;
	}

	.profile-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 16px;
		margin-bottom: 20px;
	}

	.profile-header h1,
	.profile-card h2 {
		margin: 0;
	}

	.profile-header a,
	button {
		border: 0;
		border-radius: 6px;
		padding: 10px 14px;
		background: #1db954;
		color: #101010;
		font-weight: 700;
		text-decoration: none;
		cursor: pointer;
	}

	.profile-card {
		margin-bottom: 20px;
	}

	.profile-card h2 {
		margin-bottom: 18px;
		font-size: 20px;
	}

	.profile-photo,
	.profile-placeholder {
		display: grid;
		width: 112px;
		height: 112px;
		margin-bottom: 18px;
		border-radius: 50%;
		object-fit: cover;
		place-items: center;
		background: #3a3a3a;
		color: #fff;
		font-size: 34px;
	}

	label {
		display: block;
		margin: 14px 0 6px;
	}

	input {
		width: 100%;
		padding: 11px;
		border: 1px solid #555;
		border-radius: 6px;
		background: #161616;
		color: #fff;
	}

	input[readonly] {
		color: #bbb;
	}

	.profile-message {
		margin-bottom: 18px;
		padding: 12px;
		border-radius: 6px;
	}

	.profile-message.success {
		background: #153b24;
		color: #a9f0bd;
	}

	.profile-message.danger {
		background: #4a2020;
		color: #ffc0c0;
	}

	@media (max-width: 520px) {
		body {
			padding: 12px;
		}

		.profile-header,
		.profile-card {
			padding: 18px;
		}

		.profile-header {
			align-items: flex-start;
			flex-direction: column;
		}
	}
</style>
</head>
<body>
	<main class="profile-page">
		<header class="profile-header">
			<h1>Your Profile</h1>
			<div>
				<a href="${pageContext.request.contextPath}/home">Home</a>
				<c:choose>
					<c:when test="${profileUser.role eq 'admin'}">
						<a href="${pageContext.request.contextPath}/admin">Admin</a>
					</c:when>
					<c:when test="${profileUser.role eq 'artist'}">
						<a href="${pageContext.request.contextPath}/artist?mode=STUDIO">Artist Studio</a>
					</c:when>
				</c:choose>
			</div>
		</header>

		<c:if test="${not empty message}">
			<div class="profile-message ${messageType}" role="status"><c:out value="${message}"/></div>
		</c:if>

		<section class="profile-card">
			<h2>Profile information</h2>
			<form action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data">
				<input type="hidden" name="mode" value="SAVE_PROFILE">
				<c:choose>
					<c:when test="${not empty profileUser.profileImage}">
						<img class="profile-photo" id="profile-preview"
							src="${pageContext.request.contextPath}/template/user/profile-images/${profileUser.profileImage}"
							alt="Profile photo">
					</c:when>
					<c:otherwise>
						<div class="profile-placeholder" id="profile-placeholder" aria-label="No profile photo">P</div>
						<img class="profile-photo" id="profile-preview" alt="Profile photo" hidden>
					</c:otherwise>
				</c:choose>

				<label for="name">Name</label>
				<input id="name" name="name" type="text" maxlength="255" required
					value="<c:out value='${empty profileName ? profileUser.name : profileName}'/>">

				<label for="email">Email</label>
				<input id="email" type="email" readonly value="<c:out value='${profileUser.email}'/>">

				<label for="role">Role</label>
				<input id="role" type="text" readonly value="<c:out value='${profileUser.role}'/>">

				<label for="profile-image">Profile photo (JPG or PNG, up to 5 MB)</label>
				<input id="profile-image" name="profile_image" type="file" accept="image/jpeg,image/png">
				<button type="submit">Save profile</button>
			</form>
		</section>

		<section class="profile-card">
			<h2>Change password</h2>
			<form action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data">
				<input type="hidden" name="mode" value="CHANGE_PASSWORD">
				<label for="current-password">Current password</label>
				<input id="current-password" name="current_password" type="password" autocomplete="current-password" required>

				<label for="new-password">New password (8 to 128 characters)</label>
				<input id="new-password" name="new_password" type="password" minlength="8" maxlength="128"
					autocomplete="new-password" required>

				<label for="confirm-password">Confirm new password</label>
				<input id="confirm-password" name="confirm_password" type="password" minlength="8" maxlength="128"
					autocomplete="new-password" required>

				<button type="submit">Change password</button>
			</form>
		</section>
	</main>
	<div id="mini-player" class="mini-player"
		data-play-history-url="${pageContext.request.contextPath}/home?mode=PLAY"
		data-lyrics-url="${pageContext.request.contextPath}/lyrics?song_id=" hidden>
		<audio id="mini-player-audio"></audio>
		<button id="mini-player-drag" class="mini-player-drag" type="button"
			aria-label="Move mini-player" title="Drag to move; arrow keys to move; Home to reset"></button>
		<a id="mini-player-track-link" class="mini-player-track-link"
			href="${pageContext.request.contextPath}/lyrics" aria-label="Open lyrics and song details">
			<div class="mini-player-track">
				<div class="mini-player-label">Now playing</div>
				<div id="mini-player-title" class="mini-player-title" aria-live="polite"></div>
			</div>
		</a>
		<button id="mini-player-previous" class="mini-player-skip" type="button"
			aria-label="Previous song" disabled>&lt;</button>
		<button id="mini-player-toggle" class="mini-player-toggle" type="button"
			aria-label="Play"></button>
		<button id="mini-player-next" class="mini-player-skip" type="button"
			aria-label="Next song" disabled>&gt;</button>
		<div class="mini-player-progress" aria-label="Playback position">
			<button id="mini-player-rewind" class="mini-player-seek-button" type="button" aria-label="Back 10 seconds" title="Back 10 seconds">-10</button>
			<input id="mini-player-seek" class="mini-player-seek-slider" type="range"
				min="0" max="0" step="0.1" value="0" aria-label="Seek">
			<button id="mini-player-forward" class="mini-player-seek-button" type="button" aria-label="Forward 10 seconds" title="Forward 10 seconds">+10</button>
			<output class="mini-player-time"><span id="mini-player-current">0:00</span> / <span id="mini-player-duration">0:00</span></output>
		</div>
		<div class="mini-player-volume">
			<button id="mini-player-mute" class="mini-player-mute" type="button"
				aria-label="Mute" title="Mute"></button>
			<input id="mini-player-volume" class="mini-player-volume-slider" type="range"
				min="0" max="1" step="0.01" value="1" aria-label="Volume">
		</div>
		<button id="mini-player-close" class="mini-player-close" type="button"
			aria-label="Stop and close"></button>
	</div>
	<script src="${pageContext.request.contextPath}/template/views/player.js?v=20261218-17"></script>
</body>
</html>
