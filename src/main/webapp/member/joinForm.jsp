<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원가입 - GoodGoods</title>
<script>
	let isIdChecked = false;

	document.addEventListener('DOMContentLoaded', function() {
		const loginIdInput = document.getElementById('loginId');
		const checkBtn = document.getElementById('checkIdBtn');
		const msgEl = document.getElementById('idCheckMsg');
		const joinForm = document.getElementById('joinForm');

		loginIdInput.addEventListener('input', function() {
			isIdChecked = false;
			msgEl.textContent = '아이디 중복 확인을 진행해주세요.';
			msgEl.className = 'form-text text-secondary';
		});

		checkBtn.addEventListener('click', function() {
			const loginId = loginIdInput.value.trim();
			const idRegex = /^[a-z0-9]{4,20}$/;
			if (!idRegex.test(loginId)) {
				msgEl.textContent = '아이디는 영문 소문자와 숫자 조합 4~20자로 입력해주세요.';
				msgEl.className = 'form-text text-danger fw-semibold';
				loginIdInput.focus();
				return;
			}

			fetch('${pageContext.request.contextPath}/checkId.do?loginId=' + encodeURIComponent(loginId), {
				headers: { 'X-Requested-With': 'XMLHttpRequest' }
			})
			.then(res => res.json())
			.then(data => {
				isIdChecked = Boolean(data.available);
				msgEl.textContent = data.message;
				msgEl.className = data.available
					? 'form-text text-success fw-semibold'
					: 'form-text text-danger fw-semibold';
			})
			.catch(() => {
				alert('중복 확인 요청 중 오류가 발생했습니다.');
			});
		});

		joinForm.addEventListener('submit', function(e) {
			if (!isIdChecked) {
				e.preventDefault();
				alert('아이디 중복 확인을 완료해주세요.');
				loginIdInput.focus();
				return;
			}

			const pw = document.getElementById('password').value;
			const pwConfirm = document.getElementById('passwordConfirm').value;
			const pwRegex = /^(?=.*[A-Za-z])(?=.*\d).{8,30}$/;

			if (!pwRegex.test(pw)) {
				e.preventDefault();
				alert('비밀번호는 영문과 숫자를 포함하여 8~30자로 입력해주세요.');
				document.getElementById('password').focus();
				return;
			}

			if (pw !== pwConfirm) {
				e.preventDefault();
				alert('비밀번호와 비밀번호 확인이 일치하지 않습니다.');
				document.getElementById('passwordConfirm').focus();
				return;
			}
		});
	});
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="row justify-content-center">
				<div class="col-lg-7" style="max-width:640px;">
					<div class="gg-card p-4 p-sm-5">
						<div class="d-flex justify-content-between align-items-start flex-wrap gap-2 pb-3 mb-4 border-bottom">
							<div>
								<h2 class="h4 gg-section-title mb-1">GoodGoods 회원가입</h2>
								<p class="text-secondary small mb-0">가입 즉시 별도 승인 없이 <strong>굿즈 구매와 판매</strong>를 모두 이용할 수 있습니다.</p>
							</div>
							<span class="gg-badge-main"><i class="bi bi-stars me-1"></i>구매·판매 통합 회원</span>
						</div>

						<form id="joinForm" action="${pageContext.request.contextPath}/joinProcess.do" method="post">
							<div class="mb-3">
								<label for="loginId" class="form-label fw-semibold small">아이디 <span class="text-danger">*</span></label>
								<div class="input-group">
									<span class="input-group-text bg-light text-secondary"><i class="bi bi-person-check"></i></span>
									<input type="text" id="loginId" name="loginId" class="form-control" maxlength="20"
										   placeholder="영문 소문자·숫자 조합 4~20자" required />
									<button type="button" id="checkIdBtn" class="btn btn-gg-soft px-3">중복 확인</button>
								</div>
								<div id="idCheckMsg" class="form-text text-secondary">아이디 중복 확인을 진행해주세요.</div>
							</div>

							<div class="row g-3 mb-3">
								<div class="col-sm-6">
									<label for="password" class="form-label fw-semibold small">비밀번호 <span class="text-danger">*</span></label>
									<input type="password" id="password" name="password" class="form-control" maxlength="30"
										   placeholder="영문+숫자 포함 8~30자" required />
								</div>
								<div class="col-sm-6">
									<label for="passwordConfirm" class="form-label fw-semibold small">비밀번호 확인 <span class="text-danger">*</span></label>
									<input type="password" id="passwordConfirm" name="passwordConfirm" class="form-control" maxlength="30"
										   placeholder="비밀번호 재입력" required />
								</div>
							</div>

							<div class="row g-3 mb-3">
								<div class="col-sm-6">
									<label for="nickname" class="form-label fw-semibold small">닉네임 (판매자명 겸용) <span class="text-danger">*</span></label>
									<input type="text" id="nickname" name="nickname" class="form-control" maxlength="30"
										   placeholder="크리에이터/활동 닉네임" required />
								</div>
								<div class="col-sm-6">
									<label for="phone" class="form-label fw-semibold small">연락처 <span class="text-danger">*</span></label>
									<input type="text" id="phone" name="phone" class="form-control" maxlength="20"
										   placeholder="010-0000-0000" required />
								</div>
							</div>

							<div class="mb-3">
								<label for="email" class="form-label fw-semibold small">이메일 <span class="text-danger">*</span></label>
								<div class="input-group">
									<span class="input-group-text bg-light text-secondary"><i class="bi bi-envelope"></i></span>
									<input type="email" id="email" name="email" class="form-control" maxlength="100"
										   placeholder="example@goodgoods.kr" required />
								</div>
							</div>

							<div class="mb-4">
								<label for="address" class="form-label fw-semibold small">기본 배송지 <span class="text-danger">*</span></label>
								<div class="input-group">
									<span class="input-group-text bg-light text-secondary"><i class="bi bi-geo-alt"></i></span>
									<input type="text" id="address" name="address" class="form-control" maxlength="250"
										   placeholder="주문 시 자동 입력될 도로명/상세 주소를 입력하세요" required />
								</div>
							</div>

							<div class="d-flex justify-content-end gap-2 pt-2 border-top">
								<a href="${pageContext.request.contextPath}/login.do" class="btn btn-light border px-4">취소</a>
								<button type="submit" class="btn btn-gg-primary px-4">회원가입 완료</button>
							</div>
						</form>
					</div>
				</div>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
