<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/template/views/icons/Music4uLogo1.png">
	<title>Find listeners | MUSIC4U</title>
	<style>
		body { margin: 0; background: #121212; color: #fff; font: 16px Arial, sans-serif; }
		main { max-width: 760px; margin: 0 auto; padding: 28px 18px; }
		a { color: #1ed760; text-decoration: none; }
		.search { display: flex; gap: 10px; margin: 22px 0; }
		input { flex: 1; min-width: 0; padding: 12px; border: 1px solid #444; border-radius: 8px; background: #222; color: #fff; }
		button { padding: 10px 16px; border: 0; border-radius: 8px; background: #1ed760; color: #101510; font-weight: 700; cursor: pointer; }
		.listener { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 14px; border-bottom: 1px solid #333; }
		.identity { display: flex; align-items: center; gap: 12px; }
		.avatar { width: 44px; height: 44px; border-radius: 50%; object-fit: cover; background: #333; }
		.placeholder { display: grid; place-items: center; color: #1ed760; font-size: 20px; }
		@media(max-width: 480px) { .search { flex-direction: column; } .listener { align-items: flex-start; } }
	</style>
</head>
<body>
	<main>
		<a href="${pageContext.request.contextPath}/home">&larr; Home</a>
		<h1>Find listeners</h1>
		<p>Search by name, then follow or unfollow listener accounts.</p>
		<form class="search" action="${pageContext.request.contextPath}/listeners" method="get">
			<input name="q" value="<c:out value='${query}'/>" maxlength="255" placeholder="Search listener names" aria-label="Search listener names">
			<button type="submit">Search</button>
		</form>
		<c:choose>
			<c:when test="${not empty listeners}">
				<c:forEach var="listener" items="${listeners}">
					<div class="listener">
						<div class="identity">
							<c:choose>
								<c:when test="${not empty listener.profileImage}">
									<img class="avatar" src="${pageContext.request.contextPath}/template/user/profile-images/${listener.profileImage}" alt="">
								</c:when>
								<c:otherwise>
									<span class="avatar placeholder" aria-hidden="true">♫</span>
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
			</c:when>
			<c:otherwise>
				<p>No listeners found. Try a different name.</p>
			</c:otherwise>
		</c:choose>
	</main>
</body>
</html>
