<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>이벤트·기획전 관리 - GoodGoods 운영센터</title>
<script>
	function changeEventStatus(eventId, newStatus) {
		const label = (newStatus === 'ENDED') ? '종료' : '진행중';
		if (!confirm('해당 이벤트를 [' + label + '] 상태로 변경하시겠습니까?')) {
			return;
		}
		const form = document.getElementById('eventStatusForm');
		form.eventId.value = eventId;
		form.newStatus.value = newStatus;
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
			<jsp:include page="/include/adminTabs.jsp" />

			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
				<div>
					<div class="text-primary fw-bold small">운영 관리 센터</div>
					<h2 class="h4 gg-section-title mb-0">이벤트 · 기획전 등록 및 노출 관리</h2>
				</div>
				<button class="btn btn-gg-primary btn-sm rounded-pill px-3 py-2" type="button"
						data-bs-toggle="collapse" data-bs-target="#newEventCollapse">
					<i class="bi bi-plus-lg me-1"></i>새 이벤트 등록하기
				</button>
			</div>

			<!-- 새 이벤트 등록 폼 (접기/펼치기) -->
			<div class="collapse mb-4" id="newEventCollapse">
				<div class="gg-card p-4">
					<h3 class="h5 gg-section-title pb-3 mb-3 border-bottom">
						<i class="bi bi-megaphone text-primary me-2"></i>새 이벤트 · 기획전 작성
					</h3>
					<form action="${pageContext.request.contextPath}/admin/eventWrite.do" method="post" enctype="multipart/form-data">
						<div class="row g-3 mb-3">
							<div class="col-md-3">
								<label class="form-label fw-semibold small">이벤트 분류 배지</label>
								<input type="text" name="badgeText" class="form-control" maxlength="20" value="스페셜 기획전" required />
							</div>
							<div class="col-md-5">
								<label class="form-label fw-semibold small">진행 기간 안내</label>
								<input type="text" name="periodText" class="form-control" maxlength="50" placeholder="예: 2026.12.15 ~ 2027.01.15" required />
							</div>
							<div class="col-md-4">
								<label class="form-label fw-semibold small">연관 추천 장르 (선택)</label>
								<select name="mainTagId" class="form-select">
									<option value="">전체 장르 인기 굿즈 진열</option>
									<c:forEach var="mTag" items="${mainTagList}">
										<option value="${mTag.mainTagId}"><c:out value="${mTag.tagName}" /> 전용 기획전</option>
									</c:forEach>
								</select>
							</div>
						</div>

						<div class="mb-3">
							<label class="form-label fw-semibold small">이벤트 제목 <span class="text-danger">*</span></label>
							<input type="text" name="title" class="form-control" maxlength="100" placeholder="메인 배너와 목록에 표시될 제목을 입력하세요" required />
						</div>

						<div class="mb-3">
							<label class="form-label fw-semibold small">한 줄 소개글 <span class="text-danger">*</span></label>
							<input type="text" name="subtitle" class="form-control" maxlength="200" placeholder="이벤트 혜택을 한눈에 알 수 있는 요약 문구를 입력하세요" required />
						</div>

						<div class="mb-3">
							<label class="form-label fw-semibold small">배너 이미지 첨부 (16:9 가로형 권장)</label>
							<input type="file" name="bannerImage" class="form-control" accept=".jpg,.jpeg,.png,.webp" />
						</div>

						<div class="mb-3">
							<label class="form-label fw-semibold small">상세 안내 내용 <span class="text-danger">*</span></label>
							<textarea name="content" class="form-control" rows="5" maxlength="2000" placeholder="이벤트 혜택, 참여 방법, 유의사항 등을 작성해주세요" required></textarea>
						</div>

						<div class="text-end">
							<button type="submit" class="btn btn-gg-primary px-4">
								<i class="bi bi-check2-circle me-1"></i>이벤트 오픈하기
							</button>
						</div>
					</form>
				</div>
			</div>

			<!-- 등록된 이벤트 목록 -->
			<div class="gg-card overflow-hidden">
				<div class="table-responsive">
					<table class="table gg-table">
						<thead>
							<tr>
								<th>번호</th>
								<th>분류 / 이벤트 제목</th>
								<th>진행 기간</th>
								<th class="text-center">연관 장르</th>
								<th class="text-center">상태</th>
								<th class="text-center">조회수</th>
								<th class="text-center">상태 변경</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach var="ev" items="${eventList}">
								<tr>
									<td class="text-secondary small">#${ev.eventId}</td>
									<td>
										<span class="gg-badge-coral me-1"><c:out value="${ev.badgeText}" /></span>
										<a href="${pageContext.request.contextPath}/event/detail.do?eventId=${ev.eventId}" class="fw-bold text-dark">
											<c:out value="${ev.title}" />
										</a>
										<div class="text-secondary small mt-1"><c:out value="${ev.subtitle}" /></div>
									</td>
									<td class="small text-secondary"><c:out value="${ev.periodText}" /></td>
									<td class="text-center">
										<c:choose>
											<c:when test="${not empty ev.mainTagName}">
												<span class="gg-badge-main"><c:out value="${ev.mainTagName}" /></span>
											</c:when>
											<c:otherwise>
												<span class="text-secondary small">전체 인기</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-center">
										<c:choose>
											<c:when test="${ev.status eq 'ACTIVE'}">
												<span class="status-pill status-DELIVERED">진행중</span>
											</c:when>
											<c:otherwise>
												<span class="gg-badge-sub">종료됨</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-center small text-secondary">${ev.viewCnt}</td>
									<td class="text-center">
										<c:choose>
											<c:when test="${ev.status eq 'ACTIVE'}">
												<button type="button" class="btn btn-outline-danger btn-sm rounded-pill px-3"
														onclick="changeEventStatus(${ev.eventId}, 'ENDED')">종료 처리</button>
											</c:when>
											<c:otherwise>
												<button type="button" class="btn btn-gg-primary btn-sm rounded-pill px-3"
														onclick="changeEventStatus(${ev.eventId}, 'ACTIVE')">다시 진행</button>
											</c:otherwise>
										</c:choose>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</div>
			</div>

			<form id="eventStatusForm" action="${pageContext.request.contextPath}/admin/eventStatus.do" method="post" class="d-none">
				<input type="hidden" name="eventId" />
				<input type="hidden" name="newStatus" />
			</form>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
