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
			msgEl.className = 'help-text';
		});

		checkBtn.addEventListener('click', function() {
			const loginId = loginIdInput.value.trim();
			const idRegex = /^[a-z0-9]{4,20}$/;
			if (!idRegex.test(loginId)) {
				msgEl.textContent = '아이디는 영문 소문자와 숫자 조합 4~20자로 입력해주세요.';
				msgEl.className = 'help-text text-danger';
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
				msgEl.className = data.available ? 'help-text text-success' : 'help-text text-danger';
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
			<div class="panel form-box">
				<div class="page-header">
					<h2>회원가입</h2>
					<span class="badge badge-main">구매·판매 통합 회원</span>
				</div>
				<p style="margin-top:0; color:#4f6582; font-size:13px;">
					일반 회원으로 가입하시면 별도 승인 없이 <strong>굿즈 구매와 내 굿즈 판매</strong>를 모두 이용하실 수 있습니다.
				</p>

				<form id="joinForm" action="${pageContext.request.contextPath}/joinProcess.do" method="post">
					<div class="form-group">
						<label for="loginId">아이디 *</label>
						<div class="input-row">
							<input type="text" id="loginId" name="loginId" class="input-control" maxlength="20" placeholder="영문 소문자·숫자 4~20자" required />
							<button type="button" id="checkIdBtn" class="btn btn-secondary" style="white-space:nowrap;">중복 확인</button>
						</div>
						<div id="idCheckMsg" class="help-text">아이디 중복 확인을 진행해주세요.</div>
					</div>

					<div class="form-group">
						<label for="password">비밀번호 *</label>
						<input type="password" id="password" name="password" class="input-control" maxlength="30" placeholder="영문 + 숫자 포함 8~30자" required />
					</div>

					<div class="form-group">
						<label for="passwordConfirm">비밀번호 확인 *</label>
						<input type="password" id="passwordConfirm" name="passwordConfirm" class="input-control" maxlength="30" placeholder="비밀번호 재입력" required />
					</div>

					<div class="form-group">
						<label for="nickname">닉네임 (판매자명 겸용) *</label>
						<input type="text" id="nickname" name="nickname" class="input-control" maxlength="30" placeholder="활동할 닉네임 입력" required />
					</div>

					<div class="form-group">
						<label for="email">이메일 *</label>
						<input type="email" id="email" name="email" class="input-control" maxlength="100" placeholder="example@goodgoods.kr" required />
					</div>

					<div class="form-group">
						<label for="phone">연락처 *</label>
						<input type="text" id="phone" name="phone" class="input-control" maxlength="20" placeholder="010-0000-0000" required />
					</div>

					<div class="form-group">
						<label for="address">기본 배송지 *</label>
						<input type="text" id="address" name="address" class="input-control" maxlength="250" placeholder="주문 시 기본으로 입력될 도로명/상세 주소" required />
					</div>

					<div style="display:flex; gap:10px; justify-content:flex-end; margin-top:24px;">
						<a href="${pageContext.request.contextPath}/login.do" class="btn btn-outline">취소</a>
						<button type="submit" class="btn btn-primary">가입하기</button>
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
