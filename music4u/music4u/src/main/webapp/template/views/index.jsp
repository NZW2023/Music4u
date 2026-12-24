<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<%@ taglib uri="jakarta.tags.functions" prefix="fn"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png?v=20261219">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link
	href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css"
	rel="stylesheet">
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/template/views/player.css?v=20261218-19">

<title>MUSIC4U</title>
<style id="page-styles">
body {
	font-family: 'Helvetica Neue', sans-serif;
	margin: 0;
	display: flex;
	background-color: #333;
	color: #FFF;
	overflow-x: hidden; /* Prevent horizontal scrolling */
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
	gap: 12px;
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

.navbar input {

	background-color: #333;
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
	color:white;
}

.navbar img {
	width: 25px;
	height: 25px;
}

.sidebar {
	height:90%;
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
	cursor: pointer;
	width: 25px;
	height: 25px;
	margin-left: 0;
	border-radius: 0;
}

.sidebar img {
	margin-left:0px;
	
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

#main {
	flex: 1;
	margin-left: 60px;
	padding: 50px;
	margin-top: 20px;
	transition: margin-left 0.5s 0.3s ease-in-out;
	background-color: #333;
}
/*)Hello it is the separation css
/* Song List Section */
.song-list-section {
    background-color: #1f2424; /* Background color for the song list section */
    
}
/* Album List Section */
.album-list-section {
    background-color: #66706d; /* Background color for the album list section */
  
}


.sidebar.expanded ~ #main {
    margin-left: 320px; /* Adjust margin when sidebar is expanded */
}
@media (max-width: 768px) {
    #main {
        margin-left: 100px; /* Smaller margin for small screens */
    }

    .sidebar.expanded ~ #main {
        margin-left: 300px; /* Adjust margin for expanded sidebar on small screens */
    }
}
@media (max-width: 576px) {
    #main {
        margin-left: 80px; /* Even smaller margin for extra small screens */
    }

    .sidebar.expanded ~ #main {
        margin-left: 200px; /* Adjust for extra small screens */
    }
}


.song-list {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(min(100%, 280px), 1fr));
	gap: 10px;
}
       

.song-entry {
	box-sizing: border-box;
	min-width: 0;
	background-color: #444;
	border: 0;
	padding: 0 48px 0 0;
	border-radius: 8px;
	display: flex;
	align-items: center;
    transition: background-color 0.3s, width 0.3s ease-in-out, height 0.3s ease-in-out;
	width: 100%;
	height: 70px;
	margin-bottom: 5px; /* Reduce the margin between rows */
	color: inherit;
	font: inherit;
	text-align: left;
	cursor: pointer;
}

.song-entry:hover {
	background-color: #727878;
}

.song-card {
	position: relative;
	display: grid;
	grid-template-columns: minmax(0, 1fr);
	align-items: stretch;
	min-width: 0;
}

.song-card .song-entry {
	min-width: 0;
}

.song-actions-menu {
	position: absolute;
	top: 5px;
	right: 6px;
	z-index: 3;
}

.song-actions-menu summary {
	display: grid;
	width: 32px;
	height: 32px;
	place-items: center;
	border-radius: 50%;
	background: #252a28;
	color: #fff;
	font-size: 23px;
	line-height: 1;
	list-style: none;
	cursor: pointer;
}

