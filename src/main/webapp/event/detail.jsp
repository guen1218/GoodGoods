<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><c:out value="${event.title}" /> - GoodGoods 이벤트</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="mb-3">
				<a href="${pageContext.request.contextPath}/event/list.do" class="text-secondary fw-semibold small text-decoration-none">
					<i class="bi bi-arrow-left me-1"></i>이벤트 목록으로 돌아가기
				</a>
			</div>

			<!-- 이벤트 상세 본문 카드 -->
			<div class="gg-card overflow-hidden mb-5">
				<c:if test="${not empty event.bannerImage}">
					<div style="width:100%; max-height:420px; overflow:hidden; background:linear-gradient(135deg, #eef2ff 0%, #fdf2f8 100%);">
						<img src="${pageContext.request.contextPath}${event.bannerImage}" alt="<c:out value='${event.title}' />"
							 style="width:100%; height:100%; max-height:420px; object-fit:cover;" />
					</div>
				</c:if>

				<div class="p-4 p-lg-5">
					<div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
						<div class="d-flex flex-wrap align-items-center gap-2">
							<span class="gg-badge-coral px-3 py-1" style="font-size:0.84rem;"><c:out value="${event.badgeText}" /></span>
							<span class="badge rounded-pill ${event.status eq 'ACTIVE' ? 'text-bg-primary' : 'text-bg-secondary'} px-3 py-1">
								${event.status eq 'ACTIVE' ? '진행 중인 이벤트' : '종료된 이벤트'}
							</span>
							<c:if test="${not empty event.mainTagName}">
								<span class="gg-badge-main px-3 py-1">#<c:out value="${event.mainTagName}" /> 기획전</span>
							</c:if>
						</div>
						<div class="text-secondary small">
							<i class="bi bi-calendar3 me-1"></i>기간: <strong><c:out value="${event.periodText}" /></strong>
							<span class="mx-2">&middot;</span>
							<i class="bi bi-eye me-1"></i>${event.viewCnt}
						</div>
					</div>

					<h1 class="h3 fw-bolder text-dark mb-2"><c:out value="${event.title}" /></h1>
					<p class="text-secondary fs-6 pb-4 mb-4 border-bottom"><c:out value="${event.subtitle}" /></p>

					<div class="gg-desc-pre mb-4"><c:out value="${event.content}" /></div>

					<div class="d-flex flex-wrap gap-2 pt-3 border-top">
						<a href="${pageContext.request.contextPath}/goods/list.do${not empty event.mainTagId ? '?mainTagId='.concat(event.mainTagId) : ''}"
						   class="btn btn-gg-primary rounded-pill px-4 py-2">
							<i class="bi bi-bag-heart me-1"></i>굿즈 쇼핑하러 가기
						</a>
						<c:if test="${empty sessionScope.userVO}">
							<a href="${pageContext.request.contextPath}/joinForm.do"
							   class="btn btn-gg-soft rounded-pill px-4 py-2">
								회원가입하고 혜택 받기
							</a>
						</c:if>
						<a href="${pageContext.request.contextPath}/event/list.do"
						   class="btn btn-light border rounded-pill px-4 py-2 fw-semibold">
							다른 이벤트 보기
						</a>
					</div>
				</div>
			</div>

			<!-- 이벤트 연관 추천 굿즈 진열 -->
			<c:if test="${not empty relatedGoods}">
				<div class="d-flex justify-content-between align-items-end mb-3">
					<div>
						<div class="text-primary fw-bold small">CURATED PICKS</div>
						<h2 class="h4 gg-section-title mb-0">함께 둘러보면 좋은 추천 굿즈</h2>
					</div>
					<a href="${pageContext.request.contextPath}/goods/list.do?sort=popular" class="btn btn-gg-soft btn-sm rounded-pill px-3">
						인기 굿즈 더 보기 <i class="bi bi-arrow-right ms-1"></i>
					</a>
				</div>

				<div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-4">
					<c:forEach var="goods" items="${relatedGoods}">
						<div class="col">
							<a class="gg-goods-card text-decoration-none" href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}">
								<div class="gg-goods-thumb">
									<c:choose>
										<c:when test="${not empty goods.imagePath}">
											<img src="${pageContext.request.contextPath}${goods.imagePath}" alt="<c:out value='${goods.goodsName}' />" />
										</c:when>
										<c:otherwise>
											<i class="bi bi-gift fs-1 opacity-50 mb-1" style="color:#6366f1;"></i>
											<span class="small fw-semibold">GOODGOODS</span>
										</c:otherwise>
									</c:choose>
									<c:if test="${goods.stock le 0}">
										<div class="gg-soldout-overlay">
											<span class="gg-soldout-badge">품절</span>
										</div>
									</c:if>
								</div>

								<div class="p-3 d-flex flex-column flex-grow-1">
									<div class="d-flex flex-wrap gap-1 mb-2">
										<span class="gg-badge-main"><c:out value="${goods.mainTagName}" /></span>
										<c:forEach var="sub" items="${goods.subTags}">
											<span class="gg-badge-sub">#<c:out value="${sub.tagName}" /></span>
										</c:forEach>
									</div>
									<div class="gg-goods-title mb-2"><c:out value="${goods.goodsName}" /></div>
									<div class="d-flex justify-content-between align-items-center text-secondary small mb-3">
										<span><i class="bi bi-person-circle me-1"></i><c:out value="${goods.sellerNickname}" /></span>
										<c:if test="${goods.reviewCount gt 0}">
											<span class="text-warning fw-bold"><i class="bi bi-star-fill me-1"></i>${goods.avgRating}</span>
										</c:if>
									</div>
									<div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
										<span class="gg-goods-price"><fmt:formatNumber value="${goods.price}" pattern="#,###" /><span class="fs-6 fw-semibold ms-1">원</span></span>
										<span class="text-secondary" style="font-size:0.76rem;"><i class="bi bi-eye me-1"></i>${goods.viewCnt}</span>
									</div>
								</div>
							</a>
						</div>
					</c:forEach>
				</div>
			</c:if>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
