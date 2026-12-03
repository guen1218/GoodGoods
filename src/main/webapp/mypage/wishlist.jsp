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

			<div class="page-header">
				<h2>내가 찜한 굿즈 모아보기</h2>
			</div>

			<c:choose>
				<c:when test="${not empty wishlistGoods}">
					<div class="goods-grid">
						<c:forEach var="goods" items="${wishlistGoods}">
							<div class="goods-card">
								<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}">
									<div class="goods-thumb">
										<c:choose>
											<c:when test="${not empty goods.imagePath}">
												<img src="${pageContext.request.contextPath}${goods.imagePath}" alt="<c:out value='${goods.goodsName}' />" />
											</c:when>
											<c:otherwise>
												<span>NO IMAGE</span>
											</c:otherwise>
										</c:choose>
									</div>
								</a>
								<div class="goods-body">
									<div class="goods-tags">
										<span class="badge badge-main"><c:out value="${goods.mainTagName}" /></span>
										<c:forEach var="sub" items="${goods.subTags}">
											<span class="badge badge-sub">#<c:out value="${sub.tagName}" /></span>
										</c:forEach>
										<c:if test="${goods.stock le 0 or goods.status ne 'ON_SALE'}">
											<span class="badge badge-soldout">${goods.status eq 'ON_SALE' ? '품절' : '판매중단'}</span>
										</c:if>
									</div>
									<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}" class="goods-title">
										<c:out value="${goods.goodsName}" />
									</a>
									<div style="font-size:12px; color:#64748b;">판매자: <c:out value="${goods.sellerNickname}" /></div>
									<div class="goods-meta">
										<span class="goods-price"><fmt:formatNumber value="${goods.price}" pattern="#,###" />원</span>
										<form action="${pageContext.request.contextPath}/wishlist/toggle.do" method="post" style="margin:0;">
											<input type="hidden" name="goodsId" value="${goods.goodsId}" />
											<input type="hidden" name="returnUrl" value="/mypage/wishlist.do" />
											<button type="submit" class="btn btn-outline btn-sm">♥ 해제</button>
										</form>
									</div>
								</div>
							</div>
						</c:forEach>
					</div>
				</c:when>
				<c:otherwise>
					<div class="empty-state">
						<p style="margin:0 0 10px; font-weight:700; color:#334155;">아직 찜한 관심 굿즈가 없습니다.</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-primary btn-sm">굿즈 둘러보러 가기</a>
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
