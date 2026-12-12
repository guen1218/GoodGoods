<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>유저 설정 - GoodGoods</title>
<script>
	function clearBlockedGenresInSettings() {
		document.querySelectorAll('#settingsBlockForm input[name="mainTagIds"]').forEach(cb => {
			cb.checked = false;
		});
	}

	function validateUpdateForm(form) {
		const newPw = form.newPassword.value;
		const newPwConfirm = form.newPasswordConfirm.value;
		if (newPw.length > 0) {
			const pwRegex = /^(?=.*[A-Za-z])(?=.*\d).{8,30}$/;
			if (!pwRegex.test(newPw)) {
				alert('새 비밀번호는 영문과 숫자를 포함해 8~30자로 입력해주세요.');
				form.newPassword.focus();
				return false;
			}
			if (newPw !== newPwConfirm) {
				alert('새 비밀번호와 비밀번호 확인이 일치하지 않습니다.');
				form.newPasswordConfirm.focus();
				return false;
			}
		}
		return true;
	}

	function confirmWithdraw(form) {
		if (!form.withdrawPassword.value) {
			alert('본인 확인을 위해 현재 비밀번호를 입력해주세요.');
			form.withdrawPassword.focus();
			return false;
		}
		return confirm('정말로 GoodGoods를 탈퇴하시겠습니까?\n진행 중인 주문이나 판매 건이 없을 때만 탈퇴가 가능하며, 탈퇴 후에는 계정을 다시 복구할 수 없습니다.');
	}
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<jsp:include page="/include/mypageTabs.jsp" />

			<div class="row justify-content-center">
				<div class="col-lg-8">
					<!-- 1. 유저 설정 내 숨길 장르(비선호 장르) 설정 카드 -->
					<div class="gg-card p-4 p-md-5 mb-4">
						<div class="d-flex justify-content-between align-items-start flex-wrap gap-2 pb-3 mb-3 border-bottom">
							<div>
								<div class="fw-bold small" style="color:#f43f5e;">맞춤 취향 필터</div>
								<h2 class="h4 gg-section-title mb-1">숨길 장르 설정</h2>
								<p class="text-secondary small mb-0">
									보고 싶지 않은 장르를 선택해 저장하면 홈과 검색 목록에서 보이지 않게 숨겨드려요.
								</p>
							</div>
							<span class="gg-badge-coral">
								현재 ${empty blockedTagIds ? 0 : fn:length(blockedTagIds)}개 장르 숨김 중
							</span>
						</div>

						<form id="settingsBlockForm" action="${pageContext.request.contextPath}/tag/blockSave.do" method="post">
							<input type="hidden" name="returnUrl" value="/mypage/info.do" />

							<c:choose>
								<c:when test="${not empty mainTagList}">
									<div class="d-flex flex-wrap gap-2 mb-4">
										<c:forEach var="tag" items="${mainTagList}">
											<input type="checkbox" class="btn-check gg-chip-check gg-block-check"
												   name="mainTagIds" id="set_mtag_${tag.mainTagId}" value="${tag.mainTagId}"
												   <c:if test="${not empty blockedTagIds and blockedTagIds.contains(tag.mainTagId)}">checked</c:if> />
											<label class="gg-chip-label px-3 py-2" for="set_mtag_${tag.mainTagId}">
												<i class="bi bi-eye-slash"></i>
												<span><c:out value="${tag.tagName}" /></span>
											</label>
										</c:forEach>
									</div>
								</c:when>
								<c:otherwise>
									<div class="text-secondary small mb-3">선택 가능한 장르가 없습니다.</div>
								</c:otherwise>
							</c:choose>

							<div class="d-flex justify-content-end gap-2 pt-3 border-top">
								<button type="button" class="btn btn-light border btn-sm px-3" onclick="clearBlockedGenresInSettings()">
									숨김 전체 해제
								</button>
								<button type="submit" class="btn btn-gg-coral btn-sm px-4">
									<i class="bi bi-check2-circle me-1"></i>숨길 장르 저장
								</button>
							</div>
						</form>
					</div>

					<!-- 2. 내 프로필 및 배송지 설정 카드 -->
					<div class="gg-card p-4 p-md-5 mb-4">
						<div class="d-flex justify-content-between align-items-center pb-3 mb-4 border-bottom">
							<div>
								<div class="text-primary fw-bold small">내 계정 관리</div>
								<h2 class="h4 gg-section-title mb-0">프로필 및 기본 배송지 수정</h2>
							</div>
							<span class="gg-badge-main">
								${member.role eq 'ADMIN' ? '운영 관리자' : '일반·크리에이터 회원'}
							</span>
						</div>

						<form action="${pageContext.request.contextPath}/mypage/updateProcess.do" method="post" onsubmit="return validateUpdateForm(this);">
							<div class="mb-3">
								<label class="form-label fw-semibold small text-secondary">아이디 · 가입일</label>
								<input type="text" class="form-control bg-light text-secondary"
									   value="${member.loginId} (${member.regDate} 가입)" readonly />
							</div>

							<div class="row g-3 mb-3">
								<div class="col-sm-6">
									<label for="nickname" class="form-label fw-semibold small">활동 닉네임 <span class="text-danger">*</span></label>
									<input type="text" id="nickname" name="nickname" class="form-control" maxlength="30"
										   value="<c:out value='${member.nickname}' />" required />
								</div>
								<div class="col-sm-6">
									<label for="phone" class="form-label fw-semibold small">휴대폰 번호 <span class="text-danger">*</span></label>
									<input type="text" id="phone" name="phone" class="form-control" maxlength="20"
										   value="<c:out value='${member.phone}' />" required />
								</div>
							</div>

							<div class="mb-3">
								<label for="email" class="form-label fw-semibold small">이메일 주소 <span class="text-danger">*</span></label>
								<input type="email" id="email" name="email" class="form-control" maxlength="100"
									   value="<c:out value='${member.email}' />" required />
							</div>

							<div class="mb-4">
								<label for="address" class="form-label fw-semibold small">기본 배송지 <span class="text-danger">*</span></label>
								<input type="text" id="address" name="address" class="form-control" maxlength="250"
									   value="<c:out value='${member.address}' />" required />
							</div>

							<div class="p-3 rounded-4 bg-light border mb-4">
								<div class="fw-bold small text-dark mb-2"><i class="bi bi-key text-primary me-1"></i>비밀번호 변경 (변경을 원할 때만 입력)</div>
								<div class="row g-3">
									<div class="col-sm-6">
										<input type="password" id="newPassword" name="newPassword" class="form-control form-control-sm"
											   maxlength="30" placeholder="새 비밀번호 (영문+숫자 8~30자)" />
									</div>
									<div class="col-sm-6">
										<input type="password" id="newPasswordConfirm" name="newPasswordConfirm" class="form-control form-control-sm"
											   maxlength="30" placeholder="새 비밀번호 한 번 더 입력" />
									</div>
								</div>
							</div>

							<div class="mb-4">
								<label for="currentPassword" class="form-label fw-bold small">현재 비밀번호 확인 <span class="text-danger">*</span></label>
								<input type="password" id="currentPassword" name="currentPassword" class="form-control"
									   placeholder="정보를 안전하게 저장하기 위해 현재 비밀번호를 입력해주세요" required />
							</div>

							<div class="text-end pt-3 border-top">
								<button type="submit" class="btn btn-gg-primary px-4">
									<i class="bi bi-check2-circle me-1"></i>프로필 변경사항 저장
								</button>
							</div>
						</form>
					</div>

					<!-- 3. 회원 탈퇴 안내 -->
					<c:if test="${member.role ne 'ADMIN'}">
						<div class="gg-card p-4 border-danger-subtle" style="background-color:#fffafa;">
							<h3 class="h6 fw-bold text-danger mb-2"><i class="bi bi-exclamation-circle-fill me-1"></i>회원 탈퇴</h3>
							<p class="text-secondary small mb-3">
								진행 중인 구매나 판매 주문이 남아 있는 경우에는 거래가 모두 완료된 뒤 탈퇴하실 수 있습니다.
								탈퇴 시 판매 중인 굿즈는 자동으로 판매 종료되며, 탈퇴한 계정으로는 다시 로그인하실 수 없습니다.
							</p>
							<form action="${pageContext.request.contextPath}/mypage/withdraw.do" method="post"
								  onsubmit="return confirmWithdraw(this);" class="d-flex gap-2">
								<input type="password" name="withdrawPassword" class="form-control" placeholder="본인 확인을 위해 현재 비밀번호를 입력해주세요" required />
								<button type="submit" class="btn btn-gg-coral px-4 text-nowrap">탈퇴하기</button>
							</form>
						</div>
					</c:if>
				</div>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
