<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원정보 수정·탈퇴 - GoodGoods</title>
<script>
	function validateUpdateForm(form) {
		const newPw = form.newPassword.value;
		const newPwConfirm = form.newPasswordConfirm.value;
		if (newPw.length > 0) {
			const pwRegex = /^(?=.*[A-Za-z])(?=.*\d).{8,30}$/;
			if (!pwRegex.test(newPw)) {
				alert('새 비밀번호는 영문과 숫자를 포함하여 8~30자로 입력해주세요.');
				form.newPassword.focus();
				return false;
			}
			if (newPw !== newPwConfirm) {
				alert('새 비밀번호와 새 비밀번호 확인이 일치하지 않습니다.');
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
		return confirm('정말로 회원 탈퇴를 진행하시겠습니까?\n진행 중인 주문·판매 건이 없을 때만 처리되며, 탈퇴 후에는 재로그인할 수 없습니다.');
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

			<div class="panel form-box" style="max-width:640px;">
				<div class="page-header">
					<h2>회원 정보 조회 및 수정</h2>
					<span class="badge badge-active"><c:out value="${member.role}" /></span>
				</div>

				<form action="${pageContext.request.contextPath}/mypage/updateProcess.do" method="post" onsubmit="return validateUpdateForm(this);">
					<div class="form-group">
						<label>아이디 / 가입일</label>
						<input type="text" class="input-control" value="${member.loginId} (회원번호 #${member.userId} | 가입일: ${member.regDate})" readonly style="background-color:#f1f5f9; color:#64748b;" />
					</div>

					<div class="form-group">
						<label for="nickname">닉네임 *</label>
						<input type="text" id="nickname" name="nickname" class="input-control" maxlength="30" value="<c:out value='${member.nickname}' />" required />
					</div>

					<div class="form-group">
						<label for="email">이메일 *</label>
						<input type="email" id="email" name="email" class="input-control" maxlength="100" value="<c:out value='${member.email}' />" required />
					</div>

					<div class="form-group">
						<label for="phone">연락처 *</label>
						<input type="text" id="phone" name="phone" class="input-control" maxlength="20" value="<c:out value='${member.phone}' />" required />
					</div>

					<div class="form-group">
						<label for="address">기본 배송지 *</label>
						<input type="text" id="address" name="address" class="input-control" maxlength="250" value="<c:out value='${member.address}' />" required />
					</div>

					<hr style="border:0; border-top:1px solid #dceaf8; margin:20px 0;" />

					<div class="form-group">
						<label for="newPassword">새 비밀번호 (변경 시에만 입력)</label>
						<input type="password" id="newPassword" name="newPassword" class="input-control" maxlength="30" placeholder="미입력 시 기존 비밀번호 유지 (영문+숫자 8~30자)" />
					</div>

					<div class="form-group">
						<label for="newPasswordConfirm">새 비밀번호 확인</label>
						<input type="password" id="newPasswordConfirm" name="newPasswordConfirm" class="input-control" maxlength="30" placeholder="새 비밀번호 재입력" />
					</div>

					<div class="form-group">
						<label for="currentPassword">현재 비밀번호 확인 (필수) *</label>
						<input type="password" id="currentPassword" name="currentPassword" class="input-control" placeholder="정보 수정을 위해 현재 비밀번호를 입력하세요" required />
					</div>

					<div style="text-align:right; margin-top:20px;">
						<button type="submit" class="btn btn-primary">정보 수정 저장</button>
					</div>
				</form>
			</div>

			<c:if test="${member.role ne 'ADMIN'}">
				<div class="panel form-box" style="max-width:640px; border-color:#f5c2c2;">
					<div class="page-header" style="border-bottom-color:#f5c2c2;">
						<h2 style="color:#b91c1c; font-size:18px;">회원 탈퇴</h2>
					</div>
					<p style="font-size:13px; color:#64748b; margin-top:0;">
						진행 중인 구매(결제완료~배송중) 또는 판매 주문이 남아 있는 경우 탈퇴할 수 없습니다.<br />
						탈퇴 처리 시 기존 거래 이력 보존을 위해 계정은 논리 삭제(WITHDRAWN) 상태로 전환되며, 판매 중인 굿즈는 자동으로 판매 중단 처리됩니다.
					</p>
					<form action="${pageContext.request.contextPath}/mypage/withdraw.do" method="post" onsubmit="return confirmWithdraw(this);" style="display:flex; gap:10px; align-items:center;">
						<input type="password" name="withdrawPassword" class="input-control" placeholder="현재 비밀번호 입력" required />
						<button type="submit" class="btn btn-danger" style="white-space:nowrap;">회원 탈퇴</button>
					</form>
				</div>
			</c:if>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
