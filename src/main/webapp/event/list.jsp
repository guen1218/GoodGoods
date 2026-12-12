<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>이벤트 · 기획전 - GoodGoods</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
				<div>
					<div class="fw-bold small" style="color:#f43f5e;">SPECIAL EVENTS</div>
					<h2 class="h3 gg-section-title mb-1">이벤트 &amp; 기획전</h2>
					<p class="text-secondary small mb-0">GoodGoods에서 진행 중인 특별한 혜택과 인기 굿즈 기획전을 만나보세요.</p>
				</div>

				<div class="d-flex gap-2">
					<a href="${pageContext.request.contextPath}/event/list.do?status=ACTIVE"
					   class="btn btn-sm rounded-pill px-3 ${statusFilter eq 'ACTIVE' ? 'btn-gg-primary' : 'btn-light border text-secondary fw-semibold'}">
						진행 중인 이벤트
					</a>
					<a href="${pageContext.request.contextPath}/event/list.do?status=ENDED"
					   class="btn btn-sm rounded-pill px-3 ${statusFilter eq 'ENDED' ? 'btn-gg-primary' : 'btn-light border text-secondary fw-semibold'}">
						종료된 이벤트
					</a>
					<a href="${pageContext.request.contextPath}/event/list.do?status=ALL"
					   class="btn btn-sm rounded-pill px-3 ${statusFilter eq 'ALL' ? 'btn-gg-primary' : 'btn-light border text-secondary fw-semibold'}">
						전체 보기
					</a>
				</div>
			</div>

			<c:choose>
				<c:when test="${not empty eventList}">
					<div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-4">
						<c:forEach var="ev" items="${eventList}">
							<div class="col">
								<a href="${pageContext.request.contextPath}/event/detail.do?eventId=${ev.eventId}"
								   class="gg-event-card text-decoration-none ${ev.status eq 'ENDED' ? 'opacity-75' : ''}">
									<div class="gg-event-thumb">
										<c:choose>
											<c:when test="${not empty ev.bannerImage}">
												<img src="${pageContext.request.contextPath}${ev.bannerImage}" alt="<c:out value='${ev.title}' />" />
											</c:when>
											<c:otherwise>
												<div class="w-100 h-100 d-flex flex-column align-items-center justify-content-center text-primary">
													<i class="bi bi-gift fs-1 mb-1"></i>
													<span class="small fw-bold">GOODGOODS EVENT</span>
												</div>
											</c:otherwise>
										</c:choose>
										<c:if test="${ev.status eq 'ENDED'}">
											<div class="gg-soldout-overlay">
												<span class="badge rounded-pill text-bg-dark px-3 py-2">종료된 이벤트</span>
											</div>
										</c:if>
									</div>

									<div class="p-4 d-flex flex-column flex-grow-1">
										<div class="d-flex justify-content-between align-items-center gap-2 mb-2">
											<div class="d-flex flex-wrap gap-1">
												<span class="gg-badge-coral"><c:out value="${ev.badgeText}" /></span>
												<c:if test="${not empty ev.mainTagName}">
													<span class="gg-badge-main">#<c:out value="${ev.mainTagName}" /></span>
												</c:if>
											</div>
											<span class="badge rounded-pill ${ev.status eq 'ACTIVE' ? 'text-bg-primary' : 'text-bg-secondary'}">
												${ev.status eq 'ACTIVE' ? '진행중' : '종료'}
											</span>
										</div>

										<h3 class="h5 fw-bolder text-dark mb-2" style="line-height:1.4;">
											<c:out value="${ev.title}" />
										</h3>
										<p class="text-secondary small mb-3 flex-grow-1" style="line-height:1.6;">
											<c:out value="${ev.subtitle}" />
										</p>

										<div class="pt-3 border-top d-flex justify-content-between align-items-center text-secondary small">
											<span><i class="bi bi-calendar-event me-1"></i><c:out value="${ev.periodText}" /></span>
											<span class="fw-bold text-primary">자세히 보기 <i class="bi bi-arrow-right"></i></span>
										</div>
									</div>
								</a>
							</div>
						</c:forEach>
					</div>
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-calendar2-heart fs-1 text-primary opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">해당하는 이벤트가 아직 없어요</h5>
						<p class="text-secondary small mb-3">곧 새로운 혜택과 설레는 굿즈 기획전으로 찾아올게요!</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-primary btn-sm rounded-pill px-4">전체 굿즈 구경하기</a>
					</div>
				</c:otherwise>
			</c:choose>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