.song-actions-menu summary::-webkit-details-marker { display: none; }
.song-actions-menu summary:hover { background: #39413d; }

.song-actions-menu .song-menu-options {
	position: absolute;
	top: 36px;
	right: 0;
	display: grid;
	gap: 4px;
	min-width: 170px;
	padding: 6px;
	border: 1px solid #444;
	border-radius: 8px;
	background: #202422;
	box-shadow: 0 8px 20px rgba(0, 0, 0, .45);
}

.song-menu-options button {
	padding: 9px 10px;
	border: 0;
	border-radius: 5px;
	background: transparent;
	color: #fff;
	text-align: left;
	cursor: pointer;
}

.song-menu-options button:hover { background: #39413d; }

.listener-search-results {
	display: grid;
	gap: 8px;
	max-width: 720px;
}

.listener-search-result {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 14px;
	padding: 12px 14px;
	border: 1px solid #444;
	border-radius: 9px;
	background: #252a28;
}

.listener-search-identity {
	display: flex;
	align-items: center;
	gap: 12px;
	min-width: 0;
}

.listener-search-identity img,
.listener-search-identity span {
	display: grid;
	width: 42px;
	height: 42px;
	flex: 0 0 42px;
	place-items: center;
	border-radius: 50%;
	background: #343b37;
	color: #1ed760;
	object-fit: cover;
}

.listener-search-result button {
	padding: 8px 14px;
	border: 0;
	border-radius: 18px;
	background: #1db954;
	color: #111;
	font-weight: 700;
	cursor: pointer;
}

#song-share-dialog {
	width: min(440px, calc(100vw - 32px));
	border: 1px solid #46514a;
	border-radius: 12px;
	background: #171b19;
	color: #fff;
}

#song-share-dialog::backdrop { background: rgba(0, 0, 0, .7); }
#song-share-dialog label { display: block; margin: 14px 0 6px; }
#song-share-dialog select { width: 100%; padding: 10px; background: #252a28; color: #fff; }
#song-share-dialog button { margin: 14px 8px 0 0; padding: 9px 14px; border: 0; border-radius: 7px; cursor: pointer; }
#song-share-dialog [type="submit"] { background: #1db954; color: #111; font-weight: 700; }
#song-share-feedback { position: fixed; right: 20px; bottom: 20px; z-index: 1000; color: #fff; }

@media (max-width: 576px) {
	.song-actions-menu .song-menu-options { min-width: 155px; }
}

.song-entry img {
	width: 70px;
	height: 70px;
	flex: 0 0 70px;
	border-radius: 8px;
	margin-right: 15px;
	margin-left: 0px;
}
/* Media query for small screens */
@media (max-width: 850px) {
    .song-list {
        grid-template-columns: repeat(2, 1fr); /* 2 columns on small screens */
    }
}
@media (max-width: 576px) {
    .song-list {
        grid-template-columns: 1fr; /* 1 column on extra small screens */
    }
}

.artist-profile {
	max-width: 1100px;
	margin: 0 auto;
}

.artist-profile-hero {
	display: flex;
	align-items: flex-end;
	gap: 28px;
	min-height: 270px;
	padding: 24px;
	border-radius: 12px;
	background: linear-gradient(135deg, #45564e, #252b29 80%);
}

.artist-profile-image {
	width: 220px;
	height: 220px;
	flex: 0 0 220px;
	border-radius: 12px;
	object-fit: cover;
	box-shadow: 0 8px 24px rgba(0, 0, 0, 0.4);
}

.artist-profile-eyebrow {
	margin-bottom: 6px;
	color: #d7e2dc;
	font-size: 14px;
	font-weight: 600;
}

.artist-profile-name {
	margin: 0;
	font-size: clamp(36px, 6vw, 72px);
	font-weight: 800;
	overflow-wrap: anywhere;
}

.artist-section {
	margin-top: 32px;
}

.artist-section-title {
	margin-bottom: 16px;
	font-size: 24px;
	font-weight: 700;
}

.artist-track-list {
	display: grid;
	gap: 4px;
	margin: 0;
	padding: 0;
	list-style: none;
}

.artist-track-list li {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
	padding: 12px 16px;
	border-radius: 8px;
	cursor: pointer;
}

.artist-track-list li:hover {
	background: #444;
}

.artist-track-name {
	font-weight: 600;
}

.artist-track-album {
	color: #b3b3b3;
	font-size: 14px;
	text-align: right;
}

.song-entry .details {
	min-width: 0;
	flex-grow: 1;
}

.song-entry .title {
	overflow: hidden;
	font-size: 16px;
	font-weight: bold;
	text-overflow: ellipsis;
	white-space: nowrap;
}

.song-entry .artist {
	overflow: hidden;
	font-size: 14px;
	color: #b3b3b3;
	text-overflow: ellipsis;
	white-space: nowrap;
}

.card-container {
	display: grid;
	grid-template-columns: repeat(5, 1fr);
	align-items: stretch;
	gap: 20px;
}

.album-card-link {
	display: flex;
	height: 100%;
	color: inherit;
	text-decoration: none;
}

.album-card-link:hover {
	color: inherit;
}

.card {
	box-sizing: border-box;
	width: 100%;
	height: 100%;
	min-height: 260px;
	display: flex;
	flex-direction: column;
	background-color: #4d5a56;
	padding: 20px;
	border-radius: 12px;
	text-align: center;
	transition: background-color 0.3s;
}

.card:hover {
	background-color: #a6b0ae;
}

.card img {
	width: 100%;
	height: 180px;
	flex: 0 0 180px;
	object-fit: cover;
	border-radius: 12px;
}

.card h3 {
	font-size: 16px;
	color: #FFF;
	margin-top: 10px;
}
/* Responsive behavior for song list */
@media (max-width: 576px) {
	.artist-profile-hero {
		align-items: center;
		gap: 16px;
		padding: 16px;
	}

	.artist-profile-image {
		width: 128px;
		height: 128px;
		flex-basis: 128px;
	}

	.artist-track-list li {
		padding: 10px 8px;
	}

	.artist-track-album {
		font-size: 12px;
	}
}

@media (max-width: 640px) {
	body {
		display: block;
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
		display: flex;
		align-items: center;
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

	#main,
	.sidebar.expanded ~ #main {
		box-sizing: border-box;
		width: 100%;
		margin: 158px 0 0;
		padding: 14px 12px 96px;
		transition: none;
	}

	.sidebar.expanded ~ #main {
		margin-top: 182px;
	}

	.song-list,
	.sidebar.expanded ~ #main .song-list {
		grid-template-columns: 1fr;
		gap: 8px;
	}

	.card-container,
	.sidebar.expanded ~ #main .card-container {
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 12px;
	}

	.card {
		min-width: 0;
		padding: 12px;
	}

	.card img {
		height: auto;
		aspect-ratio: 1;
		object-fit: cover;
	}

	.artist-profile {
		width: 100%;
	}

	.artist-profile-hero {
		min-height: 0;
		padding: 14px;
	}

	.artist-profile-name {
		font-size: clamp(26px, 8vw, 42px);
	}
}

