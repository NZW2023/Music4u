<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png?v=20261219">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link
	href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css"
	rel="stylesheet">
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/template/views/player.css?v=20261218-19">
<!-- Font Awesome for icons -->
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

<title>MUSIC4U</title>
<style id="page-styles">
body {
	font-family: 'Helvetica Neue', sans-serif;
	margin: 0;
	display: flex;
	background-color: #121212;
	color: #FFF;
}

::-webkit-scrollbar {
	width: 2px; /* Width of the scrollbar */
}

::-webkit-scrollbar-thumb {
	background-color: #4c5051; /* Color of the scrollbar thumb */
	height: 50px; /* Height of the scrollbar thumb */
	border-radius: 10px; /* Rounded corners for the thumb */
}

::-webkit-scrollbar-track {
	background-color: #272b2c; /* Color of the scrollbar track */
}

.navbar {
	background-color: #181818;
	overflow: hidden;
	position: fixed;
	top: 0;
	left: 0;
	width: 100%;
	z-index: 100;
	padding: 10px 50px;
	display: flex;
	justify-content: space-between;
	align-items: center;
}

.navbar-account {
	display: flex;
	align-items: center;
	gap: 16px;
}

.navbar-account .logout-form {
	margin: 0;
}

.navbar-account .logout-button {
	padding: 0;
	border: 0;
	background: none;
	color: inherit;
	font: inherit;
	cursor: pointer;
}

.navbar-profile {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	white-space: nowrap;
}

.navbar-profile img,
.navbar-profile-placeholder {
	width: 28px;
	height: 28px;
	border-radius: 50%;
	object-fit: cover;
}

.navbar-profile-placeholder {
	display: inline-grid;
	place-items: center;
	background: #3a3a3a;
	font-size: 12px;
}

.navbar a, .navbar input {
	color: white;
	text-decoration: none;
	font-size: 16px;
	margin-right: 20px;
}

a {
	color: white;
	text-decoration: none;
}

.navbar input[type="text"] {
	padding: 6px;
	margin-left: 16px;
	margin-right: 16px;
	border: none;
	font-size: 17px;
	width: 100%;
	max-width: 500px;
	border-radius: 25px;
	background-color: #333;
}

.navbar img {
	width: 25px;
	height: 25px;
}

.sidebar {
	height: 90%;
	/* Sidebar height minus the height of the navbar */
	width: 80px;
	position: fixed;
	z-index: 50;
	top: 58px;
	left: 0;
	background-color: #1f2424;
	overflow-x: hidden;
	transition: 0.6s;
	padding-top: 20px;
}

.sidebar.expanded {
	width: 290px;
}

.sidebar a {
	padding: 8px 8px 8px 20px;
	text-decoration: none;
	font-size: 18px;
	color: #818181;
	display: flex;
	align-items: center;
	transition: color 0.3s;
}

.sidebar a:hover {
	color: #f1f1f1;
}

.sidebar .toggle-btn {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	flex: 0 0 25px;
	width: 25px;
	height: 25px;
	cursor: pointer;
}

.sidebar .toggle-btn img {
	width: 25px;
	height: 25px;
	margin-left: 0;
	border-radius: 0;
	cursor: pointer;
}

.sidebar img {
	margin-left: 0px;
	width: 65px;
	height: 60px;
	border-radius: 50%;
}

.sidebar .sidebar-text {
	display: none;
	margin-left: 10px;
	white-space: nowrap;
}

.sidebar.expanded .sidebar-text {
	display: inline;
}

#page-content {
	flex: 1;
	margin-top: 80px;
	padding-bottom: 40px;
}

.sidebar.expanded ~ #page-content {
	margin-left: 300px;
}

.song-list {
	display: grid;
	grid-template-columns: repeat(4, 1fr);
	gap: 20px;
}

.song-entry {
	background-color: #333;
	padding: 15px;
	border-radius: 8px;
	display: flex;
	align-items: center;
	transition: background-color 0.3s;
}

.song-entry:hover {
	background-color: #444;
}

.song-entry img {
	width: 70px;
	height: 70px;
	border-radius: 8px;
	margin-right: 15px;
}

.song-entry .details {
	flex-grow: 1;
}

.song-entry .title {
	font-size: 16px;
	font-weight: bold;
}

.song-entry .artist {
	font-size: 14px;
	color: #b3b3b3;
}

.card-container {
	display: grid;
	grid-template-columns: repeat(5, 1fr);
	gap: 20px;
}

.card {
	background-color: #333;
	padding: 20px;
	border-radius: 12px;
	text-align: center;
	transition: background-color 0.3s;
}

.card:hover {
	background-color: #444;
}

