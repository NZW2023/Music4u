<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png?v=20261219">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<title>Artist Studio | MUSIC4U</title>
	<style>
		body { margin: 0; background: #121212; color: #fff; font-family: Arial, sans-serif; }
		.studio { max-width: 1100px; margin: 0 auto; padding: 24px; }
		.studio-header { display: flex; justify-content: space-between; align-items: center; gap: 16px; }
		.studio-actions { display: flex; flex-wrap: wrap; gap: 10px; }
		.studio-actions a { padding: 10px 16px; border-radius: 20px; background: #1db954; color: #101510; text-decoration: none; font-weight: 700; }
		.section { margin-top: 28px; }
		.cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(180px, 1fr)); align-items: stretch; gap: 16px; }
		.card { min-height: 220px; display: flex; flex-direction: column; padding: 12px; border-radius: 10px; background: #1e1e1e; }
		.card img { width: 100%; height: 150px; object-fit: cover; border-radius: 8px; }
		.card h3 { margin: 12px 0 6px; font-size: 16px; }
		.card-actions { display: flex; gap: 8px; margin-top: auto; }
		.card-actions a { color: #1db954; text-decoration: none; font-size: 14px; }
		table { width: 100%; border-collapse: collapse; background: #1e1e1e; }
		th, td { padding: 12px; border-bottom: 1px solid #333; text-align: left; }
		td a { color: #1db954; text-decoration: none; margin-right: 10px; }
		.empty { color: #b3b3b3; }
		@media (max-width: 600px) { .studio-header { align-items: flex-start; flex-direction: column; } .cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
	</style>
</head>
<body>
	<main class="studio">
		<header class="studio-header">
			<div>
				<a href="${pageContext.request.contextPath}/home" style="color:#1db954;text-decoration:none;">&lt; Home</a>
				<h1>Artist Studio: <c:out value="${ownedArtist.name}"/></h1>
			</div>
			<div class="studio-actions">
				<a href="${pageContext.request.contextPath}/album?mode=FORM&amp;artist_id=${ownedArtist.id}">Create Album</a>
				<a href="${pageContext.request.contextPath}/song?mode=FORM">Create Song</a>
			</div>
		</header>

		<section class="section">
			<h2>My Albums</h2>
			<c:choose>
				<c:when test="${not empty ownedAlbums}">
					<div class="cards">
						<c:forEach var="album" items="${ownedAlbums}">
							<article class="card">
								<img src="${pageContext.request.contextPath}/template/album/album_img/${album.image}" alt="<c:out value='${album.name}'/>">
								<h3><c:out value="${album.name}"/></h3>
								<div class="card-actions">
									<a href="${pageContext.request.contextPath}/album?mode=EDIT&amp;id=${album.id}">Edit</a>
									<a href="${pageContext.request.contextPath}/artist?mode=DELALBUM&amp;id=${album.id}" onclick="return confirm('Delete this album and its songs?');">Delete</a>
								</div>
							</article>
						</c:forEach>
					</div>
				</c:when>
				<c:otherwise>
					<p class="empty">No owned albums yet. Create one to start uploading songs.</p>
				</c:otherwise>
			</c:choose>
		</section>

		<section class="section">
			<h2>My Songs</h2>
			<c:choose>
				<c:when test="${not empty ownedSongs}">
					<table>
						<thead><tr><th>Song</th><th>Album</th><th>Actions</th></tr></thead>
						<tbody>
							<c:forEach var="song" items="${ownedSongs}">
								<tr>
									<td><c:out value="${song.name}"/></td>
									<td><c:out value="${song.albumName}"/></td>
									<td>
										<a href="${pageContext.request.contextPath}/song?mode=EDIT&amp;id=${song.id}">Edit</a>
										<a href="${pageContext.request.contextPath}/artist?mode=DELSONG&amp;id=${song.id}" onclick="return confirm('Delete this song?');">Delete</a>
										<a href="${pageContext.request.contextPath}/lyrics?song_id=${song.id}">Lyrics</a>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</c:when>
				<c:otherwise>
					<p class="empty">No owned songs yet.</p>
				</c:otherwise>
			</c:choose>
		</section>
	</main>
</body>
</html>
