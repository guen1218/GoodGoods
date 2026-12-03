<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>비선호 대표태그 차단 설정 - GoodGoods</title>
<script>
	function clearAllTags() {
		document.querySelectorAll('input[name="mainTagIds"]').forEach(cb => {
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

			<div class="panel">
				<div class="page-header">
					<h2>비선호 대표태그(장르/컨셉) 차단 설정</h2>
					<c:choose>
						<c:when test="${not empty sessionScope.userVO}">
							<span class="badge badge-main">회원 영구 차단 (DB 저장)</span>
						</c:when>
						<c:otherwise>
							<span class="badge badge-sub">비회원 임시 차단 (세션·쿠키 7일)</span>
						</c:otherwise>
					</c:choose>
				</div>

				<p style="margin-top:0; color:#4f6582;">
					노출을 원하지 않는 대표태그를 선택하여 저장하면, 메인·전체 목록·키워드 검색 결과 조회 단계에서 해당 대표태그의 굿즈가 <strong>자동으로 원천 제외</strong>됩니다.
					<c:if test="${empty sessionScope.userVO}">
						<br /><span style="font-size:13px; color:#2b5c9e;">* 로그인 후 설정하시면 다른 기기나 재접속 시에도 차단 설정이 영구 유지됩니다.</span>
					</c:if>
				</p>

				<form action="${pageContext.request.contextPath}/tag/blockSave.do" method="post">
					<input type="hidden" name="returnUrl" value="/tag/blockForm.do" />

					<c:choose>
						<c:when test="${not empty mainTagList}">
							<div class="tag-card-grid">
								<c:forEach var="tag" items="${mainTagList}">
									<label class="tag-card-item">
										<input type="checkbox" name="mainTagIds" value="${tag.mainTagId}"
											<c:if test="${not empty blockedTagIds and blockedTagIds.contains(tag.mainTagId)}">checked</c:if> />
										<span><c:out value="${tag.tagName}" /></span>
									</label>
								</c:forEach>
							</div>
						</c:when>
						<c:otherwise>
							<div class="empty-state">현재 등록된 활성 대표태그가 없습니다.</div>
						</c:otherwise>
					</c:choose>

					<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
						<span style="font-size:13px; color:#64748b;">
							현재 차단 중인 대표태그: <strong>${empty blockedTagIds ? 0 : fn:length(blockedTagIds)}개</strong>
						</span>
						<div style="display:flex; gap:8px;">
							<button type="button" class="btn btn-outline" onclick="clearAllTags()">전체 선택 해제</button>
							<button type="submit" class="btn btn-primary">차단 설정 저장</button>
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