@media (max-width: 380px) {
	.card-container,
	.sidebar.expanded ~ #main .card-container {
		grid-template-columns: 1fr;
	}
}

</style>
</head>
<body>
	<div class="navbar">
		<div>
			<a href="home" class="logo"><span style="bold">MUSIC4U</span></a> <a href="home"><img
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
				<a class="navbar-profile" href="${pageContext.request.contextPath}/profile"
					aria-label="Profile: ${sessionScope.user.name}">
					<c:choose>
						<c:when test="${not empty sessionScope.user.profileImage}">
							<img src="${pageContext.request.contextPath}/template/user/profile-images/${sessionScope.user.profileImage}" alt="Profile">
						</c:when>
						<c:otherwise>
							<span class="navbar-profile-placeholder" aria-hidden="true">P</span>
						</c:otherwise>
					</c:choose>
				</a>
				<span class="navbar-email"><c:out value="${fn:substringBefore(sessionScope.user.email, '@')}"/></span>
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
		</span> <span class="sidebar-text">Your Library</span>
		</a>
		<c:forEach var="artist" items="${artists}">
			<a href="home?mode=ALBUM&artist_id=${artist.id }"> <img
				src="${pageContext.request.contextPath}/template/artist/artistImg/${artist.image}">
				<span class="sidebar-text">${artist.name}</span>
			</a>
		</c:forEach>
	</div>

	<div id="main">
		<c:choose>
			<c:when test="${searchPerformed}">
				<div class="artist-profile">
					<h1>Search results for "<c:out value="${query}"/>"</h1>
					<c:if test="${empty searchArtists and empty searchAlbums and empty searchSongs and empty searchListeners}">
						<p>No artists, albums, or songs matched your search.</p>
					</c:if>

					<c:if test="${not empty searchArtists}">
						<section class="artist-section">
							<h2 class="artist-section-title">Artists</h2>
							<div class="card-container">
								<c:forEach var="artist" items="${searchArtists}">
									<a href="home?mode=ALBUM&amp;artist_id=${artist.id}" class="album-card-link">
										<div class="card">
											<img src="${pageContext.request.contextPath}/template/artist/artistImg/${artist.image}"
												alt="<c:out value='${artist.name}'/>">
											<h3><c:out value="${artist.name}"/></h3>
										</div>
									</a>
								</c:forEach>
							</div>
						</section>
					</c:if>

					<c:if test="${not empty searchListeners}">
						<section class="artist-section">
							<h2 class="artist-section-title">Listeners</h2>
							<div class="listener-search-results">
								<c:forEach var="listener" items="${searchListeners}">
									<div class="listener-search-result">
										<div class="listener-search-identity">
											<c:choose>
												<c:when test="${not empty listener.profileImage}">
													<img src="${pageContext.request.contextPath}/template/user/profile-images/${listener.profileImage}" alt="">
												</c:when>
												<c:otherwise>
													<span aria-hidden="true">♫</span>
												</c:otherwise>
											</c:choose>
											<strong><c:out value="${listener.name}"/></strong>
										</div>
										<form action="${pageContext.request.contextPath}/listeners" method="post">
											<input type="hidden" name="csrf_token" value="<c:out value='${csrfToken}'/>">
											<input type="hidden" name="user_id" value="${listener.id}">
											<input type="hidden" name="q" value="<c:out value='${query}'/>">
											<c:choose>
												<c:when test="${listener.following}">
													<button type="submit" name="action" value="UNFOLLOW">Unfollow</button>
												</c:when>
												<c:otherwise>
													<button type="submit" name="action" value="FOLLOW">Follow</button>
												</c:otherwise>
											</c:choose>
										</form>
									</div>
								</c:forEach>
							</div>
						</section>
					</c:if>

					<c:if test="${not empty searchAlbums}">
						<section class="artist-section">
							<h2 class="artist-section-title">Albums</h2>
							<div class="card-container">
								<c:forEach var="album" items="${searchAlbums}">
									<a href="home?mode=SONGLIST&amp;album_id=${album.id}" class="album-card-link">
										<div class="card">
											<img src="${pageContext.request.contextPath}/template/album/album_img/${album.image}"
												alt="<c:out value='${album.name}'/>">
											<h3><c:out value="${album.name}"/></h3>
											<p><c:out value="${album.artistName}"/></p>
										</div>
									</a>
								</c:forEach>
							</div>
						</section>
					</c:if>

					<c:if test="${not empty searchSongs}">
						<section class="artist-section">
							<h2 class="artist-section-title">Songs</h2>
							<div class="song-list">
								<c:forEach var="song" items="${searchSongs}">
									<c:url var="albumImageUrl" value="/template/album/album_img/${song.albumImage}" />
									<div class="song-card">
										<button type="button" class="song-entry" data-home-song-id="${song.id}">
											<img src="<c:out value='${albumImageUrl}'/>"
												alt="<c:out value='${song.albumName}'/>">
											<div class="details">
												<div class="title"><c:out value="${song.name}"/></div>
												<div class="artist"><c:out value="${song.artistName}"/> · <c:out value="${song.albumName}"/></div>
											</div>
										</button>
										<details class="song-actions-menu">
											<summary aria-label="Song options">&#8942;</summary>
											<div class="song-menu-options">
												<button type="button" data-copy-url="${pageContext.request.contextPath}/lyrics?song_id=${song.id}">Copy link</button>
												<c:if test="${sessionScope.user.role eq 'user'}">
													<button type="button" data-send-song-id="${song.id}" data-send-song-title="<c:out value='${song.name}'/>">Send in Music4U</button>
												</c:if>
											</div>
										</details>
									</div>
								</c:forEach>
							</div>
							<ul id="song-list" hidden>
								<c:forEach var="song" items="${searchSongs}">
									<c:url var="songUrl" value="/template/song/songFiles/${song.path}" />
									<li data-song-id="${song.id}"
										data-song-title="<c:out value='${song.name}'/>"
										data-song-album-id="${song.albumId}"
										data-song-src="<c:out value='${songUrl}'/>"></li>
								</c:forEach>
							</ul>
						</section>
					</c:if>
				</div>
			</c:when>
			<c:when test="${not empty selectedArtist}">
				<div class="artist-profile">
					<section class="artist-profile-hero">
						<img class="artist-profile-image"
							src="${pageContext.request.contextPath}/template/artist/artistImg/${selectedArtist.image}"
							alt="<c:out value='${selectedArtist.name}'/>">
						<div>
							<div class="artist-profile-eyebrow">Artist</div>
							<h1 class="artist-profile-name"><c:out value="${selectedArtist.name}"/></h1>
						</div>
					</section>

					<section class="artist-section">
						<h2 class="artist-section-title">Recently added tracks</h2>
						<c:choose>
							<c:when test="${not empty recentArtistSongs}">
								<ul class="artist-track-list" id="song-list">
									<c:forEach var="song" items="${recentArtistSongs}">
										<c:url var="songUrl" value="/template/song/songFiles/${song.path}" />
										<li data-song-id="${song.id}"
											data-song-title="<c:out value='${song.name}'/>"
											data-song-album-id="${song.albumId}"
											data-song-src="<c:out value='${songUrl}'/>">
											<span class="artist-track-name"><c:out value="${song.name}"/></span>
											<span class="artist-track-album"><c:out value="${song.albumName}"/></span>
										</li>
									</c:forEach>
								</ul>
							</c:when>
							<c:otherwise>
								<p>No songs are available for this artist yet.</p>
							</c:otherwise>
						</c:choose>
					</section>

					<section class="artist-section">
						<h2 class="artist-section-title">Albums</h2>
						<div class="card-container">
							<c:forEach var="album" items="${albums}">
								<a href="home?mode=SONGLIST&album_id=${album.id}" class="album-card-link">
									<div class="card">
										<img
											src="${pageContext.request.contextPath}/template/album/album_img/${album.image}"
											alt="Album Cover">
										<span class="mt-3" style="color: #3ea784"><c:out value="${album.name}"/></span>
										<p>
											<span style="color: white"><c:out value="${album.artistName}"/></span>
										</p>
									</div>
								</a>
							</c:forEach>
						</div>
					</section>
				</div>
			</c:when>
			<c:otherwise>
		    <div class="song-list-section">
		<c:if test="${sessionScope.user.role eq 'user'}">
			<section class="artist-section">
				<h2 class="artist-section-title">New releases · last 60 days</h2>
				<c:choose>
					<c:when test="${not empty newReleases}">
						<div class="song-list">
							<c:forEach var="song" items="${newReleases}">
								<c:url var="albumImageUrl" value="/template/album/album_img/${song.albumImage}" />
								<div class="song-card">
									<button type="button" class="song-entry" data-home-song-id="${song.id}">
										<img src="<c:out value='${albumImageUrl}'/>"
											alt="<c:out value='${song.albumName}'/>">
										<div class="details">
											<div class="title"><c:out value="${song.name}"/></div>
											<div class="artist"><c:out value="${song.artistName}"/> · <c:out value="${song.albumName}"/></div>
										</div>
									</button>
									<details class="song-actions-menu">
										<summary aria-label="Song options">&#8942;</summary>
										<div class="song-menu-options">
											<button type="button" data-copy-url="${pageContext.request.contextPath}/lyrics?song_id=${song.id}">Copy link</button>
											<c:if test="${sessionScope.user.role eq 'user'}">
												<button type="button" data-send-song-id="${song.id}" data-send-song-title="<c:out value='${song.name}'/>">Send in Music4U</button>
											</c:if>
										</div>
									</details>
								</div>
							</c:forEach>
						</div>
					</c:when>
					<c:otherwise>
						<p>No new releases in the last 60 days.</p>
					</c:otherwise>
				</c:choose>
			</section>
		</c:if>
		<h2 class="artist-section-title">Recently played</h2>
		<c:choose>
			<c:when test="${not empty recentSongs}">
				<div class="song-list">
					<c:forEach var="song" items="${recentSongs}">
						<c:url var="albumImageUrl" value="/template/album/album_img/${song.albumImage}" />
						<div class="song-card">
							<button type="button" class="song-entry mb-4" data-home-song-id="${song.id}">
								<img src="<c:out value='${albumImageUrl}'/>"
									alt="<c:out value='${song.albumName}'/>">
								<div class="details">
									<div class="title"><c:out value="${song.name}"/></div>
									<div class="artist"><c:out value="${song.artistName}"/></div>
								</div>
							</button>
							<details class="song-actions-menu">
								<summary aria-label="Song options">&#8942;</summary>
								<div class="song-menu-options">
									<button type="button" data-copy-url="${pageContext.request.contextPath}/lyrics?song_id=${song.id}">Copy link</button>
									<c:if test="${sessionScope.user.role eq 'user'}">
										<button type="button" data-send-song-id="${song.id}" data-send-song-title="<c:out value='${song.name}'/>">Send in Music4U</button>
									</c:if>
								</div>
							</details>
						</div>
					</c:forEach>
				</div>
			</c:when>
			<c:otherwise>
				<p>Play some songs and they will appear here.</p>
			</c:otherwise>
		</c:choose>
		<ul id="song-list" hidden>
			<c:forEach var="song" items="${songs}">
				<c:url var="songUrl" value="/template/song/songFiles/${song.path}" />
				<li data-song-id="${song.id}"
					data-song-title="<c:out value='${song.name}'/>"
					data-song-album-id="${song.albumId}"
					data-song-src="<c:out value='${songUrl}'/>"></li>
			</c:forEach>
		</ul>
		</div>
		
		<!-- Album list -->
	    <div class="album-list-section">
	
		<div class="card-container">
			<c:forEach var="album" items="${albums}">
				<a href="home?mode=SONGLIST&album_id=${album.id}" class="album-card-link">
					<div class="card">
						<img
							src="${pageContext.request.contextPath}/template/album/album_img/${album.image}"
							alt="Album Cover">
						<span class="mt-3" style="color: #3ea784">${album.name}</span>
						<p>
							<span style="color: white">${album.artistName}</span>
						</p>
					</div>
				</a>

			</c:forEach>

		</div>
</div>
			</c:otherwise>
		</c:choose>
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

	<script
		src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
	<script src="${pageContext.request.contextPath}/template/views/player.js?v=20261219-19"></script>
	<script src="${pageContext.request.contextPath}/template/views/share.js?v=20261219-3"></script>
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
   
    function toggleSidebar() {
        const sidebar = document.querySelector('.sidebar');
        const main = document.querySelector('#main');
        
        sidebar.classList.toggle('expanded'); // Toggle the 'expanded' class on the sidebar
        
        // Optional: adjust other elements or states when sidebar expands/collapses
    }
    </script>


</body>
</html>
