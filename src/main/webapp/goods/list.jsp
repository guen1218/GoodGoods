<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>전체 굿즈 목록 - GoodGoods</title>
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
			<div class="page-header">
				<h2>전체 굿즈 조회 및 검색</h2>
				<c:if test="${not empty sessionScope.userVO}">
					<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-primary">+ 내 굿즈 판매등록</a>
				</c:if>
			</div>

			<c:if test="${not empty sessionScope.blockedTagIds}">
				<div class="notice-bar">
					<span>비선호 대표태그 <strong>${fn:length(sessionScope.blockedTagIds)}개</strong>에 해당하는 상품이 검색 결과에서 자동 제외되었습니다.</span>
					<a href="${pageContext.request.contextPath}/tag/blockForm.do" class="btn btn-outline btn-sm">차단 설정 변경</a>
				</div>
			</c:if>

			<!-- 통합 검색 필터 패널 (GOODS-001) -->
			<div class="panel">
				<form id="searchForm" action="${pageContext.request.contextPath}/goods/list.do" method="get">
					<input type="hidden" name="page" value="1" />
					<input type="hidden" name="sort" value="<c:out value='${searchVO.sort}' />" />

					<div class="filter-row">
						<span class="filter-label">대표태그(장르)</span>
						<select name="mainTagId" class="input-control" style="max-width:240px;">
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

						<span class="filter-label" style="min-width:65px; margin-left:12px;">상품명</span>
						<input type="text" name="keyword" class="input-control" style="max-width:300px;"
							   value="<c:out value='${searchVO.keyword}' />" placeholder="상품명 키워드 입력" />
					</div>

					<div class="filter-row" style="align-items:flex-start;">
						<span class="filter-label" style="padding-top:6px;">서브태그(품목)</span>
						<div class="tag-check-list" style="flex:1;">
							<c:forEach var="sTag" items="${subTagList}">
								<label class="tag-chip-label">
									<input type="checkbox" name="subTagIds" value="${sTag.subTagId}"
										<c:if test="${not empty searchVO.subTagIds and searchVO.subTagIds.contains(sTag.subTagId)}">checked</c:if> />
									#<c:out value="${sTag.tagName}" />
								</label>
							</c:forEach>
						</div>
					</div>

					<div style="display:flex; justify-content:flex-end; gap:8px; margin-top:12px; padding-top:12px; border-top:1px solid #eef2f6;">
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-outline btn-sm">필터 초기화</a>
						<button type="submit" class="btn btn-primary btn-sm">조건 검색</button>
					</div>
				</form>
			</div>

			<!-- 건수 및 정렬 탭 -->
			<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px; flex-wrap:wrap; gap:8px;">
				<div style="color:#475569; font-size:14px;">
					총 <strong style="color:#2b5c9e;">${searchVO.totalCount}</strong>개의 굿즈
				</div>
				<div style="display:flex; gap:6px;">
					<button type="button" onclick="changeSort('latest')"
							class="btn btn-sm ${searchVO.sort eq 'latest' ? 'btn-primary' : 'btn-outline'}">최신순</button>
					<button type="button" onclick="changeSort('price_asc')"
							class="btn btn-sm ${searchVO.sort eq 'price_asc' ? 'btn-primary' : 'btn-outline'}">낮은가격순</button>
					<button type="button" onclick="changeSort('price_desc')"
							class="btn btn-sm ${searchVO.sort eq 'price_desc' ? 'btn-primary' : 'btn-outline'}">높은가격순</button>
				</div>
			</div>

			<!-- 굿즈 카드 목록 -->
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
									<div style="display:flex; justify-content:space-between; font-size:12px; color:#64748b;">
										<span>판매자: <c:out value="${goods.sellerNickname}" /></span>
										<c:if test="${goods.reviewCount gt 0}">
											<span>★ ${goods.avgRating} (${goods.reviewCount})</span>
										</c:if>
									</div>
									<div class="goods-meta">
										<span class="goods-price"><fmt:formatNumber value="${goods.price}" pattern="#,###" />원</span>
										<span style="font-size:12px; color:#94a3b8;">조회 ${goods.viewCnt}</span>
									</div>
								</div>
							</a>
						</c:forEach>
					</div>

					<!-- 페이징 -->
					<div class="pagination">
						<c:if test="${searchVO.startPage gt 1}">
							<a href="javascript:goPage(${searchVO.startPage - 1})">&laquo; 이전</a>
						</c:if>
						<c:forEach var="p" begin="${searchVO.startPage}" end="${searchVO.endPage}">
							<c:choose>
								<c:when test="${p eq searchVO.page}">
									<span class="active">${p}</span>
								</c:when>
								<c:otherwise>
									<a href="javascript:goPage(${p})">${p}</a>
								</c:otherwise>
							</c:choose>
						</c:forEach>
						<c:if test="${searchVO.endPage lt searchVO.totalPages}">
							<a href="javascript:goPage(${searchVO.endPage + 1})">다음 &raquo;</a>
						</c:if>
					</div>
				</c:when>
				<c:otherwise>
					<div class="empty-state">
						<p style="margin:0 0 8px; font-weight:700; color:#334155;">검색 조건에 일치하는 굿즈가 없습니다.</p>
						<p style="margin:0; font-size:13px;">다른 키워드나 태그 조건을 선택해보시거나 차단 대표태그 설정을 확인해주세요.</p>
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
