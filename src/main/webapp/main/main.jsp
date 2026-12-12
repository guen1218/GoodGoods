<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>GoodGoods - 취향 맞춤 크리에이터 굿즈 마켓</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<c:set var="totalSlides" value="${fn:length(bannerEvents) + fn:length(popularGoods) + 1}" />

			<!-- 메인 상단 자동 슬라이드 배너 (이벤트 3장 -> 인기 굿즈 3장 -> 사이트 소개 1장, 4.5초 자동 전환) -->
			<div id="ggMainHeroCarousel" class="carousel slide gg-hero-carousel mb-4" data-bs-ride="carousel" data-bs-interval="4500">
				<!-- 하단 심플 바 인디케이터 -->
				<div class="carousel-indicators">
					<c:forEach var="i" begin="0" end="${totalSlides - 1}">
						<button type="button" data-bs-target="#ggMainHeroCarousel" data-bs-slide-to="${i}"
								class="${i eq 0 ? 'active' : ''}" aria-current="${i eq 0 ? 'true' : 'false'}"
								aria-label="배너 ${i + 1}"></button>
					</c:forEach>
				</div>

				<div class="carousel-inner">
					<c:set var="slideIdx" value="0" />

					<!-- [초반 페이지 1~3] 진행 중인 사이트 이벤트 슬라이드 -->
					<c:forEach var="ev" items="${bannerEvents}" varStatus="evSt">
						<div class="carousel-item ${slideIdx eq 0 ? 'active' : ''}">
							<div class="gg-carousel-slide gg-slide-event">
								<div class="row align-items-center g-4 w-100 m-0">
									<div class="col-lg-6">
										<div class="d-flex align-items-center flex-wrap gap-2 mb-3">
											<span class="badge rounded-pill px-3 py-2" style="background:#f43f5e; font-size:0.8rem;">
												<i class="bi bi-Gift-fill bi-stars me-1"></i><c:out value="${ev.badgeText}" />
											</span>
											<span class="badge rounded-pill text-bg-light border text-secondary px-3 py-2">
												<i class="bi bi-calendar3 me-1"></i><c:out value="${ev.periodText}" />
											</span>
										</div>
										<h2 class="display-6 fw-bolder mb-3" style="color:#1e1b4b; line-height:1.28; font-size:clamp(1.45rem, 2.5vw, 2.1rem);">
											<c:out value="${ev.title}" />
										</h2>
										<p class="text-secondary mb-4" style="line-height:1.65; max-width:520px;">
											<c:out value="${ev.subtitle}" />
										</p>
										<div class="d-flex flex-wrap gap-2">
											<a href="${pageContext.request.contextPath}/event/detail.do?eventId=${ev.eventId}"
											   class="btn btn-gg-primary rounded-pill px-4 py-2">
												이벤트 자세히 보기 <i class="bi bi-arrow-right ms-1"></i>
											</a>
											<a href="${pageContext.request.contextPath}/event/list.do"
											   class="btn btn-light border rounded-pill px-4 py-2 fw-semibold">
												전체 이벤트 보기
											</a>
										</div>
									</div>
									<div class="col-lg-6">
										<a href="${pageContext.request.contextPath}/event/detail.do?eventId=${ev.eventId}" class="d-block">
											<div class="gg-slide-visual-event">
												<c:choose>
													<c:when test="${not empty ev.bannerImage}">
														<img src="${pageContext.request.contextPath}${ev.bannerImage}" alt="<c:out value='${ev.title}' />" />
													</c:when>
													<c:otherwise>
														<div class="w-100 h-100 d-flex align-items-center justify-content-center text-primary">
															<i class="bi bi-stars display-4"></i>
														</div>
													</c:otherwise>
												</c:choose>
											</div>
										</a>
									</div>
								</div>
							</div>
						</div>
						<c:set var="slideIdx" value="${slideIdx + 1}" />
					</c:forEach>

					<!-- [중간 페이지 4~6] 지금 가장 사랑받는 인기 굿즈 3종 개별 슬라이드 -->
					<c:forEach var="pop" items="${popularGoods}" varStatus="popSt">
						<div class="carousel-item ${slideIdx eq 0 ? 'active' : ''}">
							<div class="gg-carousel-slide gg-slide-goods">
								<div class="row align-items-center g-4 w-100 m-0">
									<div class="col-lg-7">
										<div class="d-flex align-items-center flex-wrap gap-2 mb-3">
											<span class="badge rounded-pill px-3 py-2" style="background:#4f46e5; font-size:0.8rem;">
												<i class="bi bi-fire me-1"></i>인기 굿즈 PICK ${popSt.count}
											</span>
											<span class="gg-badge-main px-3 py-1"><c:out value="${pop.mainTagName}" /></span>
											<c:forEach var="sub" items="${pop.subTags}">
												<span class="gg-badge-sub px-2 py-1">#<c:out value="${sub.tagName}" /></span>
											</c:forEach>
										</div>
										<h2 class="fw-bolder mb-2" style="color:#0f172a; line-height:1.32; font-size:clamp(1.35rem, 2.3vw, 1.95rem);">
											<c:out value="${pop.goodsName}" />
										</h2>
										<div class="d-flex align-items-center flex-wrap gap-3 text-secondary small mb-3">
											<span><i class="bi bi-person-heart text-primary me-1"></i>작가 <strong><c:out value="${pop.sellerNickname}" /></strong></span>
											<c:if test="${pop.reviewCount gt 0}">
												<span class="text-warning fw-bold"><i class="bi bi-star-fill me-1"></i>${pop.avgRating} <span class="text-secondary fw-normal">(후기 ${pop.reviewCount}개)</span></span>
											</c:if>
											<span><i class="bi bi-eye me-1"></i>${pop.viewCnt}명이 구경함</span>
										</div>
										<div class="mb-4">
											<span class="fs-2 fw-bolder" style="color:#4f46e5;">
												<fmt:formatNumber value="${pop.price}" pattern="#,###" />
											</span>
											<span class="fs-5 fw-bold text-dark ms-1">원</span>
											<span class="badge rounded-pill text-bg-light border text-success ms-2">무료배송</span>
										</div>
										<div class="d-flex flex-wrap gap-2">
											<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${pop.goodsId}"
											   class="btn btn-gg-coral rounded-pill px-4 py-2">
												<i class="bi bi-bag-heart me-1"></i>이 굿즈 보러가기
											</a>
											<a href="${pageContext.request.contextPath}/goods/list.do?sort=popular"
											   class="btn btn-light border rounded-pill px-4 py-2 fw-semibold">
												인기 굿즈 더 보기
											</a>
										</div>
									</div>
									<div class="col-lg-5 text-center">
										<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${pop.goodsId}" class="d-inline-block">
											<div class="gg-slide-visual-goods">
												<c:choose>
													<c:when test="${not empty pop.imagePath}">
														<img src="${pageContext.request.contextPath}${pop.imagePath}" alt="<c:out value='${pop.goodsName}' />" />
													</c:when>
													<c:otherwise>
														<div class="w-100 h-100 d-flex align-items-center justify-content-center text-primary">
															<i class="bi bi-gift display-4"></i>
														</div>
													</c:otherwise>
												</c:choose>
											</div>
										</a>
									</div>
								</div>
							</div>
						</div>
						<c:set var="slideIdx" value="${slideIdx + 1}" />
					</c:forEach>

					<!-- [마지막 페이지 7] GoodGoods 사이트 소개 슬라이드 (차단 버튼 미포함) -->
					<div class="carousel-item ${slideIdx eq 0 ? 'active' : ''}">
						<div class="gg-carousel-slide gg-slide-intro">
							<div class="row align-items-center g-4 w-100 m-0">
								<div class="col-lg-7">
									<div class="gg-hero-kicker">
										<i class="bi bi-sparkles"></i>ABOUT GOODGOODS
									</div>
									<h2 class="display-6 fw-bolder mb-3" style="color:#1e1b4b; line-height:1.28; font-size:clamp(1.5rem, 2.5vw, 2.15rem);">
										좋아하는 마음만 남기고,<br />
										<span style="color:#6366f1;">오직 내 취향 굿즈</span>로 채우는 공간
									</h2>
									<p class="text-secondary mb-4" style="max-width:530px; line-height:1.65;">
										애니메이션·게임·아이돌·웹툰·버튜버·오리지널 창작까지! 아크릴스탠드부터 솜인형 키링, 포카홀더까지 마음에 쏙 드는 작품만 편하게 골라보고 나만의 굿즈도 직접 판매해 보세요.
									</p>
									<div class="d-flex flex-wrap gap-2">
										<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-primary px-4 py-2 rounded-pill">
											<i class="bi bi-compass me-1"></i>전체 굿즈 둘러보기
										</a>
										<c:choose>
											<c:when test="${empty sessionScope.userVO}">
												<a href="${pageContext.request.contextPath}/joinForm.do" class="btn btn-light border px-4 py-2 rounded-pill fw-semibold">
													30초 회원가입하고 시작하기
												</a>
											</c:when>
											<c:otherwise>
												<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-light border px-4 py-2 rounded-pill fw-semibold">
													<i class="bi bi-plus-circle text-primary me-1"></i>내 굿즈 판매하기
												</a>
											</c:otherwise>
										</c:choose>
									</div>
								</div>

								<div class="col-lg-5">
									<div class="d-grid gap-2">
										<div class="gg-feature-pill d-flex align-items-center gap-3">
											<div class="gg-stat-icon" style="background:#eef2ff; color:#4f46e5;">
												<i class="bi bi-hearts"></i>
											</div>
											<div>
												<div class="fw-bold text-dark">내 취향대로 골라보는 즐거움</div>
												<div class="text-secondary small">관심 없는 장르는 숨기고 좋아하는 작품만 모아보세요</div>
											</div>
										</div>
										<div class="gg-feature-pill d-flex align-items-center gap-3">
											<div class="gg-stat-icon" style="background:#fff1f2; color:#e11d48;">
												<i class="bi bi-stars"></i>
											</div>
											<div>
												<div class="fw-bold text-dark">품목별로 한눈에 찾는 굿즈</div>
												<div class="text-secondary small">아크릴스탠드·키링·포토카드·파우치 등 원하는 종류만 쏙쏙</div>
											</div>
										</div>
										<div class="gg-feature-pill d-flex align-items-center gap-3">
											<div class="gg-stat-icon" style="background:#ecfdf5; color:#059669;">
												<i class="bi bi-shop-window"></i>
											</div>
											<div>
												<div class="fw-bold text-dark">누구나 팬이자 크리에이터</div>
												<div class="text-secondary small">계정 하나로 굿즈 쇼핑과 내 창작물 판매를 한 번에</div>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>
					</div>
				</div>

				<!-- 좌우 화살표 버튼 -->
				<button class="carousel-control-prev" type="button" data-bs-target="#ggMainHeroCarousel" data-bs-slide="prev" aria-label="이전 배너">
					<i class="bi bi-chevron-left fs-5"></i>
				</button>
				<button class="carousel-control-next" type="button" data-bs-target="#ggMainHeroCarousel" data-bs-slide="next" aria-label="다음 배너">
					<i class="bi bi-chevron-right fs-5"></i>
				</button>

				<!-- 우측 하단 페이지 번호 배지 (1 / 7) -->
				<div class="gg-carousel-counter" id="ggHeroCounter">
					1 / ${totalSlides}
				</div>
			</div>

			<!-- 장르 탐색 바 (요구사항: 차단 버튼은 장르탐색 옆과 유저 설정 안에만 노출) -->
			<c:if test="${not empty mainTagList}">
				<div class="gg-card p-3 px-4 mb-4">
					<div class="d-flex align-items-center justify-content-between flex-wrap gap-2">
						<div class="d-flex align-items-center flex-wrap gap-2">
							<span class="fw-bold text-dark small me-1"><i class="bi bi-compass text-primary me-1"></i>장르 탐색</span>
							<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-primary btn-sm rounded-pill px-3">전체</a>
							<c:forEach var="tag" items="${mainTagList}">
								<c:choose>
									<c:when test="${not empty sessionScope.blockedTagIds and sessionScope.blockedTagIds.contains(tag.mainTagId)}">
										<span class="badge rounded-pill bg-light text-secondary border px-3 py-2 text-decoration-line-through opacity-75" title="숨김 설정된 장르입니다">
											<i class="bi bi-eye-slash me-1"></i><c:out value="${tag.tagName}" />
										</span>
									</c:when>
									<c:otherwise>
										<a href="${pageContext.request.contextPath}/goods/list.do?mainTagId=${tag.mainTagId}"
										   class="btn btn-light border btn-sm rounded-pill px-3 fw-semibold text-secondary">
											#<c:out value="${tag.tagName}" />
										</a>
									</c:otherwise>
								</c:choose>
							</c:forEach>
						</div>

						<!-- 장르 탐색 바로 옆 숨길 장르 설정 버튼 -->
						<button type="button"
								class="btn btn-sm rounded-pill px-3 ${not empty sessionScope.blockedTagIds ? 'btn-gg-coral-outline active' : 'btn-light border text-secondary fw-semibold'}"
								data-bs-toggle="offcanvas" data-bs-target="#quickBlockOffcanvas">
							<i class="bi bi-eye-slash me-1"></i>숨길 장르 설정
							<c:if test="${not empty sessionScope.blockedTagIds}">
								<span class="badge rounded-pill text-bg-danger ms-1">${fn:length(sessionScope.blockedTagIds)}</span>
							</c:if>
						</button>
					</div>
				</div>
			</c:if>

			<!-- 새로 올라온 따끈따끈한 굿즈 섹션 -->
			<div class="d-flex justify-content-between align-items-end mb-3">
				<div>
					<div class="text-primary fw-bold small">NEW ARRIVALS</div>
					<h2 class="h4 gg-section-title mb-0">새로 올라온 따끈따끈한 굿즈</h2>
				</div>
				<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-soft btn-sm rounded-pill px-3">
					전체 보기 <i class="bi bi-arrow-right ms-1"></i>
				</a>
			</div>

			<!-- 4열 반응형 굿즈 카드 그리드 -->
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
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-box2-heart fs-1 text-primary opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">표시할 수 있는 굿즈가 없어요</h5>
						<p class="text-secondary small mb-3">숨긴 장르 설정을 조금 풀어보시거나 첫 번째 굿즈의 주인공이 되어보세요!</p>
						<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-gg-primary btn-sm rounded-pill px-4">내 굿즈 판매하기</a>
					</div>
				</c:otherwise>
			</c:choose>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>

	<script>
		document.addEventListener('DOMContentLoaded', function() {
			const heroEl = document.getElementById('ggMainHeroCarousel');
			const counterEl = document.getElementById('ggHeroCounter');
			if (heroEl && counterEl) {
				const total = heroEl.querySelectorAll('.carousel-item').length;
				heroEl.addEventListener('slid.bs.carousel', function(e) {
					counterEl.textContent = (e.to + 1) + ' / ' + total;
				});
			}
		});
	</script>
</body>
</html>
