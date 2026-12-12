<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>전체 회원 관리 - GoodGoods</title>
<script>
	function changeMemberStatus(userId, newStatus, loginId) {
		const actionLabel = (newStatus === 'SUSPENDED') ? '이용 제한' : '정상 이용';
		if (!confirm('[' + loginId + '] 회원을 ' + actionLabel + ' 상태로 변경하시겠습니까?')) {
			return;
		}
		const form = document.getElementById('memberStatusForm');
		form.userId.value = userId;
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
					<h2 class="h4 gg-section-title mb-0">회원 목록 및 이용 상태 관리</h2>
				</div>
				<span class="badge rounded-pill text-bg-dark px-3 py-2"><i class="bi bi-shield-check text-warning me-1"></i>운영 관리 센터</span>
			</div>

			<div class="gg-card p-3 px-4 mb-4">
				<form action="${pageContext.request.contextPath}/admin/members.do" method="get" class="row g-2 align-items-center">
					<div class="col-sm-3">
						<select name="status" class="form-select form-select-sm">
							<option value="">전체 회원 상태</option>
							<option value="ACTIVE" <c:if test="${status eq 'ACTIVE'}">selected</c:if>>정상 이용중</option>
							<option value="SUSPENDED" <c:if test="${status eq 'SUSPENDED'}">selected</c:if>>이용 제한됨</option>
							<option value="WITHDRAWN" <c:if test="${status eq 'WITHDRAWN'}">selected</c:if>>탈퇴 회원</option>
						</select>
					</div>
					<div class="col-sm-6">
						<input type="text" name="keyword" class="form-control form-control-sm"
							   value="<c:out value='${keyword}' />" placeholder="아이디 또는 닉네임 검색" />
					</div>
					<div class="col-sm-3 d-flex gap-2">
						<button type="submit" class="btn btn-gg-primary btn-sm flex-fill"><i class="bi bi-search me-1"></i>검색</button>
						<a href="${pageContext.request.contextPath}/admin/members.do" class="btn btn-light border btn-sm">초기화</a>
					</div>
				</form>
			</div>

			<div class="gg-card overflow-hidden">
				<div class="table-responsive">
					<table class="table gg-table">
						<thead>
							<tr>
								<th>번호</th>
								<th>아이디 / 닉네임</th>
								<th>이메일 / 연락처</th>
								<th class="text-center">권한</th>
								<th class="text-center">계정 상태</th>
								<th>가입일시</th>
								<th class="text-center">상태 관리</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach var="m" items="${memberList}">
								<tr>
									<td class="text-secondary small">#${m.userId}</td>
									<td>
										<strong class="text-dark"><c:out value="${m.loginId}" /></strong>
										<div class="text-secondary small"><c:out value="${m.nickname}" /></div>
									</td>
									<td class="small">
										<div><c:out value="${m.email}" /></div>
										<div class="text-secondary"><c:out value="${m.phone}" /></div>
									</td>
									<td class="text-center">
										<span class="badge rounded-pill ${m.role eq 'ADMIN' ? 'text-bg-dark' : 'text-bg-light border text-dark'}">
											${m.role eq 'ADMIN' ? '운영자' : '일반회원'}
										</span>
									</td>
									<td class="text-center">
										<c:choose>
											<c:when test="${m.status eq 'ACTIVE'}">
												<span class="status-pill status-DELIVERED">정상</span>
											</c:when>
											<c:when test="${m.status eq 'SUSPENDED'}">
												<span class="status-pill status-CANCELLED">이용제한</span>
											</c:when>
											<c:otherwise>
												<span class="gg-badge-sub">탈퇴</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-secondary small"><c:out value="${m.regDate}" /></td>
									<td class="text-center">
										<c:choose>
											<c:when test="${m.role eq 'ADMIN' or m.status eq 'WITHDRAWN'}">
												<span class="text-secondary small">-</span>
											</c:when>
											<c:when test="${m.status eq 'ACTIVE'}">
												<button type="button" class="btn btn-outline-danger btn-sm rounded-pill px-3"
														onclick="changeMemberStatus(${m.userId}, 'SUSPENDED', '<c:out value="${m.loginId}" />')">
													계정 정지
												</button>
											</c:when>
											<c:when test="${m.status eq 'SUSPENDED'}">
												<button type="button" class="btn btn-gg-primary btn-sm rounded-pill px-3"
														onclick="changeMemberStatus(${m.userId}, 'ACTIVE', '<c:out value="${m.loginId}" />')">
													정상 복구
												</button>
											</c:when>
										</c:choose>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</div>
			</div>

			<form id="memberStatusForm" action="${pageContext.request.contextPath}/admin/memberStatus.do" method="post" class="d-none">
				<input type="hidden" name="userId" />
				<input type="hidden" name="newStatus" />
			</form>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
