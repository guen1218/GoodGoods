<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>찜한 굿즈 - GoodGoods</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<jsp:include page="/include/mypageTabs.jsp" />

			<div class="mb-4">
				<div class="fw-bold small" style="color:#f43f5e;">MY WISHLIST</div>
				<h2 class="h4 gg-section-title mb-0">내가 찜한 관심 굿즈</h2>
			</div>

			<c:choose>
				<c:when test="${not empty wishlistGoods}">
					<div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-4">
						<c:forEach var="goods" items="${wishlistGoods}">
							<div class="col">
								<div class="gg-goods-card">
									<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}">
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
											<c:if test="${goods.stock le 0 or goods.status ne 'ON_SALE'}">
												<div class="gg-soldout-overlay">
													<span class="gg-soldout-badge">${goods.status eq 'ON_SALE' ? '품절' : '판매종료'}</span>
												</div>
											</c:if>
										</div>
									</a>

									<div class="p-3 d-flex flex-column flex-grow-1">
										<div class="d-flex flex-wrap gap-1 mb-2">
											<span class="gg-badge-main"><c:out value="${goods.mainTagName}" /></span>
											<c:forEach var="sub" items="${goods.subTags}">
												<span class="gg-badge-sub">#<c:out value="${sub.tagName}" /></span>
											</c:forEach>
										</div>

										<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}"
										   class="gg-goods-title mb-2 text-decoration-none">
											<c:out value="${goods.goodsName}" />
										</a>
										<div class="text-secondary small mb-3">
											<i class="bi bi-person-circle me-1"></i><c:out value="${goods.sellerNickname}" />
										</div>

										<div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
											<span class="gg-goods-price"><fmt:formatNumber value="${goods.price}" pattern="#,###" /><span class="fs-6 ms-1">원</span></span>
											<form action="${pageContext.request.contextPath}/wishlist/toggle.do" method="post" class="m-0">
												<input type="hidden" name="goodsId" value="${goods.goodsId}" />
												<input type="hidden" name="returnUrl" value="/mypage/wishlist.do" />
												<button type="submit" class="btn btn-gg-coral-outline btn-sm rounded-pill px-3">
													<i class="bi bi-heart-fill me-1"></i>해제
												</button>
											</form>
										</div>
									</div>
								</div>
							</div>
						</c:forEach>
					</div>
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-heart fs-1 text-danger opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">아직 찜한 관심 굿즈가 없습니다</h5>
						<p class="text-secondary small mb-3">마음에 드는 상품 상세 페이지에서 하트 버튼을 눌러 모아보세요!</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-primary rounded-pill px-4">굿즈 둘러보러 가기</a>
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