.card img {
	width: 100%;
	height: 100%;
	border-radius: 12px;
}

.card h3 {
	font-size: 16px;
	color: #FFF;
	margin-top: 10px;
}

@media ( max-width : 768px) {
	.song-list {
		grid-template-columns: repeat(2, 1fr);
	}
	.card-container {
		grid-template-columns: repeat(2, 1fr);
	}
}

@media ( max-width : 576px) {
	.song-list, .card-container {
		grid-template-columns: 1fr;
	}
}

////////////
.player-container {
	background-color: #1e1e1e;
	border-radius: 10px;
	padding: 20px;
	diplay: block;
}

.song-list {
	display: block;
}

.song-list li {
	padding: 10px;
	cursor: pointer;
	border-bottom: 1px solid #333;
}

.song-list li:hover {
	background-color: #333;
}

.controls {
	display: flex;
	justify-content: center;
	align-items: center;
	margin-top: 20px;
}

.controls button {
	background-color: transparent;
	border: none;
	color: white;
	margin: 0 15px;
	font-size: 24px;
	size: 2px;
}

.controls button:hover {
	color: #1DB954;
}

.progress-container {
	margin-top: 10px;
}

.progress-bar-custom {
	background-color: #1DB954;
	height: 5px;
}

.song-title {
	font-size: 20px;
	font-weight: bold;
	text-align: center;
	margin-bottom: 15px;
}

.song-list li.active {
	background-color: #1DB954;
}

.footer {
	margin-left: 80%;
	width: 250px;
	margin-bottom: 1%;
}

.footer img {
	margin-top: 100px;
	width: 200px;
	height: 300x;
}

