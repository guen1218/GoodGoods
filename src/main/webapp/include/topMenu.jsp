<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css" />

<div class="top-utility">
	<div class="container">
		<div>취향 맞춤 크리에이터·팬 굿즈 마켓, <strong>GoodGoods</strong></div>
		<div class="utility-links">
			<c:choose>
				<c:when test="${empty sessionScope.userVO}">
					<a href="${pageContext.request.contextPath}/joinForm.do">회원가입</a>
					<span>|</span>
					<a href="${pageContext.request.contextPath}/login.do">로그인</a>
				</c:when>
				<c:otherwise>
					<span>
						<strong><c:out value="${sessionScope.userVO.nickname}" /></strong>
						(<c:out value="${sessionScope.userVO.loginId}" />)님 환영합니다
					</span>
					<span>|</span>
					<a href="${pageContext.request.contextPath}/mypage/info.do">내 정보</a>
					<span>|</span>
					<a href="${pageContext.request.contextPath}/logout.do">로그아웃</a>
				</c:otherwise>
			</c:choose>
		</div>
	</div>
</div>

<div class="header-main">
	<div class="container">
		<a class="brand-logo" href="${pageContext.request.contextPath}/main.do">
			<span class="logo-badge">GG</span>
			<span>GoodGoods</span>
		</a>

		<form class="header-search" action="${pageContext.request.contextPath}/goods/list.do" method="get">
			<input type="text" name="keyword" value="<c:out value='${param.keyword}' />" placeholder="찾으시는 굿즈명을 검색해보세요" />
			<button type="submit" class="btn btn-primary btn-sm">검색</button>
		</form>

		<nav class="main-nav">
			<a href="${pageContext.request.contextPath}/goods/list.do">전체 굿즈</a>
			<a href="#quickBlockBar" class="nav-block-filter" onclick="toggleQuickBlockBar(event)">
				비선호 태그 차단
				<c:if test="${not empty sessionScope.blockedTagIds}">
					(${fn:length(sessionScope.blockedTagIds)})
				</c:if>
			</a>
			<c:if test="${not empty sessionScope.userVO}">
				<a href="${pageContext.request.contextPath}/goods/writeForm.do">굿즈 판매등록</a>
				<a href="${pageContext.request.contextPath}/mypage/wishlist.do">찜목록</a>
				<a href="${pageContext.request.contextPath}/cart/list.do">장바구니</a>
				<a href="${pageContext.request.contextPath}/mypage/orders.do">마이페이지·판매관리</a>
				<c:if test="${sessionScope.userVO.role eq 'ADMIN'}">
					<a href="${pageContext.request.contextPath}/admin/dashboard.do" class="nav-admin">관리자 페이지</a>
				</c:if>
			</c:if>
		</nav>
	</div>
</div>

<div id="quickBlockBar" class="quick-block-bar">
	<div class="container">
		<form action="${pageContext.request.contextPath}/tag/blockSave.do" method="post" class="quick-block-inner">
			<input type="hidden" name="returnUrl" id="quickReturnUrl" value="/main.do" />
			<div class="tag-check-list">
				<strong style="color:#1f4e8c; font-size:13px; margin-right:4px;">
					<c:choose>
						<c:when test="${not empty sessionScope.userVO}">[회원 영구 차단]</c:when>
						<c:otherwise>[비회원 임시 차단]</c:otherwise>
					</c:choose>
					제외할 대표태그:
				</strong>
				<c:choose>
					<c:when test="${not empty headerMainTags}">
						<c:forEach var="mTag" items="${headerMainTags}">
							<label class="tag-chip-label">
								<input type="checkbox" name="mainTagIds" value="${mTag.mainTagId}"
									<c:if test="${not empty sessionScope.blockedTagIds and sessionScope.blockedTagIds.contains(mTag.mainTagId)}">checked</c:if> />
								<c:out value="${mTag.tagName}" />
							</label>
						</c:forEach>
					</c:when>
					<c:otherwise>
						<span style="font-size:12px; color:#64748b;">등록된 활성 대표태그가 없습니다.</span>
					</c:otherwise>
				</c:choose>
			</div>
			<div style="display:flex; gap:6px; align-items:center;">
				<button type="submit" class="btn btn-primary btn-sm">차단 적용</button>
				<a href="${pageContext.request.contextPath}/tag/blockForm.do" class="btn btn-outline btn-sm">전체 설정</a>
			</div>
		</form>
	</div>
</div>

<script>
	function toggleQuickBlockBar(e) {
		if (e) {
			e.preventDefault();
		}
		const bar = document.getElementById('quickBlockBar');
		const returnInput = document.getElementById('quickReturnUrl');
		if (returnInput) {
			const ctx = '${pageContext.request.contextPath}';
			let path = window.location.pathname;
			if (ctx && path.startsWith(ctx)) {
				path = path.substring(ctx.length);
			}
			returnInput.value = (path || '/main.do') + window.location.search;
		}
		bar.classList.toggle('open');
	}
</script>
