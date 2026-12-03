<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>GoodGoods - 취향 맞춤 굿즈 판매 사이트</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="hero-banner">
				<div>
					<h1>나만의 취향으로 채우는 굿즈 마켓, GoodGoods</h1>
					<p>원치 않는 장르(대표태그)는 깔끔하게 차단하고, 원하는 품목(서브태그)만 골라 구매와 판매를 동시에 즐겨보세요.</p>
					<div class="hero-actions">
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-primary">굿즈 둘러보기</a>
						<a href="${pageContext.request.contextPath}/tag/blockForm.do" class="btn btn-secondary">비선호 대표태그 설정</a>
						<c:choose>
							<c:when test="${empty sessionScope.userVO}">
								<a href="${pageContext.request.contextPath}/joinForm.do" class="btn btn-outline">회원가입하고 판매 시작</a>
							</c:when>
							<c:otherwise>
								<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-outline">내 굿즈 등록하기</a>
							</c:otherwise>
						</c:choose>
					</div>
				</div>
			</div>

			<c:if test="${not empty mainTagList}">
				<div class="panel" style="padding:16px 20px;">
					<div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px;">
						<div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
							<strong style="color:#1f334d; margin-right:4px;">장르별 바로가기:</strong>
							<a href="${pageContext.request.contextPath}/goods/list.do" class="badge badge-main" style="padding:6px 12px; font-size:13px;">전체</a>
							<c:forEach var="tag" items="${mainTagList}">
								<c:choose>
									<c:when test="${not empty sessionScope.blockedTagIds and sessionScope.blockedTagIds.contains(tag.mainTagId)}">
										<span class="badge badge-sub" style="padding:6px 12px; font-size:13px; text-decoration:line-through; opacity:0.65;" title="비선호 차단 설정된 태그">
											<c:out value="${tag.tagName}" /> (차단됨)
										</span>
									</c:when>
									<c:otherwise>
										<a href="${pageContext.request.contextPath}/goods/list.do?mainTagId=${tag.mainTagId}" class="badge badge-sub" style="padding:6px 12px; font-size:13px;">
											#<c:out value="${tag.tagName}" />
										</a>
									</c:otherwise>
								</c:choose>
							</c:forEach>
						</div>
						<a href="${pageContext.request.contextPath}/tag/blockForm.do" style="font-size:12px; color:#2b5c9e; font-weight:600;">차단 편집 &rarr;</a>
					</div>
				</div>
			</c:if>

			<c:if test="${not empty sessionScope.blockedTagIds}">
				<div class="notice-bar">
					<span>현재 <strong>${fn:length(sessionScope.blockedTagIds)}개</strong>의 비선호 대표태그가 목록 및 검색 결과에서 자동 제외되고 있습니다.</span>
					<a href="${pageContext.request.contextPath}/tag/blockForm.do" class="btn btn-outline btn-sm">차단 목록 관리</a>
				</div>
			</c:if>

			<div class="page-header">
				<h2>최신 등록 굿즈</h2>
				<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-secondary btn-sm">전체 보기 &rarr;</a>
			</div>

			<c:choose>
				<c:when test="${not empty goodsList}">
					<div class="goods-grid">
						<c:forEach var="goods" items="${goodsList}">
							<a class="goods-card" href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}">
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
								<div class="goods-body">
									<div class="goods-tags">
										<span class="badge badge-main"><c:out value="${goods.mainTagName}" /></span>
										<c:forEach var="sub" items="${goods.subTags}">
											<span class="badge badge-sub">#<c:out value="${sub.tagName}" /></span>
										</c:forEach>
										<c:if test="${goods.stock le 0}">
											<span class="badge badge-soldout">품절</span>
										</c:if>
									</div>
									<div class="goods-title"><c:out value="${goods.goodsName}" /></div>
									<div style="font-size:12px; color:#64748b;">판매자: <c:out value="${goods.sellerNickname}" /></div>
									<div class="goods-meta">
										<span class="goods-price"><fmt:formatNumber value="${goods.price}" pattern="#,###" />원</span>
									</div>
								</div>
							</a>
						</c:forEach>
					</div>
				</c:when>
				<c:otherwise>
					<div class="empty-state">
						<p style="margin:0 0 8px; font-weight:600; color:#334155;">현재 노출 가능한 등록 굿즈가 없거나 3단계 굿즈 모듈 연동 대기 중입니다.</p>
						<p style="margin:0; font-size:13px;">다음 3단계에서 차단 대표태그 제외 조건이 적용된 최신 굿즈 카드 목록이 실시간으로 표시됩니다.</p>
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
