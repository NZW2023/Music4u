<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png?v=20261219">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="stylesheet" href="${pageContext.request.contextPath}/template/views/player.css?v=20261218-19">
	<title><c:out value="${song.name}"/> | MUSIC4U</title>
	<style id="page-styles">
		* { box-sizing: border-box; }
		body {
			margin: 0;
			min-height: 100vh;
			background: #121614;
			color: #fff;
			font-family: Arial, sans-serif;
		}
		.lyrics-page {
			min-height: 100vh;
			padding: 24px;
			background:
				linear-gradient(90deg, rgba(18, 22, 20, .98) 0%, rgba(18, 22, 20, .9) 50%, rgba(18, 22, 20, .35) 100%),
				url("${pageContext.request.contextPath}/template/views/rightSide/guiter.png?v=20261215-4") right 8% top 74px / min(42vw, 430px) auto no-repeat;
		}
		.lyrics-header {
			display: flex;
			align-items: center;
			justify-content: space-between;
			max-width: 1100px;
			margin: 0 auto 34px;
		}
		.lyrics-header a { color: #fff; text-decoration: none; }
		.lyrics-header a:hover { color: #1ed760; }
		.lyrics-header strong { font-size: 20px; }
		.lyrics-content { max-width: 1100px; margin: 0 auto; }
		.song-details {
			position: relative;
			display: flex;
			align-items: end;
			gap: 24px;
			min-height: 230px;
			padding: 24px;
			border-radius: 14px;
			background: linear-gradient(135deg, rgba(54, 75, 64, .88), rgba(22, 27, 24, .76));
		}
		.song-details img {
			width: 180px;
			height: 180px;
			border-radius: 10px;
			object-fit: cover;
			box-shadow: 0 8px 24px rgba(0, 0, 0, .45);
		}
		.song-details h1 { margin: 8px 0; font-size: clamp(32px, 6vw, 58px); }
		.song-details p { margin: 0; color: #c3cbc6; font-size: 17px; }
		.song-actions-menu { position: absolute; top: 10px; right: 10px; z-index: 3; }
		.song-actions-menu summary {
			display: grid; width: 36px; height: 36px; place-items: center;
			border-radius: 50%; background: #252a28; color: #fff;
			font-size: 24px; line-height: 1; list-style: none; cursor: pointer;
		}
		.song-actions-menu summary::-webkit-details-marker { display: none; }
		.song-menu-options {
			position: absolute; top: 40px; right: 0; display: grid; gap: 4px;
			min-width: 175px; padding: 6px; border: 1px solid #444;
			border-radius: 8px; background: #202422; box-shadow: 0 8px 20px rgba(0,0,0,.45);
		}
		.song-menu-options button {
			padding: 9px 10px; border: 0; border-radius: 5px;
			background: transparent; color: #fff; text-align: left; cursor: pointer;
		}
		.song-menu-options button:hover { background: #39413d; }
		#song-share-dialog {
			width: min(440px, calc(100vw - 32px)); border: 1px solid #46514a;
			border-radius: 12px; background: #171b19; color: #fff;
		}
		#song-share-dialog::backdrop { background: rgba(0,0,0,.7); }
		#song-share-dialog label { display: block; margin: 14px 0 6px; }
		#song-share-dialog select { width: 100%; padding: 10px; background: #252a28; color: #fff; }
		#song-share-dialog button { margin: 14px 8px 0 0; padding: 9px 14px; border: 0; border-radius: 7px; cursor: pointer; }
		#song-share-dialog [type="submit"] { background: #1db954; color: #111; font-weight: 700; }
		#song-share-feedback { position: fixed; right: 20px; bottom: 20px; z-index: 1000; color: #fff; }
		.lyrics-section, .lyrics-editor {
			box-sizing: border-box;
			width: 100%;
			max-width: 760px;
			margin-top: 30px;
			padding: 22px;
			border: 1px solid rgba(255, 255, 255, .1);
			border-radius: 12px;
			background: rgba(15, 18, 16, .88);
		}
		.lyrics-section h2 { margin: 0 0 14px; }
		.lyrics-editor-toggle {
			display: flex;
			align-items: center;
			justify-content: space-between;
			gap: 12px;
			cursor: pointer;
			font-size: 22px;
			font-weight: 700;
			list-style: none;
		}
		.lyrics-editor-toggle::-webkit-details-marker { display: none; }
		.lyrics-editor-toggle::after {
			content: "+";
			font-size: 28px;
			line-height: 1;
		}
		.lyrics-editor-details[open] > .lyrics-editor-toggle::after { content: "-"; }
		.lyrics-editor-content { margin-top: 18px; }
		.lyrics-lines {
			display: grid;
			grid-template-columns: minmax(0, 1fr);
			width: 100%;
			box-sizing: border-box;
			direction: ltr;
			gap: 10px;
			margin: 0;
			padding: 0 0 0 0;
			list-style: none;
			white-space: normal;
			text-align: left !important;
			max-height: 60vh;
			overflow-y: auto;
			scroll-behavior: smooth;
		}
		.lyrics-line {
			width: 100%;
			box-sizing: border-box;
			margin: 0;
			padding: 7px 10px;
			border-left: 3px solid transparent;
			color: #b7c0ba;
			font-size: clamp(16px, 2.4vw, 20px);
			text-align: left !important;
			direction: ltr;
			white-space: normal;
			cursor: pointer;
			transition: color .2s, background .2s;
		}
		.lyrics-line.is-active {
			border-left-color: #1ed760;
			border-radius: 4px;
			background: rgba(30, 215, 96, .12);
			color: #fff;
		}
		.lyrics-text {
			color: #e4e9e6;
			font-size: clamp(16px, 2.4vw, 20px);
			line-height: 1.8;
			overflow-wrap: anywhere;
			white-space: pre-wrap;
		}
		.lyrics-editor label { display: block; margin-bottom: 8px; font-weight: 700; }
		.lyrics-editor textarea {
			width: 100%;
			min-height: 240px;
			padding: 12px;
			border: 1px solid #536159;
			border-radius: 8px;
			background: #1b211e;
			color: #fff;
			font: 14px/1.6 Consolas, monospace;
			resize: vertical;
		}
		.lyrics-editor button {
			margin-top: 12px;
			padding: 10px 18px;
			border: 0;
			border-radius: 20px;
			background: #1ed760;
			color: #101510;
			font-weight: 700;
			cursor: pointer;
		}
		.lyrics-timing-controls {
			margin: 14px 0;
			padding: 14px;
			border-radius: 8px;
			background: #1b211e;
		}
		.lyrics-timing-actions {
			display: flex;
			flex-wrap: wrap;
			align-items: center;
			gap: 8px;
		}
		.lyrics-timing-actions button {
			margin-top: 0;
		}
		.lyrics-timing-actions button:disabled {
			cursor: not-allowed;
			opacity: .55;
		}
		.lyrics-timing-position {
			font-family: Consolas, monospace;
			font-variant-numeric: tabular-nums;
		}
		.lyrics-help, .lyrics-message { color: #b7c0ba; }
		.lyrics-error { color: #ff8d8d; }
		.lyrics-saved { color: #1ed760; }
		@media (max-width: 600px) {
			.lyrics-page { padding: 16px 12px 100px; background-size: 70vw auto; background-position: right 10px top 74px; }
			.song-details { align-items: center; gap: 14px; min-height: 0; padding: 16px; }
			.song-details img { width: 112px; height: 112px; }
			.song-details p { font-size: 14px; }
			.lyrics-section, .lyrics-editor { padding: 16px; }
		}
	</style>
</head>
<body>
	<div class="lyrics-page">
		<header class="lyrics-header">
			<a href="${pageContext.request.contextPath}/home">‹ Home</a>
			<strong>MUSIC4U</strong>
		</header>
		<main class="lyrics-content">
			<c:url var="albumImageUrl" value="/template/album/album_img/${song.albumImage}" />
			<c:url var="timingSongUrl" value="/template/song/songFiles/${song.path}" />
			<section class="song-details">
				<img src="<c:out value='${albumImageUrl}'/>" alt="<c:out value='${song.albumName}'/>">
				<div>
					<div>Song details</div>
					<h1><c:out value="${song.name}"/></h1>
					<p><c:out value="${song.artistName}"/> · <c:out value="${song.albumName}"/></p>
				</div>
				<details class="song-actions-menu">
					<summary aria-label="Song options">&#8942;</summary>
					<div class="song-menu-options">
						<button type="button" data-copy-url="${pageContext.request.contextPath}/lyrics?song_id=${song.id}">Copy link</button>
						<c:if test="${sessionScope.user.role eq 'user'}">
							<button type="button" data-send-song-id="${song.id}" data-send-song-title="<c:out value='${song.name}'/>">Send in Music4U</button>
						</c:if>
					</div>
				</details>
			</section>
			<div id="lyrics-song-context"
				data-song-id="${song.id}"
				data-song-title="<c:out value='${song.name}'/>"
				data-song-src="<c:out value='${timingSongUrl}'/>"
				data-song-album-id="${song.albumId}"
				hidden></div>

			<section class="lyrics-section">
				<h2>Lyrics</h2>
				<c:choose>
					<c:when test="${not empty lyricLines}">
						<%-- Step 3: Timestamped rows let the player highlight and scroll in sync. --%>
						<ol class="lyrics-lines" id="synced-lyrics">
							<c:forEach var="line" items="${lyricLines}">
								<li class="lyrics-line" data-time-ms="${line.startTimeMs}"><c:out value="${line.text}"/></li>
							</c:forEach>
						</ol>
					</c:when>
					<c:when test="${not empty legacyLyricsText}">
						<div class="lyrics-text" id="song-lyrics"><c:out value="${legacyLyricsText}"/></div>
					</c:when>
					<c:otherwise>
						<p class="lyrics-message">Lyrics have not been added yet.</p>
					</c:otherwise>
				</c:choose>
			</section>

			<c:if test="${canEditLyrics}">
				<section class="lyrics-editor">
					<c:if test="${lyricsSaved}">
						<p class="lyrics-saved">Lyrics saved.</p>
					</c:if>
					<p id="lyrics-save-status" class="lyrics-error" aria-live="polite"><c:out value="${lyricsError}"/></p>
					<details class="lyrics-editor-details">
						<summary class="lyrics-editor-toggle">Add or edit lyrics</summary>
						<div class="lyrics-editor-content">
						<form action="${pageContext.request.contextPath}/lyrics?song_id=${song.id}" method="post">
						<input type="hidden" name="song_id" value="${song.id}">
						<label for="lyrics-input">Lyrics (one lyric line per row)</label>
						<textarea id="lyrics-input" name="lyrics" maxlength="100000" spellcheck="false"><c:out value="${lyricsInput}"/></textarea>
						<div id="lyrics-timing-controls"
							class="lyrics-timing-controls"
							data-song-id="${song.id}"
							data-song-title="<c:out value='${song.name}'/>"
							data-song-src="<c:out value='${timingSongUrl}'/>"
							data-song-album-id="${song.albumId}">
							<div class="lyrics-timing-actions">
								<button id="lyrics-timing-play" type="button">Play song</button>
								<button id="lyrics-timing-restart" type="button">Restart from beginning</button>
								<button id="lyrics-mark-time" type="button" disabled>Mark current time</button>
								<span>Time: <output id="lyrics-timing-position" class="lyrics-timing-position">00:00.000</output></span>
							</div>
							<p id="lyrics-timing-status" class="lyrics-help" aria-live="polite"></p>
						</div>
						<p class="lyrics-help">Use MM:SS.mmm|lyrics for manual timestamps, or paste ASS/SSA subtitle rows. Seconds must be 00-59. Save an empty field to clear the lyrics.</p>
						<button id="lyrics-save-button" type="submit">Save lyrics</button>
						</form>
						</div>
					</details>
				</section>
			</c:if>
		</main>
	</div>

	<div id="mini-player" class="mini-player"
		data-play-history-url="${pageContext.request.contextPath}/home?mode=PLAY"
		data-lyrics-url="${pageContext.request.contextPath}/lyrics?song_id=" hidden>
		<audio id="mini-player-audio"></audio>
		<button id="mini-player-drag" class="mini-player-drag" type="button"
			aria-label="Move mini-player" title="Drag to move; arrow keys to move; Home to reset"></button>
		<a id="mini-player-track-link" class="mini-player-track-link" href="${pageContext.request.contextPath}/lyrics">
			<div class="mini-player-track">
				<div class="mini-player-label">Now playing</div>
				<div id="mini-player-title" class="mini-player-title" aria-live="polite"></div>
			</div>
		</a>
		<button id="mini-player-previous" class="mini-player-skip" type="button" aria-label="Previous song" disabled>&lt;</button>
		<button id="mini-player-toggle" class="mini-player-toggle" type="button" aria-label="Play"></button>
		<button id="mini-player-next" class="mini-player-skip" type="button" aria-label="Next song" disabled>&gt;</button>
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
		<button id="mini-player-close" class="mini-player-close" type="button" aria-label="Stop and close"></button>
	</div>
	<c:if test="${sessionScope.user.role eq 'user'}">
		<dialog id="song-share-dialog"
			data-recipients-url="${pageContext.request.contextPath}/messages?mode=RECIPIENTS"
			data-messages-url="${pageContext.request.contextPath}/messages"
			data-csrf-token="<c:out value='${csrfToken}'/>">
			<h2>Send song in MUSIC4U</h2>
			<p id="song-share-dialog-status" role="status">Choose a listener who mutually follows you.</p>
			<form id="song-share-form">
				<input type="hidden" name="song_id" id="song-share-song-id">
				<label for="song-share-recipient">Send to</label>
				<select name="recipient_id" id="song-share-recipient" required></select>
				<button type="submit" id="song-share-submit">Send song</button>
				<button type="button" data-close-share-dialog>Cancel</button>
			</form>
		</dialog>
	</c:if>
	<p id="song-share-feedback" role="status" aria-live="polite"></p>
	<script src="${pageContext.request.contextPath}/template/views/player.js?v=20261219-19"></script>
	<script src="${pageContext.request.contextPath}/template/views/share.js?v=20261219-3"></script>
</body>
</html>
