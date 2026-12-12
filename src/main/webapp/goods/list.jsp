<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>전체 굿즈 - GoodGoods</title>
<script>
	function goPage(pageNo) {
		const form = document.getElementById('searchForm');
		form.page.value = pageNo;
		form.submit();
	}

	function changeSort(sortVal) {
		const form = document.getElementById('searchForm');
		form.sort.value = sortVal;
		form.page.value = 1;
		form.submit();
	}
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
				<div>
					<div class="text-primary fw-bold small">ALL GOODS</div>
					<h2 class="h3 gg-section-title mb-0">전체 굿즈 둘러보기</h2>
				</div>
				<c:if test="${not empty sessionScope.userVO}">
					<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-gg-primary rounded-pill px-4">
						<i class="bi bi-plus-lg me-1"></i>내 굿즈 판매하기
					</a>
				</c:if>
			</div>

			<!-- 장르 탐색 & 품목별 굿즈 찾기 카드 (장르 탐색 옆에만 숨길 장르 버튼 배치) -->
			<div class="gg-card p-4 mb-4">
				<form id="searchForm" action="${pageContext.request.contextPath}/goods/list.do" method="get">
					<input type="hidden" name="page" value="1" />
					<input type="hidden" name="sort" value="<c:out value='${searchVO.sort}' />" />

					<div class="row g-3 mb-3">
						<div class="col-md-5">
							<div class="d-flex justify-content-between align-items-center mb-1">
								<label class="form-label fw-bold small text-secondary mb-0">
									<i class="bi bi-compass text-primary me-1"></i>장르 탐색
								</label>
								<button type="button"
										class="btn btn-link btn-sm p-0 text-decoration-none fw-semibold ${not empty sessionScope.blockedTagIds ? 'text-danger' : 'text-secondary'}"
										data-bs-toggle="offcanvas" data-bs-target="#quickBlockOffcanvas">
									<i class="bi bi-eye-slash me-1"></i>숨길 장르 설정<c:if test="${not empty sessionScope.blockedTagIds}"> (${fn:length(sessionScope.blockedTagIds)})</c:if>
								</button>
							</div>
							<select name="mainTagId" class="form-select" onchange="this.form.page.value=1; this.form.submit();">
								<option value="">전체 장르 보기</option>
								<c:forEach var="mTag" items="${mainTagList}">
									<c:set var="isBlocked" value="${not empty sessionScope.blockedTagIds and sessionScope.blockedTagIds.contains(mTag.mainTagId)}" />
									<c:if test="${not isBlocked}">
										<option value="${mTag.mainTagId}" <c:if test="${searchVO.mainTagId eq mTag.mainTagId}">selected</c:if>>
											<c:out value="${mTag.tagName}" />
										</option>
									</c:if>
								</c:forEach>
							</select>
						</div>

						<div class="col-md-7">
							<label class="form-label fw-bold small text-secondary mb-1">
								<i class="bi bi-search text-primary me-1"></i>굿즈 검색
							</label>
							<div class="input-group">
								<input type="text" name="keyword" class="form-control"
									   value="<c:out value='${searchVO.keyword}' />" placeholder="작품명, 캐릭터, 찾으시는 굿즈 이름을 입력해보세요" />
								<button type="submit" class="btn btn-gg-primary px-4">
									<i class="bi bi-search me-1"></i>찾기
								</button>
							</div>
						</div>
					</div>

					<div class="pt-2">
						<div class="d-flex justify-content-between align-items-center mb-2">
							<span class="fw-bold small text-secondary">
								<i class="bi bi-tags text-primary me-1"></i>굿즈 종류 (원하는 품목을 여러 개 골라보세요)
							</span>
							<a href="${pageContext.request.contextPath}/goods/list.do" class="small text-secondary text-decoration-none">
								<i class="bi bi-arrow-counterclockwise me-1"></i>선택 초기화
							</a>
						</div>
						<div class="d-flex flex-wrap gap-2">
							<c:forEach var="sTag" items="${subTagList}">
								<input type="checkbox" class="btn-check gg-chip-check"
									   name="subTagIds" id="filter_stag_${sTag.subTagId}" value="${sTag.subTagId}"
									   <c:if test="${not empty searchVO.subTagIds and searchVO.subTagIds.contains(sTag.subTagId)}">checked</c:if> />
								<label class="gg-chip-label" for="filter_stag_${sTag.subTagId}">
									#<c:out value="${sTag.tagName}" />
								</label>
							</c:forEach>
						</div>
					</div>
				</form>
			</div>

			<!-- 상품 수 및 정렬 버튼 -->
			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
				<div class="text-secondary">
					총 <strong class="text-primary fs-5">${searchVO.totalCount}</strong>개의 굿즈가 기다리고 있어요
				</div>
				<div class="btn-group btn-group-sm" role="group">
					<button type="button" onclick="changeSort('latest')"
							class="btn ${empty searchVO.sort or searchVO.sort eq 'latest' ? 'btn-primary fw-bold' : 'btn-outline-secondary bg-white'} px-3">최신순</button>
					<button type="button" onclick="changeSort('popular')"
							class="btn ${searchVO.sort eq 'popular' ? 'btn-primary fw-bold' : 'btn-outline-secondary bg-white'} px-3">인기순</button>
					<button type="button" onclick="changeSort('price_asc')"
							class="btn ${searchVO.sort eq 'price_asc' ? 'btn-primary fw-bold' : 'btn-outline-secondary bg-white'} px-3">낮은가격순</button>
					<button type="button" onclick="changeSort('price_desc')"
							class="btn ${searchVO.sort eq 'price_desc' ? 'btn-primary fw-bold' : 'btn-outline-secondary bg-white'} px-3">높은가격순</button>
				</div>
			</div>

			<!-- 굿즈 카드 그리드 -->
			<c:choose>
				<c:when test="${not empty goodsList}">
					<div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-4">
						<c:forEach var="goods" items="${goodsList}">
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
												<span class="text-warning fw-bold"><i class="bi bi-star-fill me-1"></i>${goods.avgRating} <span class="text-secondary fw-normal">(${goods.reviewCount})</span></span>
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

					<!-- 페이지 이동 -->
					<nav class="mt-5" aria-label="Goods pagination">
						<ul class="pagination justify-content-center gap-1">
							<c:if test="${searchVO.startPage gt 1}">
								<li class="page-item">
									<a class="page-link rounded-3 border" href="javascript:goPage(${searchVO.startPage - 1})">
										<i class="bi bi-chevron-left"></i>
									</a>
								</li>
							</c:if>
							<c:forEach var="p" begin="${searchVO.startPage}" end="${searchVO.endPage}">
								<li class="page-item ${p eq searchVO.page ? 'active' : ''}">
									<c:choose>
										<c:when test="${p eq searchVO.page}">
											<span class="page-link rounded-3 fw-bold">${p}</span>
										</c:when>
										<c:otherwise>
											<a class="page-link rounded-3 border text-dark" href="javascript:goPage(${p})">${p}</a>
										</c:otherwise>
									</c:choose>
								</li>
							</c:forEach>
							<c:if test="${searchVO.endPage lt searchVO.totalPages}">
								<li class="page-item">
									<a class="page-link rounded-3 border" href="javascript:goPage(${searchVO.endPage + 1})">
										<i class="bi bi-chevron-right"></i>
									</a>
								</li>
							</c:if>
						</ul>
					</nav>
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-search-heart fs-1 text-secondary opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">찾으시는 조건의 굿즈가 아직 없어요</h5>
						<p class="text-secondary small mb-3">다른 검색어나 품목을 선택해 보시거나 숨긴 장르 설정을 확인해 주세요.</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-soft btn-sm rounded-pill px-4">전체 굿즈 다시 보기</a>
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
