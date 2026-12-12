<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<meta name="viewport" content="width=device-width, initial-scale=1" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css" />

<!-- 상단 안내 바 -->
<div class="gg-topbar">
	<div class="container d-flex justify-content-between align-items-center">
		<div class="d-none d-sm-flex align-items-center gap-2">
			<span class="badge rounded-pill" style="background:rgba(244,63,94,0.9); font-size:0.68rem;">WELCOME</span>
			<span>내가 좋아하는 장르만 기분 좋게 모아보는 크리에이터 굿즈샵 <strong>GoodGoods</strong></span>
		</div>
		<div class="d-flex align-items-center gap-3 ms-auto">
			<c:choose>
				<c:when test="${empty sessionScope.userVO}">
					<a href="${pageContext.request.contextPath}/event/list.do"><i class="bi bi-gift me-1"></i>진행중 이벤트</a>
					<span class="opacity-50">|</span>
					<a href="${pageContext.request.contextPath}/joinForm.do">회원가입</a>
					<span class="opacity-50">|</span>
					<a href="${pageContext.request.contextPath}/login.do">로그인</a>
				</c:when>
				<c:otherwise>
					<span>
						<i class="bi bi-stars text-warning me-1"></i>
						<strong><c:out value="${sessionScope.userVO.nickname}" /></strong>님 반가워요!
					</span>
					<span class="opacity-50">|</span>
					<a href="${pageContext.request.contextPath}/mypage/info.do"><i class="bi bi-gear me-1"></i>유저 설정</a>
					<span class="opacity-50">|</span>
					<a href="${pageContext.request.contextPath}/logout.do">로그아웃</a>
				</c:otherwise>
			</c:choose>
		</div>
	</div>
</div>

<!-- 메인 상단 네비게이션 바 (비로그인 시에도 전체 굿즈 · 이벤트 · 검색 · 로그인/회원가입 제공, 차단 버튼 미노출) -->
<nav class="navbar navbar-expand-lg sticky-top gg-navbar">
	<div class="container gap-2">
		<a class="navbar-brand gg-brand me-2" href="${pageContext.request.contextPath}/main.do">
			<span class="gg-brand-icon"><i class="bi bi-bag-heart-fill"></i></span>
			<span>Good<span style="color:#6366f1;">Goods</span></span>
		</a>

		<button class="navbar-toggler border-0 shadow-none" type="button" data-bs-toggle="collapse" data-bs-target="#ggMainNavbar">
			<span class="navbar-toggler-icon"></span>
		</button>

		<div class="collapse navbar-collapse" id="ggMainNavbar">
			<form class="gg-search-form my-2 my-lg-0 mx-lg-3" action="${pageContext.request.contextPath}/goods/list.do" method="get">
				<input type="text" name="keyword" class="form-control gg-search-input"
					   value="<c:out value='${param.keyword}' />" placeholder="찾으시는 작품, 캐릭터, 굿즈를 검색해보세요" />
				<button type="submit" class="gg-search-btn" title="검색"><i class="bi bi-search"></i></button>
			</form>

			<ul class="navbar-nav ms-auto align-items-lg-center gap-1">
				<li class="nav-item">
					<a class="nav-link gg-nav-link" href="${pageContext.request.contextPath}/goods/list.do">
						<i class="bi bi-grid-fill text-primary"></i>전체 굿즈
					</a>
				</li>
				<li class="nav-item">
					<a class="nav-link gg-nav-link" href="${pageContext.request.contextPath}/event/list.do">
						<i class="bi bi-megaphone-fill" style="color:#f43f5e;"></i>이벤트
					</a>
				</li>

				<c:choose>
					<c:when test="${empty sessionScope.userVO}">
						<li class="nav-item ms-lg-2">
							<a class="btn btn-gg-soft btn-sm rounded-pill px-3 py-2" href="${pageContext.request.contextPath}/login.do">
								<i class="bi bi-box-arrow-in-right me-1"></i>로그인
							</a>
						</li>
						<li class="nav-item ms-lg-1">
							<a class="btn btn-gg-primary btn-sm rounded-pill px-3 py-2" href="${pageContext.request.contextPath}/joinForm.do">
								회원가입
							</a>
						</li>
					</c:when>
					<c:otherwise>
						<li class="nav-item">
							<a class="nav-link gg-nav-link" href="${pageContext.request.contextPath}/mypage/wishlist.do">
								<i class="bi bi-heart-fill" style="color:#f43f5e;"></i>찜
							</a>
						</li>
						<li class="nav-item">
							<a class="nav-link gg-nav-link" href="${pageContext.request.contextPath}/cart/list.do">
								<i class="bi bi-cart3 text-primary"></i>장바구니
							</a>
						</li>
						<li class="nav-item">
							<a class="nav-link gg-nav-link" href="${pageContext.request.contextPath}/mypage/orders.do">
								<i class="bi bi-person-circle"></i>마이페이지
							</a>
						</li>
						<li class="nav-item ms-lg-1">
							<a class="btn btn-gg-primary btn-sm rounded-pill px-3 py-2" href="${pageContext.request.contextPath}/goods/writeForm.do">
								<i class="bi bi-plus-lg me-1"></i>굿즈 판매하기
							</a>
						</li>
						<c:if test="${sessionScope.userVO.role eq 'ADMIN'}">
							<li class="nav-item ms-lg-1">
								<a class="btn btn-dark btn-sm rounded-pill px-3 py-2 fw-semibold" href="${pageContext.request.contextPath}/admin/dashboard.do">
									<i class="bi bi-shield-check text-warning me-1"></i>운영관리
								</a>
							</li>
						</c:if>
					</c:otherwise>
				</c:choose>
			</ul>
		</div>
	</div>
