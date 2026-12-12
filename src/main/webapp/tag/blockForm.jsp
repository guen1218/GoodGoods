<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>숨길 장르 설정 - GoodGoods</title>
<script>
	function clearAllPageTags() {
		document.querySelectorAll('#blockPageForm input[name="mainTagIds"]').forEach(cb => {
			cb.checked = false;
		});
	}
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<c:if test="${not empty sessionScope.userVO}">
				<jsp:include page="/include/mypageTabs.jsp" />
			</c:if>

			<div class="gg-card p-4 p-md-5">
				<div class="d-flex justify-content-between align-items-start flex-wrap gap-2 pb-3 mb-4 border-bottom">
					<div>
						<h2 class="h4 gg-section-title mb-1">
							<i class="bi bi-eye-slash-fill text-danger me-2"></i>숨길 장르 설정
						</h2>
						<p class="text-secondary small mb-0">
							관심 없거나 보고 싶지 않은 장르를 선택해 저장하면 홈과 굿즈 목록, 검색 결과에서 보이지 않게 숨겨드려요.
						</p>
					</div>
					<c:choose>
						<c:when test="${not empty sessionScope.userVO}">
							<span class="gg-badge-main"><i class="bi bi-person-check-fill me-1"></i>내 계정에 계속 유지됨</span>
						</c:when>
						<c:otherwise>
							<span class="gg-badge-sub"><i class="bi bi-laptop me-1"></i>현재 브라우저에 적용됨</span>
						</c:otherwise>
					</c:choose>
				</div>

				<c:if test="${empty sessionScope.userVO}">
					<div class="alert alert-primary border-0 rounded-4 d-flex align-items-center gap-2 small mb-4">
						<i class="bi bi-info-circle-fill fs-5"></i>
						<div>
							현재 로그인하지 않은 상태여서 지금 사용 중인 브라우저에만 설정이 유지됩니다.
							<a href="${pageContext.request.contextPath}/login.do" class="fw-bold text-decoration-underline ms-1">로그인</a>하시면 어디서 접속하든 내 취향 설정이 그대로 이어집니다.
						</div>
					</div>
				</c:if>

				<form id="blockPageForm" action="${pageContext.request.contextPath}/tag/blockSave.do" method="post">
					<input type="hidden" name="returnUrl" value="${not empty sessionScope.userVO ? '/mypage/info.do' : '/main.do'}" />

					<c:choose>
						<c:when test="${not empty mainTagList}">
							<div class="row row-cols-2 row-cols-sm-3 row-cols-md-4 g-3 mb-4">
								<c:forEach var="tag" items="${mainTagList}">
									<div class="col">
										<input type="checkbox" class="btn-check gg-chip-check gg-block-check"
											   name="mainTagIds" id="page_mtag_${tag.mainTagId}" value="${tag.mainTagId}"
											   <c:if test="${not empty blockedTagIds and blockedTagIds.contains(tag.mainTagId)}">checked</c:if> />
										<label class="gg-chip-label w-100 justify-content-center py-3 rounded-4 fs-6" for="page_mtag_${tag.mainTagId}">
											<i class="bi bi-eye-slash"></i>
											<span><c:out value="${tag.tagName}" /></span>
										</label>
									</div>
								</c:forEach>
							</div>
						</c:when>
						<c:otherwise>
							<div class="gg-empty-box mb-4">현재 선택할 수 있는 장르가 없습니다.</div>
						</c:otherwise>
					</c:choose>

					<div class="d-flex justify-content-between align-items-center flex-wrap gap-3 pt-3 border-top">
						<div class="text-secondary small">
							현재 숨김 중인 장르: <strong class="text-danger fs-6">${empty blockedTagIds ? 0 : fn:length(blockedTagIds)}개</strong>
						</div>
						<div class="d-flex gap-2">
							<button type="button" class="btn btn-light border px-3" onclick="clearAllPageTags()">
								<i class="bi bi-arrow-counterclockwise me-1"></i>전체 해제
							</button>
							<button type="submit" class="btn btn-gg-coral px-4">
								<i class="bi bi-check2-circle me-1"></i>설정 저장하기
							</button>
						</div>
					</div>
				</form>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