@media (max-width: 640px) {
	body {
		display: block;
		overflow-x: hidden;
	}

	.navbar {
		box-sizing: border-box;
		flex-wrap: wrap;
		gap: 8px;
		padding: 8px 12px;
	}

	.navbar > div:first-child {
		display: flex;
		align-items: center;
		gap: 10px;
	}

	.navbar > div:first-child a:nth-of-type(2),
	.navbar > div:first-child a:nth-of-type(3) {
		display: none;
	}

	.navbar > form {
		order: 3;
		flex: 1 0 100%;
		min-width: 0;
		margin: 0;
	}

	.navbar input[type="text"] {
		box-sizing: border-box;
		flex: 1;
		min-width: 0;
		max-width: none;
		margin: 0;
		font-size: 16px;
	}

	.navbar .btn {
		flex: 0 0 auto;
		padding: 6px 10px;
	}

	.navbar-account {
		gap: 10px;
		min-width: 0;
		margin-left: auto;
	}

	.navbar-account .navbar-email {
		overflow: hidden;
		max-width: 34vw;
		font-size: 12px;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.navbar-account a {
		margin: 0;
		font-size: 12px;
		white-space: nowrap;
	}

	.sidebar,
	.sidebar.expanded {
		box-sizing: border-box;
		top: 96px;
		left: 0;
		display: flex;
		width: 100%;
		height: 58px;
		gap: 6px;
		padding: 4px 8px;
		overflow-x: auto;
		overflow-y: hidden;
		overscroll-behavior-x: contain;
	}

	.sidebar a,
	.sidebar.expanded a {
		box-sizing: border-box;
		flex: 0 0 48px;
		justify-content: center;
		height: 48px;
		padding: 4px;
	}

	.sidebar img,
	.sidebar.expanded img {
		width: 40px;
		height: 40px;
		flex: 0 0 40px;
	}

	.sidebar.expanded {
		height: 82px;
	}

	.sidebar.expanded a {
		height: 72px;
		flex: 0 0 auto;
		min-width: 72px;
		padding: 4px 8px;
		flex-direction: column;
		gap: 2px;
		font-size: 11px;
	}

	.sidebar.expanded img {
		width: 38px;
		height: 38px;
		flex-basis: 38px;
	}

	.sidebar .toggle-btn,
	.sidebar.expanded .toggle-btn {
		flex-basis: 25px;
		width: 25px;
		height: 25px;
	}

	.sidebar .toggle-btn img,
	.sidebar.expanded .toggle-btn img {
		width: 25px;
		height: 25px;
		flex-basis: 25px;
	}

	.sidebar.expanded .sidebar-text {
		display: block;
		max-width: none;
		margin: 0;
		overflow: visible;
		font-size: 10px;
		text-overflow: clip;
	}

	#page-content {
		box-sizing: border-box;
		width: 100%;
		max-width: none;
		margin: 158px 0 0;
		padding: 0 12px 96px;
	}

	.sidebar.expanded ~ #page-content {
		margin-top: 182px;
	}

	#page-content .row {
		margin: 0;
	}

	#page-content .col-md-8 {
		width: 100%;
		padding: 0;
	}

	.song-list {
		display: block;
		margin-top: 0 !important;
		padding-left: 0;
	}
}
</style>
</head>
<body>
	<div class="navbar">
		<div>
			<a href="home" class="logo">MUSIC 4 U</a> <a href="home"><img
				src="${pageContext.request.contextPath}/template/views/icons/right-arrow.png"></a>
			<a href="home"><img
				src="${pageContext.request.contextPath}/template/views/icons/left-arrow.png"></a>
			<a href="home"><img
				src="${pageContext.request.contextPath}/template/views/icons/home2.png"></a>

		</div>
		<form action="home" class="d-flex" method="post">
			<input type="hidden" name="mode" value="SEARCH"> <input
				type="text" placeholder="Search..." name="query" value="<c:out value='${query}'/>">

			<button class="btn" type="submit">
				<img class="search"
					src="${pageContext.request.contextPath}/template/views/icons/search2.png">
			</button>
		</form>

		<div class="navbar-account">
			<c:choose>
				<c:when test="${sessionScope.user.role eq 'admin'}">
					<a href="admin">Admin</a>
				</c:when>
				<c:when test="${sessionScope.user.role eq 'artist'}">
					<a href="${pageContext.request.contextPath}/artist?mode=STUDIO">Artist Studio</a>
				</c:when>
				<c:when test="${sessionScope.user.role eq 'user'}">
					<a href="${pageContext.request.contextPath}/listeners">Find listeners</a>
					<a href="${pageContext.request.contextPath}/messages">Inbox</a>
				</c:when>
			</c:choose>
			<c:if test="${not empty sessionScope.user}">
				<a class="navbar-profile" href="${pageContext.request.contextPath}/profile">
					<c:choose>
						<c:when test="${not empty sessionScope.user.profileImage}">
							<img src="${pageContext.request.contextPath}/template/user/profile-images/${sessionScope.user.profileImage}" alt="Profile">
						</c:when>
						<c:otherwise>
							<span class="navbar-profile-placeholder" aria-hidden="true">P</span>
						</c:otherwise>
					</c:choose>
					<!-- <span>Profile</span> -->
				</a>
				<span class="navbar-email">${sessionScope.user.email}
					<c:if test="${sessionScope.user.role eq 'admin' }">(Admin)</c:if>
				</span>
				<form class="logout-form" action="${pageContext.request.contextPath}/login" method="post">
					<input type="hidden" name="mode" value="LOGOUT">
					<input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.music4uCsrfToken}'/>">
					<button class="logout-button" type="submit">Logout</button>
				</form>
			</c:if>
		</div>


	</div>

	<div id="mySidebar" class="sidebar">
		<a href="#" id="library-icon" onclick="toggleNav(); return false;"
			aria-controls="mySidebar" aria-expanded="false"> <span class="toggle-btn">
				<img src="${pageContext.request.contextPath}/template/views/icons/library1.png"
					alt="Your Library">
		</span>
		 <span class="sidebar-text">Your Library</span>
		</a>
		<c:forEach var="artist" items="${artists}">
			<a href="home?mode=ALBUM&artist_id=${artist.id }"> <img
				src="${pageContext.request.contextPath}/template/artist/artistImg/${artist.image}">
				<span class="sidebar-text">${artist.name}</span>
			</a>
		</c:forEach>
	</div>

	<div id="page-content" class="container mt-6">
		<div class="row justify-content-center">


			<div class="col-md-8 ">


				<ul class="song-list mt-4" id="song-list">
					<c:forEach var="song" items="${songs}">
						<c:url var="songUrl" value="/template/song/songFiles/${song.path}" />
						<li data-song-id="${song.id}"
							data-song-title="<c:out value='${song.name}'/>"
							data-song-album-id="${song.albumId}"
							data-song-src="<c:out value='${songUrl}'/>">
							<c:out value="${song.name}"/>
						</li>
					</c:forEach>
				</ul>





			</div>







		</div>

	</div>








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

	<!-- Bootstrap JS -->
	<script
		src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
	<script src="${pageContext.request.contextPath}/template/views/player.js?v=20261219-19"></script>

	<script>
    function toggleNav() {
        var sidebar = document.getElementById("mySidebar");
        if (!sidebar) {
            return;
        }
        var expanded = sidebar.classList.toggle("expanded");
        var trigger = document.getElementById("library-icon");
        if (trigger) {
            trigger.setAttribute("aria-expanded", expanded ? "true" : "false");
        }
    }
</script>
</body>
</html>