</nav>

<!-- 장르 탐색 옆 버튼에서 열리는 숨길 장르 빠른 설정 패널 -->
<div class="offcanvas offcanvas-end border-0 shadow-lg" tabindex="-1" id="quickBlockOffcanvas" aria-labelledby="quickBlockOffcanvasLabel">
	<div class="offcanvas-header border-bottom bg-light">
		<div>
			<div class="d-flex align-items-center gap-2 mb-1">
				<span class="badge rounded-pill ${not empty sessionScope.userVO ? 'text-bg-primary' : 'text-bg-secondary'}">
					<c:choose>
						<c:when test="${not empty sessionScope.userVO}">내 계정에 자동 저장됨</c:when>
						<c:otherwise>현재 브라우저에 적용됨</c:otherwise>
					</c:choose>
				</span>
			</div>
			<h5 class="offcanvas-title fw-bold mb-0" id="quickBlockOffcanvasLabel">
				<i class="bi bi-eye-slash-fill text-danger me-1"></i>숨길 장르 설정
			</h5>
		</div>
		<button type="button" class="btn-close" data-bs-dismiss="offcanvas" aria-label="Close"></button>
	</div>

	<div class="offcanvas-body d-flex flex-column">
		<p class="text-secondary small mb-3">
			관심 없거나 보고 싶지 않은 장르를 선택해 두시면 홈 화면과 검색 목록에서 보이지 않게 깔끔히 숨겨드려요.
		</p>

		<form action="${pageContext.request.contextPath}/tag/blockSave.do" method="post" class="d-flex flex-column flex-grow-1">
			<input type="hidden" name="returnUrl" id="quickReturnUrl" value="/main.do" />

			<div class="d-flex flex-wrap gap-2 mb-4">
				<c:choose>
					<c:when test="${not empty headerMainTags}">
						<c:forEach var="mTag" items="${headerMainTags}">
							<input type="checkbox" class="btn-check gg-chip-check gg-block-check"
								   name="mainTagIds" id="oc_mtag_${mTag.mainTagId}" value="${mTag.mainTagId}"
								   <c:if test="${not empty sessionScope.blockedTagIds and sessionScope.blockedTagIds.contains(mTag.mainTagId)}">checked</c:if> />
							<label class="gg-chip-label" for="oc_mtag_${mTag.mainTagId}">
								<i class="bi bi-eye-slash"></i>
								<c:out value="${mTag.tagName}" />
							</label>
						</c:forEach>
					</c:when>
					<c:otherwise>
						<div class="text-muted small">선택할 수 있는 장르가 없습니다.</div>
					</c:otherwise>
				</c:choose>
			</div>

			<div class="mt-auto pt-3 border-top d-grid gap-2">
				<button type="submit" class="btn btn-gg-coral py-2 rounded-3">
					<i class="bi bi-check2-circle me-1"></i>설정한 내용 적용하기
				</button>
				<button type="button" class="btn btn-outline-secondary btn-sm rounded-3"
						onclick="document.querySelectorAll('#quickBlockOffcanvas input[name=mainTagIds]').forEach(c => c.checked = false);">
					숨김 전체 해제
				</button>
			</div>
		</form>
	</div>
</div>

<script>
	document.addEventListener('DOMContentLoaded', function() {
		const oc = document.getElementById('quickBlockOffcanvas');
		if (oc) {
			oc.addEventListener('show.bs.offcanvas', function() {
				const returnInput = document.getElementById('quickReturnUrl');
				if (returnInput) {
					const ctx = '${pageContext.request.contextPath}';
					let path = window.location.pathname;
					if (ctx && path.startsWith(ctx)) {
						path = path.substring(ctx.length);
					}
					returnInput.value = (path || '/main.do') + window.location.search;
				}
			});
		}
	});
</script>
