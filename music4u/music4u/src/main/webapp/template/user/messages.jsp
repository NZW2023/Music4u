<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png">
	<title>Inbox | MUSIC4U</title>
	<style>
		body { margin: 0; background: #121212; color: #fff; font: 16px Arial, sans-serif; }
		main { max-width: 760px; margin: 0 auto; padding: 28px 18px; }
		a { color: #1ed760; text-decoration: none; }
		.message { margin-top: 14px; padding: 16px; border: 1px solid #3b443f; border-radius: 10px; background: #1d211f; }
		.message p { margin: 0 0 8px; }
		.message time { color: #aab4ae; font-size: 13px; }
		.empty { color: #aab4ae; }
	</style>
</head>
<body>
	<main>
		<a href="${pageContext.request.contextPath}/home">&larr; Home</a>
		<h1>Inbox</h1>
		<c:choose>
			<c:when test="${not empty messages}">
				<c:forEach var="message" items="${messages}">
					<article class="message">
						<p><strong><c:out value="${message.senderName}"/></strong> shared a song with you.</p>
						<p>
							<a href="${pageContext.request.contextPath}/lyrics?song_id=${message.songId}">
								<c:out value="${message.songName}"/> · <c:out value="${message.artistName}"/>
							</a>
						</p>
						<time><c:out value="${message.createdAt}"/></time>
					</article>
				</c:forEach>
			</c:when>
			<c:otherwise>
				<p class="empty">No song shares yet.</p>
			</c:otherwise>
		</c:choose>
	</main>
</body>
</html>
