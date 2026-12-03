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
		const actionLabel = (newStatus === 'SUSPENDED') ? '정지(SUSPENDED)' : '정상(ACTIVE)';
		if (!confirm('[' + loginId + '] 회원의 계정 상태를 ' + actionLabel + ' 상태로 변경하시겠습니까?')) {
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

			<div class="page-header">
				<h2>전체 회원 조회 및 계정 상태 관리</h2>
				<span class="badge badge-soldout">ADMIN 전용</span>
			</div>

			<!-- 검색 필터 (USER-004) -->
			<div class="panel" style="padding:16px 20px;">
				<form action="${pageContext.request.contextPath}/admin/members.do" method="get" style="display:flex; gap:10px; flex-wrap:wrap; align-items:center;">
					<select name="status" class="input-control" style="width:160px;">
						<option value="">전체 계정 상태</option>
						<option value="ACTIVE" <c:if test="${status eq 'ACTIVE'}">selected</c:if>>정상 (ACTIVE)</option>
						<option value="SUSPENDED" <c:if test="${status eq 'SUSPENDED'}">selected</c:if>>정지 (SUSPENDED)</option>
						<option value="WITHDRAWN" <c:if test="${status eq 'WITHDRAWN'}">selected</c:if>>탈퇴 (WITHDRAWN)</option>
					</select>
					<input type="text" name="keyword" class="input-control" style="max-width:320px;"
						   value="<c:out value='${keyword}' />" placeholder="아이디 또는 닉네임 검색" />
					<button type="submit" class="btn btn-primary btn-sm">검색</button>
					<a href="${pageContext.request.contextPath}/admin/members.do" class="btn btn-outline btn-sm">초기화</a>
				</form>
			</div>

			<div class="panel" style="padding:0; overflow-x:auto;">
				<table class="data-table">
					<tr>
						<th width="7%">번호</th>
						<th width="13%">아이디</th>
						<th width="14%">닉네임</th>
						<th width="20%">이메일 / 연락처</th>
						<th width="9%">권한</th>
						<th width="11%">상태</th>
						<th width="14%">가입일시</th>
						<th width="12%">상태 변경</th>
					</tr>
					<c:forEach var="m" items="${memberList}">
						<tr>
							<td>#${m.userId}</td>
							<td><strong><c:out value="${m.loginId}" /></strong></td>
							<td><c:out value="${m.nickname}" /></td>
							<td style="font-size:12px;">
								<c:out value="${m.email}" /><br />
								<span style="color:#64748b;"><c:out value="${m.phone}" /></span>
							</td>
							<td>
								<span class="badge ${m.role eq 'ADMIN' ? 'badge-soldout' : 'badge-main'}"><c:out value="${m.role}" /></span>
							</td>
							<td>
								<c:choose>
									<c:when test="${m.status eq 'ACTIVE'}">
										<span class="badge badge-active">ACTIVE</span>
									</c:when>
									<c:when test="${m.status eq 'SUSPENDED'}">
										<span class="badge badge-soldout">SUSPENDED</span>
									</c:when>
									<c:otherwise>
										<span class="badge badge-sub">WITHDRAWN</span>
									</c:otherwise>
								</c:choose>
							</td>
							<td style="font-size:12px;"><c:out value="${m.regDate}" /></td>
							<td>
								<c:choose>
									<c:when test="${m.role eq 'ADMIN' or m.status eq 'WITHDRAWN'}">
										<span style="font-size:12px; color:#94a3b8;">변경불가</span>
									</c:when>
									<c:when test="${m.status eq 'ACTIVE'}">
										<button type="button" class="btn btn-danger btn-sm"
												onclick="changeMemberStatus(${m.userId}, 'SUSPENDED', '<c:out value="${m.loginId}" />')">계정 정지</button>
									</c:when>
									<c:when test="${m.status eq 'SUSPENDED'}">
										<button type="button" class="btn btn-primary btn-sm"
												onclick="changeMemberStatus(${m.userId}, 'ACTIVE', '<c:out value="${m.loginId}" />')">정상 복구</button>
									</c:when>
								</c:choose>
							</td>
						</tr>
					</c:forEach>
				</table>
			</div>

			<form id="memberStatusForm" action="${pageContext.request.contextPath}/admin/memberStatus.do" method="post" style="display:none;">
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
